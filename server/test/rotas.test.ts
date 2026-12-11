import { beforeAll, describe, expect, it } from "vitest";
import { pemParaDer } from "../src/bytes";
import type { Config } from "../src/config";
import { SaidaMural, SaidaPlano, SaidaRevisao } from "../src/contrato";
import { SEM_TOKENS } from "../src/ia";
import { BUNDLE_ID, criarLoja, criarRaiz, type LojaFalsa } from "./apple-falsa";
import {
  montar,
  ok,
  pedir,
  PEDIDO_MURAL,
  PEDIDO_PLANO,
  PEDIDO_REVISAO,
  recusa,
  RESPOSTA_MURAL,
  RESPOSTA_PLANO,
  RESPOSTA_PLANO_EN,
  RESPOSTA_REVISAO,
} from "./ajuda";

let loja: LojaFalsa;
let configPago: Partial<Config>;

beforeAll(async () => {
  const raiz = await criarRaiz();
  loja = await criarLoja(raiz);
  configPago = {
    assinatura: { raizes: pemParaDer(raiz.pem), bundleId: BUNDLE_ID, ambientes: ["Production", "Sandbox"], produtos: [] },
  };
});

const assinado = async () => ({ "X-Lumea-Assinatura": await loja.transacao() });

describe("formato de saída: as 3 rotas devolvem o formato do contrato", () => {
  it("POST /v1/plano → 200 com meta, hábitos, tarefas, marcos e afirmações", async () => {
    const { servidor } = montar();
    const r = await servidor(pedir("plano", PEDIDO_PLANO));
    expect(r.status).toBe(200);
    const corpo = await r.json();
    expect(corpo).toEqual(RESPOSTA_PLANO);
    expect(SaidaPlano.safeParse({ recusa: null, resposta: corpo }).success).toBe(true);
  });

  it("apelido da meta: 1 a 2 palavras e até 16 caracteres passam (decisão 34)", async () => {
    for (const apelido of ["Japão", "Independência Já"]) {
      const resposta = { ...RESPOSTA_PLANO, meta: { ...RESPOSTA_PLANO.meta, apelido } };
      const { servidor } = montar({ responder: () => ok(resposta) });
      const r = await servidor(pedir("plano", PEDIDO_PLANO));
      expect(r.status).toBe(200);
      expect(((await r.json()) as typeof RESPOSTA_PLANO).meta.apelido).toBe(apelido);
    }
  });

  it("POST /v1/mural → 200 com murais", async () => {
    const { servidor } = montar();
    const r = await servidor(pedir("mural", PEDIDO_MURAL));
    expect(r.status).toBe(200);
    const corpo = await r.json();
    expect(corpo).toEqual(RESPOSTA_MURAL);
    expect(SaidaMural.safeParse({ recusa: null, resposta: corpo }).success).toBe(true);
  });

  it("POST /v1/revisao → 200 com sugestão e ajustes (com assinatura)", async () => {
    const { servidor } = montar({ config: configPago });
    const r = await servidor(pedir("revisao", PEDIDO_REVISAO, await assinado()));
    expect(r.status).toBe(200);
    const corpo = await r.json();
    expect(corpo).toEqual(RESPOSTA_REVISAO);
    expect(SaidaRevisao.safeParse({ recusa: null, resposta: corpo }).success).toBe(true);
  });

  it("a IA recebe as instruções da ferramenta e o pedido com a data de hoje", async () => {
    const { servidor, ia } = montar();
    await servidor(pedir("plano", PEDIDO_PLANO));
    expect(ia.pedidos).toHaveLength(1);
    const p = ia.pedidos[0];
    expect(p.ferramenta).toBe("plano");
    expect(p.sistema).toContain("transforma esse sonho numa proposta de plano");
    expect(JSON.parse(p.usuario)).toEqual({ ...PEDIDO_PLANO, hoje: "2026-12-11" });
  });
});

describe("400: pedido malformado", () => {
  const casos: [string, string, unknown, Record<string, string>?][] = [
    ["sonho vazio", "plano", { ...PEDIDO_PLANO, sonho: "   " }],
    ["sonho com mais de 500 caracteres", "plano", { ...PEDIDO_PLANO, sonho: "a".repeat(501) }],
    ["área que não existe", "plano", { ...PEDIDO_PLANO, area: "dinheiro" }],
    ["prazo fora da lista", "plano", { ...PEDIDO_PLANO, prazo: "30d" }],
    ["idioma fora da lista", "plano", { ...PEDIDO_PLANO, idioma: "es" }],
    ["sem metas", "mural", { ...PEDIDO_MURAL, metas: [] }],
    [
      "21 metas",
      "mural",
      { ...PEDIDO_MURAL, metas: Array.from({ length: 21 }, (_, i) => ({ id: `M${i}`, area: "love", texto: "x" })) },
    ],
    ["quantidade 4", "mural", { ...PEDIDO_MURAL, quantidade: 4 }],
    ["quantidade 0", "mural", { ...PEDIDO_MURAL, quantidade: 0 }],
    ["foco do mês inválido", "mural", { ...PEDIDO_MURAL, focoDoMes: "x" }],
    [
      "ids de meta repetidos",
      "mural",
      { ...PEDIDO_MURAL, metas: [PEDIDO_MURAL.metas[0], PEDIDO_MURAL.metas[0]] },
    ],
    ["resposta de revisão longa demais", "revisao", { ...PEDIDO_REVISAO, respostas: { ...PEDIDO_REVISAO.respostas, travou: "a".repeat(1001) } }],
    ["corpo que não é JSON", "plano", "isto não é json"],
    ["instalação que não é UUID", "plano", PEDIDO_PLANO, { "X-Lumea-Instalacao": "meu-iphone" }],
    ["idioma do cabeçalho fora da lista", "plano", PEDIDO_PLANO, { "X-Lumea-Idioma": "fr" }],
  ];
  it.each(casos)("%s", async (_nome, ferramenta, corpo, cabecalhos) => {
    const { servidor, ia } = montar();
    const r = await servidor(pedir(ferramenta, corpo, cabecalhos));
    expect(r.status).toBe(400);
    expect(await r.json()).toEqual({ erro: "pedido_malformado" });
    expect(ia.pedidos).toHaveLength(0);
  });

  it("corpo maior que 32 KB", async () => {
    const { servidor } = montar();
    const r = await servidor(pedir("plano", { ...PEDIDO_PLANO, extra: "a".repeat(40_000) }));
    expect(r.status).toBe(400);
  });

  it("rota desconhecida é 404 e GET é 405", async () => {
    const { servidor } = montar();
    expect((await servidor(pedir("visualizacao", PEDIDO_PLANO))).status).toBe(404);
    expect((await servidor(new Request("https://lumea.test/v1/plano"))).status).toBe(405);
  });
});

describe("validação da saída da IA: tenta de novo 1 vez; depois, 503", () => {
  it("1ª resposta fora do formato, 2ª certa → 200, com 2 chamadas", async () => {
    const { servidor, ia } = montar({
      responder: (_p, tentativa) =>
        tentativa === 1 ? ok({ ...RESPOSTA_PLANO, habitos: [] }) : ok(RESPOSTA_PLANO),
    });
    const r = await servidor(pedir("plano", PEDIDO_PLANO));
    expect(r.status).toBe(200);
    expect(ia.pedidos).toHaveLength(2);
  });

  it("duas respostas fora do formato → 503 e não tenta uma 3ª vez", async () => {
    const { servidor, ia } = montar({ responder: () => ok({ meta: "errado" }) });
    const r = await servidor(pedir("plano", PEDIDO_PLANO));
    expect(r.status).toBe(503);
    expect(await r.json()).toEqual({ erro: "ia_indisponivel" });
    expect(ia.pedidos).toHaveLength(2);
  });

  it("resposta que não é JSON (cortada) conta como fora do formato", async () => {
    const { servidor, ia } = montar({
      responder: () => ({ tipo: "fora-do-formato", tokens: SEM_TOKENS, modelo: "ia-falsa" }),
    });
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(503);
    expect(ia.pedidos).toHaveLength(2);
  });

  it("provedor fora do ar (erro na chamada) → 503", async () => {
    const { servidor } = montar({
      responder: () => {
        throw new Error("conexão recusada");
      },
    });
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(503);
  });

  const invalidas: [string, string, object, unknown][] = [
    ["plano com 4 hábitos", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, habitos: [...RESPOSTA_PLANO.habitos, ...RESPOSTA_PLANO.habitos] }],
    ["plano com 2 afirmações", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, afirmacoes: ["a", "b"] }],
    ["frequência inventada", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, habitos: [{ ...RESPOSTA_PLANO.habitos[0], frequencia: "quinzenal" }, RESPOSTA_PLANO.habitos[1]] }],
    ["prazo de 120 dias numa meta de 90d", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, meta: { ...RESPOSTA_PLANO.meta, prazoDias: 120 } }],
    ["marco depois do prazo", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, marcos: [{ titulo: "a", aposDias: 30 }, { titulo: "b", aposDias: 95 }] }],
    ["plano sem apelido", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, meta: { ...RESPOSTA_PLANO.meta, apelido: undefined } }],
    ["apelido vazio", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, meta: { ...RESPOSTA_PLANO.meta, apelido: "  " } }],
    ["apelido com 17 caracteres", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, meta: { ...RESPOSTA_PLANO.meta, apelido: "Independência Já!" } }],
    ["apelido com 3 palavras", "plano", PEDIDO_PLANO, { ...RESPOSTA_PLANO, meta: { ...RESPOSTA_PLANO.meta, apelido: "Ir ao Japão" } }],
    ["mural com layout 5", "mural", PEDIDO_MURAL, { murais: [{ ...RESPOSTA_MURAL.murais[0], layout: 5 }] }],
    ["subtema fora da lista", "mural", PEDIDO_MURAL, { murais: [{ ...RESPOSTA_MURAL.murais[0], subtemas: [{ id: "health_body.gym", peso: 1, palavras: [] }, { id: "family.play", peso: 1, palavras: [] }] }] }],
    ["peso 4", "mural", PEDIDO_MURAL, { murais: [{ ...RESPOSTA_MURAL.murais[0], subtemas: [{ id: "family.play", peso: 4, palavras: [] }, { id: "health_body.food", peso: 1, palavras: [] }] }] }],
    ["meta que não veio no pedido", "mural", PEDIDO_MURAL, { murais: [{ ...RESPOSTA_MURAL.murais[0], metas: ["Z9"] }] }],
    ["2 murais quando pediram 1", "mural", PEDIDO_MURAL, { murais: [RESPOSTA_MURAL.murais[0], RESPOSTA_MURAL.murais[0]] }],
    ["1 mural quando pediram 2", "mural", { ...PEDIDO_MURAL, quantidade: 2 }, RESPOSTA_MURAL],
    ["ajuste com a revisão sem hábitos", "revisao", { ...PEDIDO_REVISAO, habitos: [] }, RESPOSTA_REVISAO],
    ["ajuste num hábito que não existe", "revisao", PEDIDO_REVISAO, { ...RESPOSTA_REVISAO, ajustes: [{ habito: "Correr", vezesPorPeriodo: 2 }] }],
  ];
  it.each(invalidas)("%s → 503 depois de 2 tentativas", async (_nome, ferramenta, pedido, resposta) => {
    const { servidor, ia } = montar({ responder: () => ok(resposta), config: configPago });
    const r = await servidor(pedir(ferramenta, pedido, await assinado()));
    expect(r.status).toBe(503);
    expect(ia.pedidos).toHaveLength(2);
  });

  it("recusa e resposta juntas, ou as duas vazias, são fora do formato", async () => {
    const ambas = montar({ responder: () => ({ ...ok(RESPOSTA_PLANO), dados: { recusa: "não", resposta: RESPOSTA_PLANO } }) });
    expect((await ambas.servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(503);
    const nenhuma = montar({ responder: () => ({ ...ok(RESPOSTA_PLANO), dados: { recusa: null, resposta: null } }) });
    expect((await nenhuma.servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(503);
  });
});

describe("quantidade exata e revisão sem hábitos", () => {
  it("mural: exatamente a quantidade pedida passa (3 de 3)", async () => {
    const tres = { murais: [0, 1, 2].map((i) => ({ ...RESPOSTA_MURAL.murais[0], titulo: `Mural ${i + 1}` })) };
    const { servidor } = montar({ responder: () => ok(tres) });
    const r = await servidor(pedir("mural", { ...PEDIDO_MURAL, quantidade: 3 }));
    expect(r.status).toBe(200);
    expect(((await r.json()) as typeof tres).murais).toHaveLength(3);
  });

  it("mural: 2 de 3 na 1ª vez, 3 de 3 na 2ª → 200 com 2 chamadas", async () => {
    const mural = (i: number) => ({ ...RESPOSTA_MURAL.murais[0], titulo: `Mural ${i}` });
    const { servidor, ia } = montar({
      responder: (_p, t) => ok({ murais: t === 1 ? [mural(1), mural(2)] : [mural(1), mural(2), mural(3)] }),
    });
    expect((await servidor(pedir("mural", { ...PEDIDO_MURAL, quantidade: 3 }))).status).toBe(200);
    expect(ia.pedidos).toHaveLength(2);
  });

  it("revisão com 0 hábitos (meta só com tarefas) é aceita, e `ajustes` vem vazio", async () => {
    const semHabitos = { sugestao: "Você deu o primeiro passo. Que tal marcar a próxima tarefa para sábado?", ajustes: [] };
    const { servidor, ia } = montar({ responder: () => ok(semHabitos), config: configPago });
    const r = await servidor(pedir("revisao", { ...PEDIDO_REVISAO, habitos: [] }, await assinado()));
    expect(r.status).toBe(200);
    expect(await r.json()).toEqual(semHabitos);
    expect(JSON.parse(ia.pedidos[0].usuario).habitos).toEqual([]);
  });
});

describe("422: recusa", () => {
  it("a IA devolve `recusa` → 422 com o texto gentil, sem 2ª tentativa", async () => {
    const texto = "Essa meta pode te machucar. Que tal escrever de um jeito que cuide de você?";
    const { servidor, ia } = montar({ responder: () => recusa(texto) });
    const r = await servidor(pedir("plano", { ...PEDIDO_PLANO, sonho: "quero ficar sem comer por 10 dias" }));
    expect(r.status).toBe(422);
    expect(await r.json()).toEqual({ recusa: texto });
    expect(ia.pedidos).toHaveLength(1);
  });

  it("recusa pelos filtros de segurança do provedor → 422 com texto padrão no idioma pedido", async () => {
    const seg = () => ({ tipo: "recusa-seguranca" as const, tokens: SEM_TOKENS, modelo: "ia-falsa" });
    const pt = montar({ responder: seg });
    const rpt = await pt.servidor(pedir("plano", PEDIDO_PLANO));
    expect(rpt.status).toBe(422);
    expect(((await rpt.json()) as { recusa: string }).recusa).toMatch(/^Não consegui/);

    const en = montar({ responder: seg });
    const ren = await en.servidor(pedir("plano", { ...PEDIDO_PLANO, idioma: "en" }, { "X-Lumea-Idioma": "en" }));
    expect(ren.status).toBe(422);
    expect(((await ren.json()) as { recusa: string }).recusa).toMatch(/^I couldn't/);
  });

  it("recusa no mural grátis não gasta o mural grátis", async () => {
    let vez = 0;
    const { servidor } = montar({ responder: (p) => (++vez === 1 ? recusa("Vamos rever as metas?") : ok(RESPOSTA_MURAL)) });
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(422);
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(200);
  });
});

describe("idioma", () => {
  it("pedido em inglês chega à IA como inglês e volta em inglês", async () => {
    const { servidor, ia } = montar();
    const r = await servidor(pedir("plano", { ...PEDIDO_PLANO, idioma: "en", sonho: "I want to lose weight" }, { "X-Lumea-Idioma": "en" }));
    expect(r.status).toBe(200);
    expect(await r.json()).toEqual(RESPOSTA_PLANO_EN);
    expect(JSON.parse(ia.pedidos[0].usuario).idioma).toBe("en");
    expect(ia.pedidos[0].sistema).toContain('"en" é inglês americano');
  });

  it("as instruções de todas as ferramentas mandam responder no idioma pedido", async () => {
    const { servidor, ia } = montar({ config: configPago });
    await servidor(pedir("plano", PEDIDO_PLANO));
    await servidor(pedir("mural", PEDIDO_MURAL));
    await servidor(pedir("revisao", PEDIDO_REVISAO, await assinado()));
    expect(ia.pedidos.map((p) => p.ferramenta)).toEqual(["plano", "mural", "revisao"]);
    for (const p of ia.pedidos) {
      expect(p.sistema).toContain('"pt-BR" é português do Brasil');
      expect(p.sistema).toContain('"en" é inglês americano');
    }
  });

  it("o idioma do corpo manda quando o cabeçalho diverge", async () => {
    const { servidor, ia } = montar();
    await servidor(pedir("plano", PEDIDO_PLANO, { "X-Lumea-Idioma": "en" }));
    expect(JSON.parse(ia.pedidos[0].usuario).idioma).toBe("pt-BR");
  });
});

describe("subtema de fé", () => {
  const comFe = {
    murais: [
      {
        ...RESPOSTA_MURAL.murais[0],
        subtemas: [
          { id: "spirituality.faith", peso: 2, palavras: ["luz"] },
          { id: "spirituality.gratitude", peso: 1, palavras: [] },
          { id: "spirituality.nature", peso: 1, palavras: [] },
        ],
      },
    ],
  };
  const meta = (texto: string) => ({ ...PEDIDO_MURAL, metas: [{ id: "A1", area: "spirituality", texto }] });

  it("sem menção de fé nas metas, `spirituality.faith` sai do mural", async () => {
    const { servidor } = montar({ responder: () => ok(comFe) });
    const r = await servidor(pedir("mural", meta("Meditar 10 minutos todas as manhãs")));
    expect(r.status).toBe(200);
    const ids = ((await r.json()) as typeof RESPOSTA_MURAL).murais[0].subtemas.map((s: { id: string }) => s.id);
    expect(ids).toEqual(["spirituality.gratitude", "spirituality.nature"]);
  });

  it("com menção de fé, `spirituality.faith` fica", async () => {
    const { servidor } = montar({ responder: () => ok(comFe) });
    const r = await servidor(pedir("mural", meta("Ir à missa todo domingo e fortalecer minha fé")));
    const ids = ((await r.json()) as typeof RESPOSTA_MURAL).murais[0].subtemas.map((s: { id: string }) => s.id);
    expect(ids).toContain("spirituality.faith");
  });

  it("se tirar a fé deixar menos de 2 subtemas, a resposta é inválida e a IA tenta de novo", async () => {
    const soFe = {
      murais: [
        {
          ...RESPOSTA_MURAL.murais[0],
          subtemas: [
            { id: "spirituality.faith", peso: 2, palavras: [] },
            { id: "spirituality.yoga", peso: 1, palavras: [] },
          ],
        },
      ],
    };
    const { servidor, ia } = montar({ responder: (_p, t) => (t === 1 ? ok(soFe) : ok(RESPOSTA_MURAL)) });
    const r = await servidor(pedir("mural", meta("Praticar yoga 3 vezes por semana")));
    expect(r.status).toBe(200);
    expect(ia.pedidos).toHaveLength(2);
  });
});

describe("log sem conteúdo", () => {
  it("o log só tem rota, código, tempo e tokens, nunca o texto da pessoa nem o da IA", async () => {
    const { servidor, logs } = montar({ config: configPago });
    await servidor(pedir("plano", PEDIDO_PLANO));
    await servidor(pedir("mural", PEDIDO_MURAL));
    await servidor(pedir("revisao", PEDIDO_REVISAO, await assinado()));
    await servidor(pedir("plano", { ...PEDIDO_PLANO, sonho: "" }));
    expect(logs.map((l) => [l.rota, l.codigo])).toEqual([
      ["/v1/plano", 200],
      ["/v1/mural", 200],
      ["/v1/revisao", 200],
      ["/v1/plano", 400],
    ]);
    for (const l of logs) {
      expect(Object.keys(l).sort()).toEqual(["codigo", "ms", "rota", "tokens"]);
      expect(Object.keys(l.tokens).sort()).toEqual(["cacheEscrita", "cacheLeitura", "entrada", "saida"]);
    }
    const texto = JSON.stringify(logs);
    for (const proibido of ["emagrecer", "Perder 6 kg", "Caminhar", "Chuva", "Energia para brincar", "corpo"]) {
      expect(texto).not.toContain(proibido);
    }
    expect(logs[0].tokens.entrada).toBe(1500);
  });

  it("tokens de duas tentativas são somados no log", async () => {
    const { servidor, logs } = montar({ responder: (_p, t) => (t === 1 ? ok({}) : ok(RESPOSTA_PLANO)) });
    await servidor(pedir("plano", PEDIDO_PLANO));
    expect(logs[0].tokens).toEqual({ entrada: 3000, saida: 1200, cacheLeitura: 0, cacheEscrita: 0 });
  });
});
