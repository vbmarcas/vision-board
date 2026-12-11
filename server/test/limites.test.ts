import { beforeAll, describe, expect, it } from "vitest";
import { pemParaDer } from "../src/bytes";
import type { Config } from "../src/config";
import { Instalacao, MemoriaArmazenamento, RegrasDaInstalacao, ArmazemDurable } from "../src/limites";
import { SEM_TOKENS } from "../src/ia";
import { BUNDLE_ID, criarLoja, criarRaiz, type LojaFalsa } from "./apple-falsa";
import { INSTALACAO, montar, OUTRA_INSTALACAO, pedir, PEDIDO_MURAL, PEDIDO_PLANO, RESPOSTA_MURAL, ok } from "./ajuda";

let loja: LojaFalsa;
let configPago: Partial<Config>;
beforeAll(async () => {
  const raiz = await criarRaiz();
  loja = await criarLoja(raiz);
  configPago = {
    assinatura: { raizes: pemParaDer(raiz.pem), bundleId: BUNDLE_ID, ambientes: ["Sandbox"], produtos: [] },
  };
});

describe("429: limite de 30 chamadas por dia por instalação", () => {
  it("a 31ª chamada do dia é 429 e não chega à IA", async () => {
    const { servidor, ia } = montar();
    for (let i = 0; i < 30; i++) expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(200);
    const r = await servidor(pedir("plano", PEDIDO_PLANO));
    expect(r.status).toBe(429);
    expect(await r.json()).toEqual({ erro: "limite_do_dia" });
    expect(ia.pedidos).toHaveLength(30);
  });

  it("o limite é por instalação", async () => {
    const { servidor } = montar({ config: { limiteDia: 2 } });
    await servidor(pedir("plano", PEDIDO_PLANO));
    await servidor(pedir("plano", PEDIDO_PLANO));
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(429);
    expect((await servidor(pedir("plano", PEDIDO_PLANO, {}, OUTRA_INSTALACAO))).status).toBe(200);
  });

  it("no dia seguinte (UTC) a conta zera", async () => {
    const { servidor, relogio } = montar({ config: { limiteDia: 1 } });
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(200);
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(429);
    relogio.agora = new Date("2026-12-12T00:00:01Z");
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(200);
  });

  it("chamada que falhou (503) também conta, porque gastou a IA", async () => {
    const { servidor } = montar({ config: { limiteDia: 1 }, responder: () => ok({}) });
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(503);
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(429);
  });

  it("pedido malformado (400) não conta", async () => {
    const { servidor } = montar({ config: { limiteDia: 1 } });
    expect((await servidor(pedir("plano", { ...PEDIDO_PLANO, area: "x" }))).status).toBe(400);
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(200);
  });
});

describe("402: 1 mural grátis na vida da instalação", () => {
  it("o 1º mural é grátis; o 2º sem assinatura é 402", async () => {
    const { servidor, ia } = montar();
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(200);
    const r = await servidor(pedir("mural", PEDIDO_MURAL));
    expect(r.status).toBe(402);
    expect(await r.json()).toEqual({ erro: "assinatura_necessaria" });
    expect(ia.pedidos).toHaveLength(1);
  });

  it("com assinatura, os murais seguintes passam", async () => {
    const { servidor } = montar({ config: configPago });
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(200);
    for (let i = 0; i < 3; i++) {
      const r = await servidor(pedir("mural", PEDIDO_MURAL, { "X-Lumea-Assinatura": await loja.transacao() }));
      expect(r.status).toBe(200);
    }
  });

  it("mural grátis que falhou (503) não gasta o grátis", async () => {
    let vez = 0;
    const { servidor } = montar({ responder: () => (++vez <= 2 ? ok({}) : ok(RESPOSTA_MURAL)) });
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(503);
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(200);
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(402);
  });

  it("o mural grátis é por instalação", async () => {
    const { servidor } = montar();
    expect((await servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(200);
    expect((await servidor(pedir("mural", PEDIDO_MURAL, {}, OUTRA_INSTALACAO))).status).toBe(200);
  });

  it("dois murais grátis ao mesmo tempo: só um passa", async () => {
    let liberar!: () => void;
    const portao = new Promise<void>((r) => (liberar = r));
    const { servidor } = montar({
      responder: async () => {
        await portao;
        return ok(RESPOSTA_MURAL);
      },
    });
    const a = servidor(pedir("mural", PEDIDO_MURAL));
    const b = servidor(pedir("mural", PEDIDO_MURAL));
    await new Promise((r) => setTimeout(r, 20));
    liberar();
    const codigos = [(await a).status, (await b).status].sort();
    expect(codigos).toEqual([200, 402]);
  });
});

describe("regras da instalação, direto", () => {
  const base = { dia: "2026-12-11", agoraMs: 1_000_000, limiteDia: 30, limiteMuralGratis: 1 };

  it("reserva de mural grátis vence em 60 s se o servidor cair no meio", async () => {
    const regras = new RegrasDaInstalacao(new MemoriaArmazenamento());
    expect(await regras.reservar({ ...base, ferramenta: "mural", pago: false })).toBe("ok");
    expect(await regras.reservar({ ...base, ferramenta: "mural", pago: false })).toBe("precisa-assinatura");
    expect(await regras.reservar({ ...base, agoraMs: base.agoraMs + 61_000, ferramenta: "mural", pago: false })).toBe("ok");
  });

  it("o estado guarda só números e datas, nenhum texto da pessoa", async () => {
    const memoria = new MemoriaArmazenamento();
    const regras = new RegrasDaInstalacao(memoria);
    await regras.reservar({ ...base, ferramenta: "mural", pago: false });
    await regras.concluir({ ferramenta: "mural", pago: false, sucesso: true });
    expect([...memoria.dados.keys()].sort()).toEqual(["muraisGratis", "muralGratisReservadoEm", "uso"]);
    expect(memoria.dados.get("uso")).toEqual({ dia: "2026-12-11", chamadas: 1 });
  });

  it("o Durable Object responde às mesmas operações pelo fetch", async () => {
    const dobj = new Instalacao({ storage: new MemoriaArmazenamento() });
    const armazem = new ArmazemDurable({ fetch: (url, init) => dobj.fetch(new Request(url, init)) });
    expect(await armazem.reservar({ ...base, ferramenta: "plano", pago: false, limiteDia: 1 })).toBe("ok");
    expect(await armazem.reservar({ ...base, ferramenta: "plano", pago: false, limiteDia: 1 })).toBe("limite-dia");
    expect(await armazem.lerChave()).toBeNull();
    expect(await armazem.confirmarChave({ keyId: "k", chavePublica: "p", contador: 0, nova: true })).toBe(true);
    expect(await armazem.confirmarChave({ keyId: "k", chavePublica: "p", contador: 1, nova: false })).toBe(true);
    expect(await armazem.confirmarChave({ keyId: "k", chavePublica: "p", contador: 1, nova: false })).toBe(false);
    expect(await armazem.lerChave()).toEqual({ keyId: "k", chavePublica: "p", contador: 1 });
  });

  it("falha do armazenamento vira 503 (plano B), nunca 200 sem contar", async () => {
    const { servidor } = montar();
    const quebrado = montar();
    const falho = {
      reservar: async () => {
        throw new Error("Durable Object fora");
      },
      concluir: async () => undefined,
      cancelar: async () => undefined,
      lerChave: async () => null,
      confirmarChave: async () => false,
    };
    const { criarServidor } = await import("../src/servidor");
    const s = criarServidor({ ia: quebrado.ia, config: quebrado.config, armazem: () => falho, global: () => quebrado.global, registrar: () => {} });
    expect((await s(pedir("plano", PEDIDO_PLANO))).status).toBe(503);
    expect(quebrado.ia.pedidos).toHaveLength(0);
    expect((await servidor(pedir("plano", PEDIDO_PLANO, {}, INSTALACAO))).status).toBe(200);
    void SEM_TOKENS;
  });
});

describe("429: teto global do servidor (LIMITE_GLOBAL_DIA)", () => {
  it("o padrão é 3.000 chamadas por dia", async () => {
    const { lerConfig } = await import("../src/config");
    expect(lerConfig({}).limiteGlobalDia).toBe(3000);
    expect(lerConfig({ LIMITE_GLOBAL_DIA: "500" }).limiteGlobalDia).toBe(500);
  });

  it("conta todas as instalações juntas; acima do teto, 429 sem chegar à IA", async () => {
    const { servidor, ia } = montar({ config: { limiteGlobalDia: 2 } });
    expect((await servidor(pedir("plano", PEDIDO_PLANO, {}, INSTALACAO))).status).toBe(200);
    expect((await servidor(pedir("plano", PEDIDO_PLANO, {}, OUTRA_INSTALACAO))).status).toBe(200);
    const r = await servidor(pedir("plano", PEDIDO_PLANO, {}, "11111111-2222-4333-8444-555555555555"));
    expect(r.status).toBe(429);
    expect(await r.json()).toEqual({ erro: "limite_global" });
    expect(ia.pedidos).toHaveLength(2);
  });

  it("barrada pelo teto global, a chamada não gasta o limite da instalação nem o mural grátis", async () => {
    const m = montar({ config: { limiteGlobalDia: 1, limiteDia: 2 } });
    expect((await m.servidor(pedir("plano", PEDIDO_PLANO, {}, OUTRA_INSTALACAO))).status).toBe(200);
    expect((await m.servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(429);
    expect((await m.servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(429);
    // No dia seguinte, o teto zera e a instalação ainda tem o mural grátis e as 2 chamadas.
    m.relogio.agora = new Date("2026-12-12T08:00:00Z");
    m.config.limiteGlobalDia = 10;
    expect((await m.servidor(pedir("mural", PEDIDO_MURAL))).status).toBe(200);
    expect((await m.servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(200);
    expect((await m.servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(429);
  });

  it("barrada pelo limite da instalação (429 ou 402), a chamada não gasta o teto global", async () => {
    const { servidor } = montar({ config: { limiteGlobalDia: 2, limiteDia: 1 } });
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(200);
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(429);
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(429);
    expect((await servidor(pedir("plano", PEDIDO_PLANO, {}, OUTRA_INSTALACAO))).status).toBe(200);
  });

  it("no dia seguinte (UTC) o teto zera", async () => {
    const { servidor, relogio } = montar({ config: { limiteGlobalDia: 1 } });
    expect((await servidor(pedir("plano", PEDIDO_PLANO))).status).toBe(200);
    expect((await servidor(pedir("plano", PEDIDO_PLANO, {}, OUTRA_INSTALACAO))).status).toBe(429);
    relogio.agora = new Date("2026-12-12T00:00:01Z");
    expect((await servidor(pedir("plano", PEDIDO_PLANO, {}, OUTRA_INSTALACAO))).status).toBe(200);
  });

  it("o Durable Object único responde ao teto pelo fetch e guarda só o dia e o número", async () => {
    const { ContadorGlobalDurable } = await import("../src/limites");
    const memoria = new MemoriaArmazenamento();
    const dobj = new Instalacao({ storage: memoria });
    const global = new ContadorGlobalDurable({ fetch: (url, init) => dobj.fetch(new Request(url, init)) });
    expect(await global.reservar({ dia: "2026-12-11", limite: 2 })).toBe(true);
    expect(await global.reservar({ dia: "2026-12-11", limite: 2 })).toBe(true);
    expect(await global.reservar({ dia: "2026-12-11", limite: 2 })).toBe(false);
    expect([...memoria.dados.entries()]).toEqual([["usoGlobal", { dia: "2026-12-11", chamadas: 2 }]]);
  });

  it("muitas chamadas ao mesmo tempo não passam do teto", async () => {
    const { RegrasGlobais } = await import("../src/limites");
    const global = new RegrasGlobais(new MemoriaArmazenamento());
    const resultados = await Promise.all(Array.from({ length: 50 }, () => global.reservar({ dia: "2026-12-11", limite: 30 })));
    expect(resultados.filter(Boolean)).toHaveLength(30);
  });
});
