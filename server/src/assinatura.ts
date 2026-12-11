/**
 * Assinatura: confere a transação assinada do StoreKit 2 (JWS) que o app manda em
 * `X-Lumea-Assinatura` (o `jwsRepresentation` da transação atual da assinatura).
 *
 * Confere, nesta ordem:
 * 1. o cabeçalho do JWS (ES256 e a cadeia x5c);
 * 2. a cadeia até a raiz "Apple Root CA - G3" configurada, com as marcas da Apple
 *    nos certificados da folha e do intermediário;
 * 3. a assinatura do JWS com a chave da folha;
 * 4. o conteúdo: app certo, assinatura que renova sozinha, não reembolsada e
 *    ainda dentro do prazo (`expiresDate`). Período de teste grátis também tem
 *    `expiresDate`, então conta como pago, como pede o pedido.
 */
import "reflect-metadata";
import { X509Certificate } from "@peculiar/x509";
import { deBase64, utf8 } from "./bytes";
import { conferirCadeia, ErroAtestado } from "./atestado";

export interface ConfigAssinatura {
  /** Raiz "Apple Root CA - G3", em DER. */
  raizes: Uint8Array[];
  bundleId: string;
  /** Ambientes aceitos: "Production" e, para o TestFlight e a revisão da Apple, "Sandbox". */
  ambientes: string[];
  /** Produtos de assinatura aceitos. Lista vazia aceita qualquer um do app. */
  produtos: string[];
}

const OID_FOLHA = "1.2.840.113635.100.6.11.1";
const OID_INTERMEDIARIO = "1.2.840.113635.100.6.2.1";

interface Transacao {
  bundleId?: string;
  productId?: string;
  type?: string;
  expiresDate?: number;
  revocationDate?: number;
  environment?: string;
}

/** `true` só se a assinatura for válida e estiver ativa agora. Nunca lança erro. */
export async function assinaturaAtiva(jws: string | null, cfg: ConfigAssinatura, agora: Date): Promise<boolean> {
  if (!jws) return false;
  try {
    const transacao = await verificarJws(jws.trim(), cfg, agora);
    if (transacao.bundleId !== cfg.bundleId) return false;
    if (transacao.type !== "Auto-Renewable Subscription") return false;
    if (cfg.produtos.length > 0 && !cfg.produtos.includes(transacao.productId ?? "")) return false;
    if (!cfg.ambientes.includes(transacao.environment ?? "")) return false;
    if (transacao.revocationDate) return false;
    if (typeof transacao.expiresDate !== "number" || transacao.expiresDate <= agora.getTime()) return false;
    return true;
  } catch {
    return false;
  }
}

async function verificarJws(jws: string, cfg: ConfigAssinatura, agora: Date): Promise<Transacao> {
  const partes = jws.split(".");
  if (partes.length !== 3) throw new ErroAtestado("JWS mal formado");
  const cabecalho = JSON.parse(new TextDecoder().decode(deBase64(partes[0]))) as { alg?: string; x5c?: string[] };
  if (cabecalho.alg !== "ES256" || !Array.isArray(cabecalho.x5c) || cabecalho.x5c.length < 2) {
    throw new ErroAtestado("cabeçalho do JWS");
  }
  const folha = new X509Certificate(deBase64(cabecalho.x5c[0]));
  const intermediario = new X509Certificate(deBase64(cabecalho.x5c[1]));
  if (!folha.getExtension(OID_FOLHA) || !intermediario.getExtension(OID_INTERMEDIARIO)) {
    throw new ErroAtestado("certificados sem a marca da Apple");
  }
  await conferirCadeia(folha, intermediario, cfg.raizes, agora);

  const chave = await crypto.subtle.importKey(
    "spki",
    new Uint8Array(folha.publicKey.rawData),
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["verify"],
  );
  const ok = await crypto.subtle.verify(
    { name: "ECDSA", hash: "SHA-256" },
    chave,
    deBase64(partes[2]),
    utf8(`${partes[0]}.${partes[1]}`),
  );
  if (!ok) throw new ErroAtestado("assinatura do JWS");
  return JSON.parse(new TextDecoder().decode(deBase64(partes[1]))) as Transacao;
}
