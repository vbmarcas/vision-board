/** Peças comuns dos testes: servidor com a IA falsa, pedidos e respostas de exemplo. */
import { lerConfig, type Config } from "../src/config";
import type { Ferramenta } from "../src/contrato";
import { IAFalsa, type PedidoIA, type RespostaIA } from "../src/ia";
import { MemoriaArmazenamento, RegrasDaInstalacao, RegrasGlobais } from "../src/limites";
import { criarServidor, type LinhaDeLog } from "../src/servidor";

export const INSTALACAO = "3f2b8c1e-4a5d-4e6f-9a7b-1c2d3e4f5a6b";
export const OUTRA_INSTALACAO = "9d8c7b6a-5f4e-4d3c-8b2a-1f0e9d8c7b6a";

// ------------------------------------------------------------ pedidos

export const PEDIDO_PLANO = {
  sonho: "quero emagrecer e ter energia para brincar com meus filhos",
  area: "health_body",
  prazo: "90d",
  idioma: "pt-BR",
};

export const PEDIDO_MURAL = {
  metas: [{ id: "A1", area: "health_body", texto: "Perder 6 kg com saúde até março" }],
  focoDoMes: "health_body",
  quantidade: 1,
  idioma: "pt-BR",
};

export const PEDIDO_REVISAO = {
  meta: { texto: "Perder 6 kg com saúde até março", area: "health_body" },
  habitos: [{ titulo: "Caminhar 30 minutos", frequencia: "semanal", vezesPorPeriodo: 3, cumpridasNaSemana: 1 }],
  respostas: { deuCerto: "Caminhei no domingo", travou: "Chuva e cansaço", muda: "Quero algo possível" },
  idioma: "pt-BR",
};

export const PEDIDOS: Record<Ferramenta, object> = { plano: PEDIDO_PLANO, mural: PEDIDO_MURAL, revisao: PEDIDO_REVISAO };

// ------------------------------------------- respostas da IA falsa (contrato)

export const RESPOSTA_PLANO = {
  meta: { texto: "Perder 6 kg com saúde até março", apelido: "Corpo", numero: 6, unidade: "kg", prazoDias: 90 },
  habitos: [
    { titulo: "Caminhar 30 minutos", frequencia: "semanal", vezesPorPeriodo: 3, valor: 30, unidade: "min" },
    { titulo: "Beber 2 litros de água", frequencia: "diaria", vezesPorPeriodo: 1, valor: null, unidade: null },
  ],
  tarefas: [{ titulo: "Marcar consulta com nutricionista", prazoDias: 14 }],
  marcos: [
    { titulo: "Primeiros 2 kg", aposDias: 30 },
    { titulo: "Metade do caminho", aposDias: 60 },
  ],
  afirmacoes: [
    "Meu corpo fica mais forte e leve a cada dia.",
    "Eu cuido de mim com carinho e constância.",
    "Tenho energia para brincar com meus filhos.",
  ],
};

export const RESPOSTA_PLANO_EN = {
  ...RESPOSTA_PLANO,
  meta: { texto: "Lose 13 lb in a healthy way by March", apelido: "Body", numero: 13, unidade: "lb", prazoDias: 90 },
  afirmacoes: [
    "My body grows stronger and lighter every day.",
    "I take care of myself with love and consistency.",
    "I have the energy to play with my kids.",
  ],
};

export const RESPOSTA_MURAL = {
  murais: [
    {
      titulo: "Energia para brincar",
      layout: 6,
      metas: ["A1"],
      subtemas: [
        { id: "health_body.movement", peso: 2, palavras: ["caminhada", "parque"] },
        { id: "family.play", peso: 2, palavras: ["brincar", "quintal"] },
        { id: "health_body.food", peso: 1, palavras: ["salada"] },
      ],
      afirmacoes: [
        "Eu tenho energia para os momentos que importam.",
        "Meu corpo agradece cada passo que dou.",
        "Eu escolho o que me nutre.",
      ],
    },
  ],
};

export const RESPOSTA_REVISAO = {
  sugestao: "Três caminhadas pesaram nesta semana. Que tal duas, com uma mais longa no sábado?",
  ajustes: [{ habito: "Caminhar 30 minutos", vezesPorPeriodo: 2 }],
};

export const RESPOSTAS: Record<Ferramenta, object> = {
  plano: RESPOSTA_PLANO,
  mural: RESPOSTA_MURAL,
  revisao: RESPOSTA_REVISAO,
};

export const TOKENS_FALSOS = { entrada: 1500, saida: 600, cacheLeitura: 0, cacheEscrita: 0 };

export const ok = (resposta: unknown): RespostaIA => ({
  tipo: "ok",
  dados: { recusa: null, resposta },
  tokens: TOKENS_FALSOS,
  modelo: "ia-falsa",
});
export const recusa = (texto: string): RespostaIA => ({
  tipo: "ok",
  dados: { recusa: texto, resposta: null },
  tokens: TOKENS_FALSOS,
  modelo: "ia-falsa",
});

/** Responde o exemplo do contrato; em inglês quando o pedido é "en". */
export function responderPadrao(pedido: PedidoIA): RespostaIA {
  const idioma = (JSON.parse(pedido.usuario) as { idioma: string }).idioma;
  if (pedido.ferramenta === "plano" && idioma === "en") return ok(RESPOSTA_PLANO_EN);
  return ok(RESPOSTAS[pedido.ferramenta]);
}

// ------------------------------------------------------------ servidor

export interface Montagem {
  servidor: (r: Request) => Promise<Response>;
  ia: IAFalsa;
  logs: LinhaDeLog[];
  instalacoes: Map<string, RegrasDaInstalacao>;
  global: RegrasGlobais;
  relogio: { agora: Date };
  config: Config;
}

export function montar(
  opcoes: {
    responder?: (p: PedidoIA, tentativa: number) => RespostaIA | Promise<RespostaIA>;
    config?: Partial<Config>;
  } = {},
): Montagem {
  const config: Config = { ...lerConfig({ EXIGIR_ATESTADO: "false" }), ...opcoes.config };
  const ia = new IAFalsa(opcoes.responder ?? responderPadrao);
  const logs: LinhaDeLog[] = [];
  const instalacoes = new Map<string, RegrasDaInstalacao>();
  const relogio = { agora: new Date("2026-12-11T12:00:00Z") };
  const global = new RegrasGlobais(new MemoriaArmazenamento());
  const servidor = criarServidor({
    ia,
    config,
    agora: () => relogio.agora,
    registrar: (l) => logs.push(l),
    global: () => global,
    armazem: (id) => {
      if (!instalacoes.has(id)) instalacoes.set(id, new RegrasDaInstalacao(new MemoriaArmazenamento()));
      return instalacoes.get(id)!;
    },
  });
  return { servidor, ia, logs, instalacoes, global, relogio, config };
}

export function pedir(
  ferramenta: string,
  corpo: unknown,
  cabecalhos: Record<string, string> = {},
  instalacao = INSTALACAO,
): Request {
  return new Request(`https://lumea.test/v1/${ferramenta}`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "X-Lumea-Instalacao": instalacao,
      "X-Lumea-Idioma": "pt-BR",
      ...cabecalhos,
    },
    body: typeof corpo === "string" ? corpo : JSON.stringify(corpo),
  });
}
