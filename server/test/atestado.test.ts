import { beforeAll, describe, expect, it } from "vitest";
import { pemParaDer } from "../src/bytes";
import type { Config } from "../src/config";
import { lerConfig } from "../src/config";
import { APP_ID, cabecalhoAtestado, criarAparelho, criarRaiz, type RaizFalsa } from "./apple-falsa";
import { INSTALACAO, montar, OUTRA_INSTALACAO, pedir, PEDIDO_PLANO } from "./ajuda";

let raiz: RaizFalsa;
let outraRaiz: RaizFalsa;
let config: Partial<Config>;

beforeAll(async () => {
  raiz = await criarRaiz();
  outraRaiz = await criarRaiz("CN=Raiz de outra pessoa");
  config = {
    exigirAtestado: true,
    atestado: { raizes: pemParaDer(raiz.pem), appId: APP_ID, aceitarDesenvolvimento: false },
  };
});

const CORPO = JSON.stringify(PEDIDO_PLANO);

describe("401: App Attest (com EXIGIR_ATESTADO ligado)", () => {
  it("1ª chamada com atestado + asserção → 200; seguintes só com asserção → 200", async () => {
    const aparelho = await criarAparelho(raiz);
    const { servidor, ia } = montar({ config });
    const atestado = await aparelho.atestado(INSTALACAO);
    const a1 = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    const r1 = await servidor(pedir("plano", CORPO, { "X-Lumea-Atestado": cabecalhoAtestado(aparelho.keyId, a1, atestado) }));
    expect(r1.status).toBe(200);

    const a2 = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    const r2 = await servidor(pedir("plano", CORPO, { "X-Lumea-Atestado": cabecalhoAtestado(aparelho.keyId, a2) }));
    expect(r2.status).toBe(200);
    expect(ia.pedidos).toHaveLength(2);
  });

  async function codigo(cabecalho: string | null, corpo = CORPO, instalacao = INSTALACAO, cfg = config) {
    const { servidor, ia } = montar({ config: cfg });
    const r = await servidor(pedir("plano", corpo, cabecalho === null ? {} : { "X-Lumea-Atestado": cabecalho }, instalacao));
    if (r.status === 401) {
      expect(await r.json()).toEqual({ erro: "atestado_invalido" });
      expect(ia.pedidos).toHaveLength(0);
    }
    return r.status;
  }

  it("sem cabeçalho → 401", async () => {
    expect(await codigo(null)).toBe(401);
    expect(await codigo("")).toBe(401);
    expect(await codigo("lixo")).toBe(401);
  });

  it("só asserção, de uma chave que o servidor nunca viu → 401", async () => {
    const aparelho = await criarAparelho(raiz);
    const a = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    expect(await codigo(cabecalhoAtestado(aparelho.keyId, a))).toBe(401);
  });

  it("atestado de uma cadeia que não sobe até a raiz da Apple → 401", async () => {
    const pirata = await criarAparelho(outraRaiz);
    const at = await pirata.atestado(INSTALACAO);
    const a = await pirata.assercao(INSTALACAO, "/v1/plano", CORPO);
    expect(await codigo(cabecalhoAtestado(pirata.keyId, a, at))).toBe(401);
  });

  it("atestado de outro app → 401", async () => {
    const aparelho = await criarAparelho(raiz);
    const at = await aparelho.atestado(INSTALACAO, { appId: "ZZZZZ99999.com.outro" });
    const a = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    expect(await codigo(cabecalhoAtestado(aparelho.keyId, a, at))).toBe(401);
  });

  it("atestado feito para outra instalação → 401 (nonce não confere)", async () => {
    const aparelho = await criarAparelho(raiz);
    const at = await aparelho.atestado(OUTRA_INSTALACAO);
    const a = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    expect(await codigo(cabecalhoAtestado(aparelho.keyId, a, at))).toBe(401);
  });

  it("nonce do certificado trocado → 401", async () => {
    const aparelho = await criarAparelho(raiz);
    const at = await aparelho.atestado(INSTALACAO, { trocarNonce: true });
    const a = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    expect(await codigo(cabecalhoAtestado(aparelho.keyId, a, at))).toBe(401);
  });

  it("chave de desenvolvimento: 401 em produção, 200 quando o ambiente de desenvolvimento é aceito", async () => {
    const aparelho = await criarAparelho(raiz);
    const at = await aparelho.atestado(INSTALACAO, { aaguid: "appattestdevelop" });
    const a = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO, { contador: 1 });
    const cab = cabecalhoAtestado(aparelho.keyId, a, at);
    expect(await codigo(cab)).toBe(401);
    expect(await codigo(cab, CORPO, INSTALACAO, { ...config, atestado: { ...config.atestado!, aceitarDesenvolvimento: true } })).toBe(200);
  });

  it("asserção de outro corpo (pedido alterado no caminho) → 401", async () => {
    const aparelho = await criarAparelho(raiz);
    const at = await aparelho.atestado(INSTALACAO);
    const a = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    const alterado = JSON.stringify({ ...PEDIDO_PLANO, sonho: "outro sonho" });
    expect(await codigo(cabecalhoAtestado(aparelho.keyId, a, at), alterado)).toBe(401);
  });

  it("asserção repetida (mesmo contador) → 401 na 2ª vez", async () => {
    const aparelho = await criarAparelho(raiz);
    const { servidor } = montar({ config });
    const at = await aparelho.atestado(INSTALACAO);
    const a1 = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    expect((await servidor(pedir("plano", CORPO, { "X-Lumea-Atestado": cabecalhoAtestado(aparelho.keyId, a1, at) }))).status).toBe(200);
    const a2 = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    const cab2 = cabecalhoAtestado(aparelho.keyId, a2);
    expect((await servidor(pedir("plano", CORPO, { "X-Lumea-Atestado": cab2 }))).status).toBe(200);
    expect((await servidor(pedir("plano", CORPO, { "X-Lumea-Atestado": cab2 }))).status).toBe(401);
  });

  it("asserção assinada por outra chave → 401", async () => {
    const aparelho = await criarAparelho(raiz);
    const intruso = await criarAparelho(raiz);
    const { servidor } = montar({ config });
    const at = await aparelho.atestado(INSTALACAO);
    const a1 = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    expect((await servidor(pedir("plano", CORPO, { "X-Lumea-Atestado": cabecalhoAtestado(aparelho.keyId, a1, at) }))).status).toBe(200);
    const falsa = await intruso.assercao(INSTALACAO, "/v1/plano", CORPO, { contador: 9 });
    expect((await servidor(pedir("plano", CORPO, { "X-Lumea-Atestado": cabecalhoAtestado(aparelho.keyId, falsa) }))).status).toBe(401);
  });

  it("raiz da Apple não configurada, com o atestado exigido → 401 (fecha, não abre)", async () => {
    const aparelho = await criarAparelho(raiz);
    const at = await aparelho.atestado(INSTALACAO);
    const a = await aparelho.assercao(INSTALACAO, "/v1/plano", CORPO);
    const semRaiz = { ...config, atestado: { ...config.atestado!, raizes: [] } };
    expect(await codigo(cabecalhoAtestado(aparelho.keyId, a, at), CORPO, INSTALACAO, semRaiz)).toBe(401);
  });

  it("com EXIGIR_ATESTADO desligado (testes locais), passa sem cabeçalho", async () => {
    expect(await codigo(null, CORPO, INSTALACAO, { exigirAtestado: false })).toBe(200);
  });

  it("EXIGIR_ATESTADO vem ligado se não for exatamente \"false\"", () => {
    expect(lerConfig({}).exigirAtestado).toBe(true);
    expect(lerConfig({ EXIGIR_ATESTADO: "true" }).exigirAtestado).toBe(true);
    expect(lerConfig({ EXIGIR_ATESTADO: "nao" }).exigirAtestado).toBe(true);
    expect(lerConfig({ EXIGIR_ATESTADO: "false" }).exigirAtestado).toBe(false);
  });
});
