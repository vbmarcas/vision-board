import { beforeAll, describe, expect, it } from "vitest";
import { assinaturaAtiva, type ConfigAssinatura } from "../src/assinatura";
import { paraBase64, pemParaDer } from "../src/bytes";
import { BUNDLE_ID, criarLoja, criarRaiz, type LojaFalsa, type RaizFalsa } from "./apple-falsa";
import { montar, pedir, PEDIDO_REVISAO } from "./ajuda";

let raiz: RaizFalsa;
let loja: LojaFalsa;
let lojaPirata: LojaFalsa;
let lojaSemMarca: LojaFalsa;
let cfg: ConfigAssinatura;
const agora = () => new Date();

beforeAll(async () => {
  raiz = await criarRaiz();
  loja = await criarLoja(raiz);
  lojaPirata = await criarLoja(await criarRaiz("CN=Raiz pirata"));
  lojaSemMarca = await criarLoja(raiz, { semMarcaApple: true });
  cfg = { raizes: pemParaDer(raiz.pem), bundleId: BUNDLE_ID, ambientes: ["Production", "Sandbox"], produtos: [] };
});

describe("402: assinatura do StoreKit", () => {
  it("revisão sem assinatura → 402 e não chega à IA", async () => {
    const { servidor, ia } = montar({ config: { assinatura: cfg } });
    const r = await servidor(pedir("revisao", PEDIDO_REVISAO));
    expect(r.status).toBe(402);
    expect(await r.json()).toEqual({ erro: "assinatura_necessaria" });
    expect(ia.pedidos).toHaveLength(0);
  });

  it("revisão com assinatura ativa → 200", async () => {
    const { servidor } = montar({ config: { assinatura: cfg } });
    const r = await servidor(pedir("revisao", PEDIDO_REVISAO, { "X-Lumea-Assinatura": await loja.transacao() }));
    expect(r.status).toBe(200);
  });

  it("revisão com assinatura vencida → 402", async () => {
    const { servidor } = montar({ config: { assinatura: cfg } });
    const jws = await loja.transacao({ expiresDate: Date.now() - 1000 });
    expect((await servidor(pedir("revisao", PEDIDO_REVISAO, { "X-Lumea-Assinatura": jws }))).status).toBe(402);
  });
});

describe("conferência da transação assinada", () => {
  it("período de teste grátis conta como pago", async () => {
    const jws = await loja.transacao({ offerType: 1, offerDiscountType: "FREE_TRIAL" });
    expect(await assinaturaAtiva(jws, cfg, agora())).toBe(true);
  });

  const recusadas: [string, () => Promise<string>][] = [
    ["vencida", () => loja.transacao({ expiresDate: Date.now() - 1 })],
    ["reembolsada", () => loja.transacao({ revocationDate: Date.now() - 1000 })],
    ["de outro app", () => loja.transacao({ bundleId: "com.outro.app" })],
    ["compra que não é assinatura", () => loja.transacao({ type: "Non-Consumable", expiresDate: undefined })],
    ["sem data de vencimento", () => loja.transacao({ expiresDate: undefined })],
    ["ambiente desconhecido", () => loja.transacao({ environment: "Xcode" })],
    ["assinada por uma raiz que não é a da Apple", () => lojaPirata.transacao()],
    ["certificados sem as marcas da Apple", () => lojaSemMarca.transacao()],
    [
      "conteúdo alterado depois de assinado",
      async () => {
        const [h, p, s] = (await loja.transacao({ expiresDate: Date.now() - 1 })).split(".");
        const payload = JSON.parse(Buffer.from(p, "base64url").toString());
        payload.expiresDate = Date.now() + 86_400_000;
        return `${h}.${Buffer.from(JSON.stringify(payload)).toString("base64url")}.${s}`;
      },
    ],
    ["texto qualquer", async () => "nao.e.jws"],
    ["vazio", async () => ""],
  ];
  it.each(recusadas)("%s → não conta como paga", async (_nome, gerar) => {
    expect(await assinaturaAtiva(await gerar(), cfg, agora())).toBe(false);
  });

  it("só produção quando o Sandbox não está na lista", async () => {
    const jws = await loja.transacao({ environment: "Sandbox" });
    expect(await assinaturaAtiva(jws, { ...cfg, ambientes: ["Production"] }, agora())).toBe(false);
    expect(await assinaturaAtiva(await loja.transacao({ environment: "Production" }), { ...cfg, ambientes: ["Production"] }, agora())).toBe(true);
  });

  it("lista de produtos, quando preenchida, é respeitada", async () => {
    const so = { ...cfg, produtos: ["lumea.mensal"] };
    expect(await assinaturaAtiva(await loja.transacao({ productId: "lumea.anual" }), so, agora())).toBe(false);
    expect(await assinaturaAtiva(await loja.transacao({ productId: "lumea.mensal" }), so, agora())).toBe(true);
  });

  it("a raiz também vale em base64 puro (o .cer da Apple convertido, sem BEGIN/END)", async () => {
    const base64 = paraBase64(new Uint8Array(raiz.certificado.rawData));
    expect(await assinaturaAtiva(await loja.transacao(), { ...cfg, raizes: pemParaDer(base64) }, agora())).toBe(true);
  });

  it("sem a raiz configurada, nada conta como pago (fecha, não abre)", async () => {
    expect(await assinaturaAtiva(await loja.transacao(), { ...cfg, raizes: [] }, agora())).toBe(false);
  });
});
