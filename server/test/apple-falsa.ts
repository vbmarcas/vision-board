/**
 * Uma "Apple falsa" para os testes: raízes, certificados, atestados, asserções
 * e transações do StoreKit gerados na hora, com chaves criadas no próprio teste.
 * Nada disso vale fora dos testes.
 */
import "reflect-metadata";
import * as x509 from "@peculiar/x509";
import { juntar, paraBase64, sha256, utf8 } from "../src/bytes";
import { dadosDaAssercao, dadosDoAtestado } from "../src/atestado";

const P384 = { name: "ECDSA", namedCurve: "P-384" } as const;
const P256 = { name: "ECDSA", namedCurve: "P-256" } as const;
const SHA384 = { name: "ECDSA", hash: "SHA-384" } as const;
const SHA256 = { name: "ECDSA", hash: "SHA-256" } as const;

const umDiaAtras = () => new Date(Date.now() - 86_400_000);
const daquiUmAno = () => new Date(Date.now() + 365 * 86_400_000);

async function par(alg: typeof P384 | typeof P256): Promise<CryptoKeyPair> {
  return (await crypto.subtle.generateKey(alg, true, ["sign", "verify"])) as CryptoKeyPair;
}

const b64url = (b: Uint8Array) => paraBase64(b).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");

// ------------------------------------------------------------- CBOR (escrita)

type ValorEscrito = number | string | Uint8Array | ValorEscrito[] | { [k: string]: ValorEscrito };

function cabecalhoCbor(tipo: number, n: number): Uint8Array {
  if (n < 24) return new Uint8Array([(tipo << 5) | n]);
  if (n < 256) return new Uint8Array([(tipo << 5) | 24, n]);
  if (n < 65536) return new Uint8Array([(tipo << 5) | 25, n >> 8, n & 255]);
  return new Uint8Array([(tipo << 5) | 26, (n >>> 24) & 255, (n >> 16) & 255, (n >> 8) & 255, n & 255]);
}

export function escreverCbor(v: ValorEscrito): Uint8Array {
  if (typeof v === "number") return cabecalhoCbor(0, v);
  if (typeof v === "string") {
    const b = utf8(v);
    return juntar(cabecalhoCbor(3, b.length), b);
  }
  if (v instanceof Uint8Array) return juntar(cabecalhoCbor(2, v.length), v);
  if (Array.isArray(v)) return juntar(cabecalhoCbor(4, v.length), ...v.map(escreverCbor));
  const chaves = Object.keys(v);
  return juntar(cabecalhoCbor(5, chaves.length), ...chaves.flatMap((k) => [escreverCbor(k), escreverCbor(v[k])]));
}

// ---------------------------------------------------------------- DER

function derTamanho(n: number): Uint8Array {
  if (n < 128) return new Uint8Array([n]);
  if (n < 256) return new Uint8Array([0x81, n]);
  return new Uint8Array([0x82, n >> 8, n & 255]);
}
const der = (tag: number, conteudo: Uint8Array) => juntar(new Uint8Array([tag]), derTamanho(conteudo.length), conteudo);

function inteiroDer(x: Uint8Array): Uint8Array {
  let v = x;
  while (v.length > 1 && v[0] === 0 && !(v[1] & 0x80)) v = v.slice(1);
  if (v[0] & 0x80) v = juntar(new Uint8Array([0]), v);
  return der(0x02, v);
}
function brutaParaDer(bruta: Uint8Array): Uint8Array {
  return der(0x30, juntar(inteiroDer(bruta.slice(0, 32)), inteiroDer(bruta.slice(32))));
}

// ----------------------------------------------------------- uma raiz falsa

export interface RaizFalsa {
  pem: string;
  chaves: CryptoKeyPair;
  certificado: x509.X509Certificate;
}

export async function criarRaiz(nome = "CN=Raiz Falsa da Apple"): Promise<RaizFalsa> {
  const chaves = await par(P384);
  const certificado = await x509.X509CertificateGenerator.createSelfSigned({
    name: nome,
    keys: chaves,
    signingAlgorithm: SHA384,
    notBefore: umDiaAtras(),
    notAfter: daquiUmAno(),
    extensions: [new x509.BasicConstraintsExtension(true, undefined, true)],
  });
  return { pem: certificado.toString("pem"), chaves, certificado };
}

async function criarIntermediario(raiz: RaizFalsa, extensoes: x509.Extension[] = []) {
  const chaves = await par(P384);
  const certificado = await x509.X509CertificateGenerator.create({
    subject: "CN=Intermediario Falso",
    issuer: raiz.certificado.subject,
    publicKey: chaves.publicKey,
    signingKey: raiz.chaves.privateKey,
    signingAlgorithm: SHA384,
    notBefore: umDiaAtras(),
    notAfter: daquiUmAno(),
    extensions: [new x509.BasicConstraintsExtension(true, 0, true), ...extensoes],
  });
  return { chaves, certificado };
}

// --------------------------------------------------------------- App Attest

export const APP_ID = "ABCDE12345.br.com.lumea";

export interface AparelhoFalso {
  keyId: string;
  chaves: CryptoKeyPair;
  contador: number;
  /** Atestado (CBOR) desta chave para a instalação. */
  atestado(instalacao: string, opcoes?: { appId?: string; aaguid?: string; trocarNonce?: boolean }): Promise<Uint8Array>;
  /** Asserção (CBOR) de um pedido. Sobe o contador, a não ser que `contador` seja dado. */
  assercao(instalacao: string, caminho: string, corpo: string, opcoes?: { contador?: number; appId?: string }): Promise<Uint8Array>;
}

export async function criarAparelho(raiz: RaizFalsa): Promise<AparelhoFalso> {
  const inter = await criarIntermediario(raiz);
  const chaves = await par(P256);
  const ponto = new Uint8Array((await crypto.subtle.exportKey("raw", chaves.publicKey)) as ArrayBuffer);
  const idBytes = await sha256(ponto);
  const keyId = paraBase64(idBytes);

  const aparelho: AparelhoFalso = {
    keyId,
    chaves,
    contador: 0,
    async atestado(instalacao, opcoes = {}) {
      const aaguid = utf8(opcoes.aaguid ?? "appattest\0\0\0\0\0\0\0");
      const authData = juntar(
        await sha256(utf8(opcoes.appId ?? APP_ID)),
        new Uint8Array([0x40]),
        new Uint8Array([0, 0, 0, 0]),
        aaguid,
        new Uint8Array([0, idBytes.length]),
        idBytes,
      );
      const clientDataHash = await sha256(dadosDoAtestado(instalacao));
      let nonce = await sha256(juntar(authData, clientDataHash));
      if (opcoes.trocarNonce) nonce = await sha256(utf8("outro"));
      const extensaoNonce = new x509.Extension("1.2.840.113635.100.8.2", false, der(0x30, der(0xa1, der(0x04, nonce))));
      const folha = await x509.X509CertificateGenerator.create({
        subject: "CN=Chave do app",
        issuer: inter.certificado.subject,
        publicKey: chaves.publicKey,
        signingKey: inter.chaves.privateKey,
        signingAlgorithm: SHA384,
        notBefore: umDiaAtras(),
        notAfter: daquiUmAno(),
        extensions: [extensaoNonce],
      });
      return escreverCbor({
        fmt: "apple-appattest",
        attStmt: {
          x5c: [new Uint8Array(folha.rawData), new Uint8Array(inter.certificado.rawData)],
          receipt: utf8("recibo"),
        },
        authData,
      });
    },
    async assercao(instalacao, caminho, corpo, opcoes = {}) {
      const contador = opcoes.contador ?? ++aparelho.contador;
      const authData = juntar(
        await sha256(utf8(opcoes.appId ?? APP_ID)),
        new Uint8Array([0x40]),
        new Uint8Array([(contador >>> 24) & 255, (contador >> 16) & 255, (contador >> 8) & 255, contador & 255]),
      );
      const nonce = await sha256(juntar(authData, await sha256(dadosDaAssercao(instalacao, caminho, utf8(corpo)))));
      const bruta = new Uint8Array(await crypto.subtle.sign(SHA256, chaves.privateKey, nonce));
      return escreverCbor({ signature: brutaParaDer(bruta), authenticatorData: authData });
    },
  };
  return aparelho;
}

export function cabecalhoAtestado(keyId: string, assercao: Uint8Array, atestado?: Uint8Array): string {
  return ["v1", keyId, b64url(assercao), ...(atestado ? [b64url(atestado)] : [])].join(".");
}

// ----------------------------------------------------------------- StoreKit

export const BUNDLE_ID = "br.com.lumea";

export interface LojaFalsa {
  /** Transação assinada (JWS) com os campos dados por cima de uma assinatura ativa. */
  transacao(campos?: Record<string, unknown>): Promise<string>;
}

export async function criarLoja(raiz: RaizFalsa, opcoes: { semMarcaApple?: boolean } = {}): Promise<LojaFalsa> {
  const marca = (oid: string) => (opcoes.semMarcaApple ? [] : [new x509.Extension(oid, false, new Uint8Array([5, 0]))]);
  const inter = await criarIntermediario(raiz, marca("1.2.840.113635.100.6.2.1"));
  const chaves = await par(P256);
  const folha = await x509.X509CertificateGenerator.create({
    subject: "CN=Assinatura da loja",
    issuer: inter.certificado.subject,
    publicKey: chaves.publicKey,
    signingKey: inter.chaves.privateKey,
    signingAlgorithm: SHA384,
    notBefore: umDiaAtras(),
    notAfter: daquiUmAno(),
    extensions: marca("1.2.840.113635.100.6.11.1"),
  });
  const x5c = [folha, inter.certificado, raiz.certificado].map((c) => paraBase64(new Uint8Array(c.rawData)));

  return {
    async transacao(campos = {}) {
      const payload = {
        bundleId: BUNDLE_ID,
        productId: "lumea.anual",
        type: "Auto-Renewable Subscription",
        environment: "Sandbox",
        purchaseDate: Date.now() - 86_400_000,
        expiresDate: Date.now() + 6 * 86_400_000,
        ...campos,
      };
      const h = b64url(utf8(JSON.stringify({ alg: "ES256", x5c })));
      const p = b64url(utf8(JSON.stringify(payload)));
      const assinatura = new Uint8Array(await crypto.subtle.sign(SHA256, chaves.privateKey, utf8(`${h}.${p}`)));
      return `${h}.${p}.${b64url(assinatura)}`;
    },
  };
}
