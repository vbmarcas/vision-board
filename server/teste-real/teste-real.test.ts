/**
 * `npm run teste-real`: chama a IA DE VERDADE e GASTA DINHEIRO (centavos).
 *
 * Só roda com a chave em server/.dev.vars (ANTHROPIC_API_KEY=...). Faz:
 *   3 planos de exemplo + 1 mural + 1 revisão,
 * mostra as respostas, os tokens, o tempo de cada chamada e o custo estimado
 * por pessoa no onboarding (3 planos + 1 mural).
 *
 * O `npm test` comum nunca roda este arquivo.
 */
import { existsSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { beforeAll, describe, expect, it } from "vitest";
import { pemParaDer } from "../src/bytes";
import { lerConfig, type Config } from "../src/config";
import type { Ferramenta } from "../src/contrato";
import { IAClaude, type IA, type PedidoIA, type RespostaIA, type Esforco } from "../src/ia";
import { MemoriaArmazenamento, RegrasDaInstalacao, RegrasGlobais } from "../src/limites";
import { criarServidor } from "../src/servidor";
import { BUNDLE_ID, criarLoja, criarRaiz } from "../test/apple-falsa";
import { pedir } from "../test/ajuda";

// ------------------------------------------------------------- a chave

function lerDevVars(): Record<string, string> {
  const arquivo = fileURLToPath(new URL("../.dev.vars", import.meta.url).href);
  if (!existsSync(arquivo)) return {};
  const valores: Record<string, string> = {};
  for (const linha of readFileSync(arquivo, "utf8").split(/\r?\n/)) {
    const m = linha.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m) valores[m[1]] = m[2].replace(/^["']|["']$/g, "");
  }
  return valores;
}

const vars = lerDevVars();
const CHAVE = vars.ANTHROPIC_API_KEY ?? "";

// ------------------------------------------------- preço (US$ por milhão)

/**
 * Preços da Anthropic em 11/12/2026 (skill claude-api). Conferir em
 * https://platform.claude.com/docs/en/about-claude/pricing antes de decidir.
 * Escrita no cache = 1,25 × entrada (cache de 5 minutos).
 */
const PRECOS: Record<string, { entrada: number; saida: number; cacheLeitura: number }> = {
  "claude-opus-5-5": { entrada: 4, saida: 20, cacheLeitura: 0.2 },
  "claude-sonnet-5-5": { entrada: 2, saida: 10, cacheLeitura: 0.1 },
  "claude-haiku-5-5": { entrada: 0.1, saida: 0.5, cacheLeitura: 0.01 },
};

interface Registro {
  ferramenta: Ferramenta;
  modelo: string;
  ms: number;
  resultado: RespostaIA["tipo"];
  entrada: number;
  saida: number;
  cacheLeitura: number;
  cacheEscrita: number;
}

function custo(r: Registro): number | null {
  const p = PRECOS[r.modelo.replace(/-\d{8}$/, "")];
  if (!p) return null;
  return (r.entrada * p.entrada + r.saida * p.saida + r.cacheLeitura * p.cacheLeitura + r.cacheEscrita * p.entrada * 1.25) / 1e6;
}

/** Envolve a IA de verdade para anotar tokens e tempo de cada chamada (nada de conteúdo). */
class IAAnotada implements IA {
  registros: Registro[] = [];
  constructor(private ia: IA) {}
  async gerar(p: PedidoIA): Promise<RespostaIA> {
    const inicio = Date.now();
    const r = await this.ia.gerar(p);
    this.registros.push({ ferramenta: p.ferramenta, modelo: r.modelo, ms: Date.now() - inicio, resultado: r.tipo, ...r.tokens });
    return r;
  }
}

// ------------------------------------------------------------- exemplos

const METAS = [
  { sonho: "quero emagrecer e ter energia para brincar com meus filhos", area: "health_body", prazo: "90d" },
  { sonho: "juntar dinheiro para uma reserva de emergência e parar de viver no limite", area: "finances", prazo: "ano" },
  { sonho: "ter mais paz, meditar e me sentir conectada comigo mesma", area: "spirituality", prazo: "90d" },
];

describe("teste com a IA de verdade", () => {
  let config: Config;
  let ia: IAAnotada;
  let servidor: (r: Request) => Promise<Response>;
  let assinatura: string;
  const planos: { meta: { texto: string }; habitos: { titulo: string; frequencia: string; vezesPorPeriodo: number }[] }[] = [];

  beforeAll(async () => {
    if (!CHAVE) return;
    const raiz = await criarRaiz();
    const loja = await criarLoja(raiz);
    assinatura = await loja.transacao();
    config = {
      ...lerConfig({ ...vars, EXIGIR_ATESTADO: "false" }),
      assinatura: { raizes: pemParaDer(raiz.pem), bundleId: BUNDLE_ID, ambientes: ["Sandbox"], produtos: [] },
      tempoTotalMs: 60_000, // aqui medimos o tempo; o limite de 25 s fica para produção
    };
    ia = new IAAnotada(new IAClaude({ apiKey: CHAVE, modelo: config.modelo, esforco: config.esforco as Esforco }));
    const regras = new RegrasDaInstalacao(new MemoriaArmazenamento());
    const global = new RegrasGlobais(new MemoriaArmazenamento());
    servidor = criarServidor({ ia, config, armazem: () => regras, global: () => global, registrar: () => {} });
    console.log(`\nModelo: ${config.modelo} · esforço: ${config.esforco}\n`);
  });

  it("tem a chave em server/.dev.vars", () => {
    expect(
      CHAVE,
      "Sem chave: crie server/.dev.vars com a linha ANTHROPIC_API_KEY=... (ver server/README.md). Nada foi gasto.",
    ).not.toBe("");
  });

  it.each(METAS.map((m, i) => [i + 1, m] as const))("plano %i", async (_i, meta) => {
    if (!CHAVE) return;
    const r = await servidor(pedir("plano", { ...meta, idioma: "pt-BR" }));
    const corpo = await r.json();
    console.log(`\n--- plano: "${meta.sonho}" → ${r.status}\n${JSON.stringify(corpo, null, 2)}`);
    expect(r.status).toBe(200);
    planos.push(corpo as (typeof planos)[number]);
  });

  it("mural (com as 3 metas)", async () => {
    if (!CHAVE) return;
    const metas = planos.map((p, i) => ({ id: `M${i + 1}`, area: METAS[i].area, texto: p.meta.texto }));
    const r = await servidor(pedir("mural", { metas, focoDoMes: "health_body", quantidade: 3, idioma: "pt-BR" }));
    const corpo = await r.json();
    console.log(`\n--- mural → ${r.status}\n${JSON.stringify(corpo, null, 2)}`);
    expect(r.status).toBe(200);
  });

  it("revisão", async () => {
    if (!CHAVE) return;
    const plano = planos[0];
    const r = await servidor(
      pedir(
        "revisao",
        {
          meta: { texto: plano.meta.texto, area: "health_body" },
          habitos: plano.habitos.map((h) => ({ titulo: h.titulo, frequencia: h.frequencia, vezesPorPeriodo: h.vezesPorPeriodo, cumpridasNaSemana: 1 })),
          respostas: { deuCerto: "Consegui caminhar no domingo", travou: "Choveu e cheguei cansada do trabalho", muda: "Quero algo que caiba na semana" },
          idioma: "pt-BR",
        },
        { "X-Lumea-Assinatura": assinatura },
      ),
    );
    const corpo = await r.json();
    console.log(`\n--- revisão → ${r.status}\n${JSON.stringify(corpo, null, 2)}`);
    expect(r.status).toBe(200);
  });

  it("relatório de tokens e custo", () => {
    if (!CHAVE) return;
    const linhas = ia.registros.map((r) => {
      const c = custo(r);
      return `${r.ferramenta.padEnd(8)} ${r.resultado.padEnd(16)} ${String(r.ms).padStart(6)} ms  entrada ${String(r.entrada).padStart(5)}  saída ${String(r.saida).padStart(5)}  cache lido ${String(r.cacheLeitura).padStart(5)}  cache escrito ${String(r.cacheEscrita).padStart(5)}  ${c === null ? "preço desconhecido" : `US$ ${c.toFixed(4)}`}  (${r.modelo})`;
    });
    const somar = (f: (r: Registro) => boolean) =>
      ia.registros.filter(f).reduce((s, r) => s + (custo(r) ?? NaN), 0);
    const onboarding = somar((r) => r.ferramenta === "plano" || r.ferramenta === "mural");
    const revisao = somar((r) => r.ferramenta === "revisao");
    console.log(
      [
        "",
        "================= tokens e custo =================",
        ...linhas,
        "",
        `Custo estimado por pessoa no onboarding (3 planos + 1 mural): US$ ${onboarding.toFixed(4)}`,
        `Custo estimado por revisão semanal: US$ ${revisao.toFixed(4)}`,
        "Tentativas extras (fora do formato) entram na conta acima.",
        "==================================================",
      ].join("\n"),
    );
  });
});
