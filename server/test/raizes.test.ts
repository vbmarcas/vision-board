import "reflect-metadata";
import { X509Certificate } from "@peculiar/x509";
import { createHash } from "node:crypto";
import { describe, expect, it } from "vitest";
import { pemParaDer, paraBase64 } from "../src/bytes";
import { lerConfig } from "../src/config";
import { RAIZ_APP_ATTEST_PEM, RAIZ_APP_ATTEST_SHA256, RAIZ_G3_PEM, RAIZ_G3_SHA256 } from "../src/raizes";
import { criarRaiz } from "./apple-falsa";

const impressao = (der: Uint8Array) => createHash("sha256").update(der).digest("hex").toUpperCase();

/**
 * Valores conferidos em 11/12/2026. G3: igual ao publicado pela Apple em
 * https://support.apple.com/en-us/126047. App Attest: a Apple não publica;
 * é a do arquivo baixado de www.apple.com/certificateauthority.
 * Se o texto de src/raizes.ts mudar, estes testes travam.
 */
const G3_ESPERADA = "63343ABFB89A6A03EBB57E9B3F5FA7BE7C4F5C756F3017B3A8C488C3653E9179";
const APP_ATTEST_ESPERADA = "1CB9823BA28BA6AD2D33A006941DE2AE4F513EF1D4E831B9F7E0FA7B6242C932";

describe("raízes da Apple no código", () => {
  it("Apple Root CA - G3: a impressão digital SHA-256 é a publicada pela Apple", () => {
    const [der] = pemParaDer(RAIZ_G3_PEM);
    expect(impressao(der)).toBe(G3_ESPERADA);
    expect(RAIZ_G3_SHA256).toBe(G3_ESPERADA);
  });

  it("Apple App Attestation Root CA: a impressão digital SHA-256 não mudou", () => {
    const [der] = pemParaDer(RAIZ_APP_ATTEST_PEM);
    expect(impressao(der)).toBe(APP_ATTEST_ESPERADA);
    expect(RAIZ_APP_ATTEST_SHA256).toBe(APP_ATTEST_ESPERADA);
  });

  it("são as raízes certas: nome, autoassinadas, de autoridade, válidas até 2039 e 2045", async () => {
    const g3 = new X509Certificate(pemParaDer(RAIZ_G3_PEM)[0]);
    const aa = new X509Certificate(pemParaDer(RAIZ_APP_ATTEST_PEM)[0]);
    expect(g3.subject).toContain("CN=Apple Root CA - G3");
    expect(aa.subject).toContain("CN=Apple App Attestation Root CA");
    expect(await g3.isSelfSigned()).toBe(true);
    expect(await aa.isSelfSigned()).toBe(true);
    expect(g3.notAfter.toISOString().slice(0, 10)).toBe("2039-04-30");
    expect(aa.notAfter.toISOString().slice(0, 10)).toBe("2045-03-15");
  });

  it("sem segredo, a configuração usa as raízes do código", () => {
    const config = lerConfig({});
    expect(config.atestado.raizes.map(impressao)).toEqual([APP_ATTEST_ESPERADA]);
    expect(config.assinatura.raizes.map(impressao)).toEqual([G3_ESPERADA]);
    const vazio = lerConfig({ APPLE_RAIZ_APP_ATTEST: "  ", APPLE_RAIZ_G3: "" });
    expect(vazio.atestado.raizes.map(impressao)).toEqual([APP_ATTEST_ESPERADA]);
    expect(vazio.assinatura.raizes.map(impressao)).toEqual([G3_ESPERADA]);
  });

  it("com o segredo preenchido, o segredo tem prioridade (PEM ou base64 puro)", async () => {
    const outra = await criarRaiz("CN=Raiz trocada sem deploy");
    const der = new Uint8Array(outra.certificado.rawData);
    const config = lerConfig({ APPLE_RAIZ_APP_ATTEST: outra.pem, APPLE_RAIZ_G3: paraBase64(der) });
    expect(config.atestado.raizes.map(impressao)).toEqual([impressao(der)]);
    expect(config.assinatura.raizes.map(impressao)).toEqual([impressao(der)]);
  });
});
