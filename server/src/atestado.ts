/**
 * App Attest da Apple: prova de que a chamada vem do app verdadeiro, num iPhone de verdade.
 *
 * Como funciona (documentação da Apple, "Validating apps that connect to your server"):
 * 1. Na primeira chamada, o app cria uma chave no Secure Enclave e manda o
 *    ATESTADO dela, assinado pela Apple. O servidor confere a cadeia até a raiz
 *    da Apple e guarda a chave pública da instalação.
 * 2. Em toda chamada, o app manda uma ASSERÇÃO: a assinatura do pedido com essa
 *    chave, com um contador que só sobe. O servidor confere a assinatura e o contador.
 *
 * Formato do cabeçalho `X-Lumea-Atestado` (PROPOSTA; o contrato ainda não define):
 *     v1.<keyId>.<asserção>            chamadas seguintes
 *     v1.<keyId>.<asserção>.<atestado> primeira chamada, ou quando a chave muda
 * Tudo em base64 (o comum ou o de URL). Os dados assinados são:
 *     atestado: SHA-256 de "lumea-atestado:<X-Lumea-Instalacao>"
 *     asserção: SHA-256 de "<X-Lumea-Instalacao>\n<caminho>\n" seguido do corpo, byte a byte
 */
import "reflect-metadata";
import { X509Certificate } from "@peculiar/x509";
import { deBase64, ecdsaDerParaBruta, iguais, juntar, lerCbor, lerTlv, paraBase64, sha256, utf8, type ValorCbor } from "./bytes";

export class ErroAtestado extends Error {}

export interface ConfigAtestado {
  /** Raiz "Apple App Attestation Root CA", em DER. */
  raizes: Uint8Array[];
  /** <TEAM ID>.<bundle id> do app. */
  appId: string;
  /** Aceita chaves do ambiente de desenvolvimento (Xcode). Em produção, só "appattest". */
  aceitarDesenvolvimento: boolean;
}

export interface CabecalhoAtestado {
  keyId: string;
  assercao: Uint8Array;
  atestado?: Uint8Array;
}

const OID_NONCE = "1.2.840.113635.100.8.2";
const AAGUID_PRODUCAO = utf8("appattest\0\0\0\0\0\0\0");
const AAGUID_DESENVOLVIMENTO = utf8("appattestdevelop");

export function lerCabecalhoAtestado(valor: string | null): CabecalhoAtestado | null {
  if (!valor) return null;
  const partes = valor.trim().split(".");
  if (partes[0] !== "v1" || partes.length < 3 || partes.length > 4) return null;
  try {
    return {
      keyId: partes[1],
      assercao: deBase64(partes[2]),
      atestado: partes[3] ? deBase64(partes[3]) : undefined,
    };
  } catch {
    return null;
  }
}

export const dadosDoAtestado = (instalacao: string) => utf8(`lumea-atestado:${instalacao}`);
export const dadosDaAssercao = (instalacao: string, caminho: string, corpo: Uint8Array) =>
  juntar(utf8(`${instalacao}\n${caminho}\n`), corpo);

function campo(mapa: ValorCbor, nome: string): ValorCbor | undefined {
  return mapa instanceof Map ? mapa.get(nome) : undefined;
}
function bytesDe(v: ValorCbor | undefined, oQue: string): Uint8Array {
  if (!(v instanceof Uint8Array)) throw new ErroAtestado(`${oQue} ausente`);
  return v;
}

interface DadosAutenticador {
  rpIdHash: Uint8Array;
  contador: number;
  aaguid?: Uint8Array;
  credentialId?: Uint8Array;
}

function lerDadosAutenticador(d: Uint8Array, comCredencial: boolean): DadosAutenticador {
  if (d.length < 37) throw new ErroAtestado("authData curto");
  const contador = ((d[33] << 24) >>> 0) + (d[34] << 16) + (d[35] << 8) + d[36];
  const resultado: DadosAutenticador = { rpIdHash: d.slice(0, 32), contador };
  if (comCredencial) {
    if (d.length < 55) throw new ErroAtestado("authData sem credencial");
    resultado.aaguid = d.slice(37, 53);
    const n = (d[53] << 8) + d[54];
    if (d.length < 55 + n) throw new ErroAtestado("authData cortado");
    resultado.credentialId = d.slice(55, 55 + n);
  }
  return resultado;
}

/** Lê o nonce que a Apple põe no certificado da chave: SEQUENCE { [1] { OCTET STRING } }. */
function nonceDoCertificado(cert: X509Certificate): Uint8Array {
  const ext = cert.getExtension(OID_NONCE);
  if (!ext) throw new ErroAtestado("certificado sem nonce");
  const seq = lerTlv(new Uint8Array(ext.value));
  if (seq.tag !== 0x30) throw new ErroAtestado("nonce mal formado");
  const etiqueta = lerTlv(seq.conteudo);
  if (etiqueta.tag !== 0xa1) throw new ErroAtestado("nonce mal formado");
  const octetos = lerTlv(etiqueta.conteudo);
  if (octetos.tag !== 0x04) throw new ErroAtestado("nonce mal formado");
  return octetos.conteudo;
}

/** Confere que `folha` sobe até uma das raízes pela cadeia `intermediarios`. */
export async function conferirCadeia(
  folha: X509Certificate,
  intermediario: X509Certificate,
  raizesDer: Uint8Array[],
  agora: Date,
): Promise<void> {
  if (raizesDer.length === 0) throw new ErroAtestado("raiz da Apple não configurada");
  let assinadoPelaRaiz = false;
  for (const der of raizesDer) {
    const raiz = new X509Certificate(der);
    if (await intermediario.verify({ publicKey: raiz, date: agora })) {
      assinadoPelaRaiz = true;
      break;
    }
  }
  if (!assinadoPelaRaiz) throw new ErroAtestado("cadeia não chega à raiz da Apple");
  if (!(await folha.verify({ publicKey: intermediario, date: agora }))) {
    throw new ErroAtestado("certificado da chave não confere");
  }
}

async function pontoDaChave(spki: Uint8Array): Promise<Uint8Array> {
  const chave = await crypto.subtle.importKey("spki", spki, { name: "ECDSA", namedCurve: "P-256" }, true, ["verify"]);
  return new Uint8Array((await crypto.subtle.exportKey("raw", chave)) as ArrayBuffer);
}

/**
 * Confere o atestado da primeira chamada. Devolve a chave pública (SPKI, base64)
 * para o servidor guardar.
 */
export async function verificarAtestado(
  atestado: Uint8Array,
  keyId: string,
  instalacao: string,
  cfg: ConfigAtestado,
  agora: Date,
): Promise<string> {
  let obj: ValorCbor;
  try {
    obj = lerCbor(atestado);
  } catch {
    throw new ErroAtestado("atestado ilegível");
  }
  if (campo(obj, "fmt") !== "apple-appattest") throw new ErroAtestado("formato do atestado");
  const stmt = campo(obj, "attStmt");
  const x5c = campo(stmt ?? null, "x5c");
  if (!Array.isArray(x5c) || x5c.length < 2) throw new ErroAtestado("atestado sem cadeia");
  const authData = bytesDe(campo(obj, "authData"), "authData");

  let folha: X509Certificate;
  let intermediario: X509Certificate;
  try {
    folha = new X509Certificate(bytesDe(x5c[0], "certificado"));
    intermediario = new X509Certificate(bytesDe(x5c[1], "certificado"));
  } catch (e) {
    if (e instanceof ErroAtestado) throw e;
    throw new ErroAtestado("certificado ilegível");
  }
  await conferirCadeia(folha, intermediario, cfg.raizes, agora);

  // O nonce do certificado é SHA-256(authData || SHA-256(dados do atestado)).
  const clientDataHash = await sha256(dadosDoAtestado(instalacao));
  const nonce = await sha256(juntar(authData, clientDataHash));
  if (!iguais(nonce, nonceDoCertificado(folha))) throw new ErroAtestado("nonce não confere");

  // O keyId é o SHA-256 da chave pública (ponto não comprimido).
  const spki = new Uint8Array(folha.publicKey.rawData);
  const idEsperado = deBase64(keyId);
  if (!iguais(await sha256(await pontoDaChave(spki)), idEsperado)) throw new ErroAtestado("keyId não confere");

  const dados = lerDadosAutenticador(authData, true);
  if (!iguais(dados.rpIdHash, await sha256(utf8(cfg.appId)))) throw new ErroAtestado("app errado");
  if (dados.contador !== 0) throw new ErroAtestado("contador do atestado");
  const producao = iguais(dados.aaguid!, AAGUID_PRODUCAO);
  const desenvolvimento = iguais(dados.aaguid!, AAGUID_DESENVOLVIMENTO);
  if (!producao && !(desenvolvimento && cfg.aceitarDesenvolvimento)) throw new ErroAtestado("ambiente do App Attest");
  if (!iguais(dados.credentialId!, idEsperado)) throw new ErroAtestado("credencial não confere");

  return paraBase64(spki);
}

/** Confere a asserção de uma chamada. Devolve o contador, que precisa ser maior que o guardado. */
export async function verificarAssercao(
  assercao: Uint8Array,
  chavePublica: string,
  dadosAssinados: Uint8Array,
  cfg: ConfigAtestado,
): Promise<number> {
  let obj: ValorCbor;
  try {
    obj = lerCbor(assercao);
  } catch {
    throw new ErroAtestado("asserção ilegível");
  }
  const assinatura = bytesDe(campo(obj, "signature"), "assinatura");
  const authData = bytesDe(campo(obj, "authenticatorData"), "authenticatorData");
  const dados = lerDadosAutenticador(authData, false);
  if (!iguais(dados.rpIdHash, await sha256(utf8(cfg.appId)))) throw new ErroAtestado("app errado");

  const nonce = await sha256(juntar(authData, await sha256(dadosAssinados)));
  let bruta: Uint8Array;
  try {
    bruta = ecdsaDerParaBruta(assinatura);
  } catch {
    throw new ErroAtestado("assinatura ilegível");
  }
  const chave = await crypto.subtle.importKey(
    "spki",
    deBase64(chavePublica),
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["verify"],
  );
  const ok = await crypto.subtle.verify({ name: "ECDSA", hash: "SHA-256" }, chave, bruta, nonce);
  if (!ok) throw new ErroAtestado("assinatura não confere");
  return dados.contador;
}
