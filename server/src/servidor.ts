/**
 * As três rotas do contrato (docs/IA_CONTRATO.md):
 *   POST /v1/plano · POST /v1/mural · POST /v1/revisao
 *
 * Ordem das checagens, e o código de cada uma:
 *   400 pedido malformado → 401 atestado inválido → 402 sem assinatura →
 *   429 limite do dia da instalação → 429 teto global do servidor →
 *   IA → 200, 422 (recusa) ou 503 (IA falhou duas vezes).
 */
import * as z from "zod/v4";
import { assinaturaAtiva } from "./assinatura";
import { dadosDaAssercao, lerCabecalhoAtestado, verificarAssercao, verificarAtestado } from "./atestado";
import type { Config } from "./config";
import {
  FERRAMENTAS,
  IDIOMAS,
  PedidoMural,
  PedidoPlano,
  PedidoRevisao,
  SaidaMural,
  SaidaPlano,
  SaidaRevisao,
  SUBTEMA_FE,
  type Ferramenta,
  type Idioma,
  type RespostaMural,
  type RespostaPlano,
  type RespostaRevisao,
} from "./contrato";
import { falaDeFe } from "./fe";
import { SEM_TOKENS, type IA, type Tokens } from "./ia";
import type { Armazem, ContadorGlobal } from "./limites";
import { instrucoes, mensagemDoPedido } from "./prompts";

export interface LinhaDeLog {
  rota: string;
  codigo: number;
  ms: number;
  tokens: Tokens;
}

export interface Dependencias {
  ia: IA;
  armazem: (instalacao: string) => Armazem;
  /** O teto do servidor inteiro (LIMITE_GLOBAL_DIA), num Durable Object único. */
  global: () => ContadorGlobal;
  config: Config;
  agora?: () => Date;
  /** Log: só rota, código, tempo e tokens. Nunca o conteúdo (decisão 29). */
  registrar?: (linha: LinhaDeLog) => void;
}

const TAMANHO_MAXIMO_CORPO = 32 * 1024;
/** Abaixo disso, não vale começar outra tentativa: o app desistiria antes. */
const TEMPO_MINIMO_TENTATIVA_MS = 4_000;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const RECUSA_PADRAO: Record<Idioma, string> = {
  "pt-BR": "Não consegui montar uma sugestão a partir desse texto. Que tal escrever a meta de outro jeito?",
  en: "I couldn't put together a suggestion from this text. How about writing your goal another way?",
};

const PEDIDOS = { plano: PedidoPlano, mural: PedidoMural, revisao: PedidoRevisao } as const;
const SAIDAS = { plano: SaidaPlano, mural: SaidaMural, revisao: SaidaRevisao } as const;

const json = (corpo: unknown, status: number) => Response.json(corpo, { status });

/** Resultado de conferir a saída da IA além do formato. */
type Conferida = { tipo: "ok"; resposta: unknown } | { tipo: "recusa"; texto: string } | { tipo: "invalida" };

export function conferirSaida(ferramenta: Ferramenta, pedido: unknown, dados: unknown): Conferida {
  const lido = SAIDAS[ferramenta].safeParse(dados);
  if (!lido.success) return { tipo: "invalida" };
  const { recusa, resposta } = lido.data as { recusa: string | null; resposta: unknown };
  if (recusa !== null && resposta === null) return { tipo: "recusa", texto: recusa };
  if (recusa !== null || resposta === null) return { tipo: "invalida" };

  switch (ferramenta) {
    case "plano": {
      const p = pedido as PedidoPlano;
      const r = resposta as RespostaPlano;
      if (r.meta.apelido.split(/\s+/u).length > 2) return { tipo: "invalida" };
      const limite = p.prazo === "90d" ? 90 : 366;
      if (r.meta.prazoDias > limite) return { tipo: "invalida" };
      if (r.marcos.some((m) => m.aposDias > r.meta.prazoDias)) return { tipo: "invalida" };
      if (r.tarefas.some((t) => t.prazoDias > r.meta.prazoDias)) return { tipo: "invalida" };
      return { tipo: "ok", resposta: r };
    }
    case "mural": {
      const p = pedido as PedidoMural;
      const r = structuredClone(resposta) as RespostaMural;
      if (r.murais.length !== p.quantidade) return { tipo: "invalida" };
      const ids = new Set(p.metas.map((m) => m.id));
      const temFe = p.metas.some((m) => falaDeFe(m.texto));
      for (const mural of r.murais) {
        if (mural.metas.some((id) => !ids.has(id))) return { tipo: "invalida" };
        if (new Set(mural.subtemas.map((s) => s.id)).size !== mural.subtemas.length) return { tipo: "invalida" };
        // Regra de fé: sem menção de fé nas metas, a imagem de fé sai do mural.
        if (!temFe) mural.subtemas = mural.subtemas.filter((s) => s.id !== SUBTEMA_FE);
        if (mural.subtemas.length < 2) return { tipo: "invalida" };
      }
      return { tipo: "ok", resposta: r };
    }
    case "revisao": {
      const p = pedido as PedidoRevisao;
      const r = resposta as RespostaRevisao;
      const titulos = new Set(p.habitos.map((h) => h.titulo));
      if (r.ajustes.some((a) => !titulos.has(a.habito))) return { tipo: "invalida" };
      if (new Set(r.ajustes.map((a) => a.habito)).size !== r.ajustes.length) return { tipo: "invalida" };
      return { tipo: "ok", resposta: r };
    }
  }
}

function somar(a: Tokens, b: Tokens): Tokens {
  return {
    entrada: a.entrada + b.entrada,
    saida: a.saida + b.saida,
    cacheLeitura: a.cacheLeitura + b.cacheLeitura,
    cacheEscrita: a.cacheEscrita + b.cacheEscrita,
  };
}

export function criarServidor(deps: Dependencias): (pedido: Request) => Promise<Response> {
  const agora = deps.agora ?? (() => new Date());
  const registrar = deps.registrar ?? ((linha: LinhaDeLog) => console.log(JSON.stringify(linha)));
  const { config } = deps;

  return async (requisicao: Request): Promise<Response> => {
    const inicio = Date.now();
    const caminho = new URL(requisicao.url).pathname;
    let tokens = SEM_TOKENS;
    const responder = (corpo: unknown, codigo: number) => {
      registrar({ rota: caminho, codigo, ms: Date.now() - inicio, tokens });
      return json(corpo, codigo);
    };

    const ferramenta = FERRAMENTAS.find((f) => caminho === `/v1/${f}`);
    if (!ferramenta) return responder({ erro: "rota_desconhecida" }, 404);
    if (requisicao.method !== "POST") return responder({ erro: "metodo" }, 405);

    // ---------------------------------------------------------- 400
    const instalacao = requisicao.headers.get("X-Lumea-Instalacao")?.trim() ?? "";
    if (!UUID.test(instalacao)) return responder({ erro: "pedido_malformado" }, 400);
    const idiomaCabecalho = requisicao.headers.get("X-Lumea-Idioma");
    if (idiomaCabecalho !== null && !IDIOMAS.includes(idiomaCabecalho.trim() as Idioma)) {
      return responder({ erro: "pedido_malformado" }, 400);
    }
    const corpo = new Uint8Array(await requisicao.arrayBuffer());
    if (corpo.length === 0 || corpo.length > TAMANHO_MAXIMO_CORPO) return responder({ erro: "pedido_malformado" }, 400);
    let bruto: unknown;
    try {
      bruto = JSON.parse(new TextDecoder("utf-8", { fatal: true, ignoreBOM: false }).decode(corpo));
    } catch {
      return responder({ erro: "pedido_malformado" }, 400);
    }
    const lido = (PEDIDOS[ferramenta] as z.ZodType).safeParse(bruto);
    if (!lido.success) return responder({ erro: "pedido_malformado" }, 400);
    const pedido = lido.data as PedidoPlano | PedidoMural | PedidoRevisao;
    // O idioma do corpo manda; o do cabeçalho só precisa ser válido.
    const idioma = pedido.idioma;

    try {
      const armazem = deps.armazem(instalacao.toLowerCase());

      // -------------------------------------------------------- 401
      if (config.exigirAtestado) {
        const valido = await atestadoValido(requisicao, armazem, instalacao, caminho, corpo, config, agora());
        if (!valido) return responder({ erro: "atestado_invalido" }, 401);
      }

      // -------------------------------------------------------- 402
      const precisaVerAssinatura = ferramenta === "revisao" || ferramenta === "mural";
      const pago =
        precisaVerAssinatura &&
        (await assinaturaAtiva(requisicao.headers.get("X-Lumea-Assinatura"), config.assinatura, agora()));
      if (ferramenta === "revisao" && !pago) return responder({ erro: "assinatura_necessaria" }, 402);

      // -------------------------------------------------- 402 / 429
      const dia = agora().toISOString().slice(0, 10);
      const reserva = await armazem.reservar({
        ferramenta,
        pago,
        dia,
        agoraMs: agora().getTime(),
        limiteDia: config.limiteDia,
        limiteMuralGratis: config.limiteMuralGratis,
      });
      if (reserva === "precisa-assinatura") return responder({ erro: "assinatura_necessaria" }, 402);
      if (reserva === "limite-dia") return responder({ erro: "limite_do_dia" }, 429);

      // Teto global: conferido depois dos limites da instalação, para que um
      // pedido barrado por eles não gaste o teto de todo mundo. Se o teto barrar,
      // a reserva da instalação é desfeita: a chamada não chegou à IA.
      if (!(await deps.global().reservar({ dia, limite: config.limiteGlobalDia }))) {
        await armazem.cancelar({ ferramenta, pago, dia });
        return responder({ erro: "limite_global" }, 429);
      }

      // ---------------------------------------------------- IA
      let sucesso = false;
      try {
        const limite = inicio + config.tempoTotalMs;
        const sistema = instrucoes(ferramenta);
        const usuario = mensagemDoPedido(pedido, agora().toISOString().slice(0, 10));
        for (let tentativa = 1; tentativa <= 2; tentativa++) {
          const prazoMs = limite - Date.now();
          if (prazoMs < TEMPO_MINIMO_TENTATIVA_MS) break;
          const r = await deps.ia.gerar({ ferramenta, sistema, usuario, esquema: SAIDAS[ferramenta], prazoMs });
          tokens = somar(tokens, r.tokens);
          if (r.tipo === "recusa-seguranca") return responder({ recusa: RECUSA_PADRAO[idioma] }, 422);
          if (r.tipo === "fora-do-formato") continue;
          const conferida = conferirSaida(ferramenta, pedido, r.dados);
          if (conferida.tipo === "recusa") return responder({ recusa: conferida.texto }, 422);
          if (conferida.tipo === "ok") {
            sucesso = true;
            return responder(conferida.resposta, 200);
          }
        }
        return responder({ erro: "ia_indisponivel" }, 503);
      } finally {
        await armazem.concluir({ ferramenta, pago, sucesso }).catch(() => undefined);
      }
    } catch {
      // Falha do provedor da IA (rede, conta, tempo) ou do armazenamento: o app usa o plano B.
      return responder({ erro: "ia_indisponivel" }, 503);
    }
  };
}

async function atestadoValido(
  requisicao: Request,
  armazem: Armazem,
  instalacao: string,
  caminho: string,
  corpo: Uint8Array,
  config: Config,
  agora: Date,
): Promise<boolean> {
  const cabecalho = lerCabecalhoAtestado(requisicao.headers.get("X-Lumea-Atestado"));
  if (!cabecalho) return false;
  // Qualquer erro ao ler ou conferir o que o app mandou é atestado inválido (401).
  // Erro do armazenamento não: esse sobe e vira 503.
  const conferir = async <T>(passo: () => Promise<T>): Promise<T | null> => {
    try {
      return await passo();
    } catch {
      return null;
    }
  };

  let chavePublica: string | null;
  let nova = false;
  if (cabecalho.atestado) {
    const atestado = cabecalho.atestado;
    chavePublica = await conferir(() => verificarAtestado(atestado, cabecalho.keyId, instalacao, config.atestado, agora));
    nova = true;
  } else {
    const guardada = await armazem.lerChave();
    chavePublica = guardada && guardada.keyId === cabecalho.keyId ? guardada.chavePublica : null;
  }
  if (!chavePublica) return false;
  const chave = chavePublica;
  const contador = await conferir(() =>
    verificarAssercao(cabecalho.assercao, chave, dadosDaAssercao(instalacao, caminho, corpo), config.atestado),
  );
  if (contador === null) return false;
  return armazem.confirmarChave({ keyId: cabecalho.keyId, chavePublica: chave, contador, nova });
}
