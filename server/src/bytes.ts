/** Utilidades pequenas de bytes: base64, CBOR (só leitura) e DER. */

export function deBase64(texto: string): Uint8Array {
  const normal = texto.replace(/-/g, "+").replace(/_/g, "/");
  const comPreenchimento = normal + "===".slice((normal.length + 3) % 4);
  const bin = atob(comPreenchimento);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return bytes;
}

export function paraBase64(bytes: Uint8Array): string {
  let bin = "";
  for (const b of bytes) bin += String.fromCharCode(b);
  return btoa(bin);
}

export function iguais(a: Uint8Array, b: Uint8Array): boolean {
  if (a.length !== b.length) return false;
  let dif = 0;
  for (let i = 0; i < a.length; i++) dif |= a[i] ^ b[i];
  return dif === 0;
}

export function juntar(...partes: Uint8Array[]): Uint8Array {
  const total = new Uint8Array(partes.reduce((n, p) => n + p.length, 0));
  let i = 0;
  for (const p of partes) {
    total.set(p, i);
    i += p.length;
  }
  return total;
}

export async function sha256(dados: Uint8Array): Promise<Uint8Array> {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", dados));
}

export const utf8 = (t: string) => new TextEncoder().encode(t);

// ------------------------------------------------------------------ CBOR

export type ValorCbor = number | string | Uint8Array | boolean | null | ValorCbor[] | Map<ValorCbor, ValorCbor>;

/** Leitor de CBOR que cobre o que a Apple manda no App Attest. */
export function lerCbor(bytes: Uint8Array): ValorCbor {
  let i = 0;
  const precisa = (n: number) => {
    if (i + n > bytes.length) throw new Error("CBOR cortado");
  };
  const tamanho = (info: number): number => {
    if (info < 24) return info;
    const n = info === 24 ? 1 : info === 25 ? 2 : info === 26 ? 4 : info === 27 ? 8 : -1;
    if (n < 0) throw new Error("CBOR: tamanho indefinido não suportado");
    precisa(n);
    let v = 0;
    for (let k = 0; k < n; k++) v = v * 256 + bytes[i++];
    return v;
  };
  const item = (profundidade: number): ValorCbor => {
    if (profundidade > 16) throw new Error("CBOR fundo demais");
    precisa(1);
    const inicial = bytes[i++];
    const tipo = inicial >> 5;
    const info = inicial & 31;
    switch (tipo) {
      case 0:
        return tamanho(info);
      case 1:
        return -1 - tamanho(info);
      case 2: {
        const n = tamanho(info);
        precisa(n);
        const v = bytes.slice(i, i + n);
        i += n;
        return v;
      }
      case 3: {
        const n = tamanho(info);
        precisa(n);
        const v = new TextDecoder().decode(bytes.slice(i, i + n));
        i += n;
        return v;
      }
      case 4: {
        const n = tamanho(info);
        const v: ValorCbor[] = [];
        for (let k = 0; k < n; k++) v.push(item(profundidade + 1));
        return v;
      }
      case 5: {
        const n = tamanho(info);
        const v = new Map<ValorCbor, ValorCbor>();
        for (let k = 0; k < n; k++) v.set(item(profundidade + 1), item(profundidade + 1));
        return v;
      }
      case 7:
        if (info === 20) return false;
        if (info === 21) return true;
        if (info === 22) return null;
        throw new Error("CBOR: valor simples não suportado");
      default:
        throw new Error("CBOR: tipo não suportado");
    }
  };
  const v = item(0);
  if (i !== bytes.length) throw new Error("CBOR com sobra");
  return v;
}

// ------------------------------------------------------------------- DER

export interface Tlv {
  tag: number;
  conteudo: Uint8Array;
  fim: number;
}

/** Lê um TLV de DER a partir de `inicio`. */
export function lerTlv(bytes: Uint8Array, inicio = 0): Tlv {
  let i = inicio;
  if (i + 2 > bytes.length) throw new Error("DER cortado");
  const tag = bytes[i++];
  let n = bytes[i++];
  if (n & 0x80) {
    const k = n & 0x7f;
    if (k < 1 || k > 3 || i + k > bytes.length) throw new Error("DER: tamanho inválido");
    n = 0;
    for (let j = 0; j < k; j++) n = n * 256 + bytes[i++];
  }
  if (i + n > bytes.length) throw new Error("DER cortado");
  return { tag, conteudo: bytes.slice(i, i + n), fim: i + n };
}

/** Assinatura ECDSA em DER (SEQUENCE { r, s }) para o formato r||s da WebCrypto. */
export function ecdsaDerParaBruta(der: Uint8Array, tamanhoParte = 32): Uint8Array {
  const seq = lerTlv(der);
  if (seq.tag !== 0x30 || seq.fim !== der.length) throw new Error("assinatura DER inválida");
  const r = lerTlv(seq.conteudo, 0);
  const s = lerTlv(seq.conteudo, r.fim);
  if (r.tag !== 0x02 || s.tag !== 0x02 || s.fim !== seq.conteudo.length) throw new Error("assinatura DER inválida");
  const ajustar = (x: Uint8Array) => {
    let v = x;
    while (v.length > tamanhoParte && v[0] === 0) v = v.slice(1);
    if (v.length > tamanhoParte) throw new Error("assinatura DER inválida");
    const saida = new Uint8Array(tamanhoParte);
    saida.set(v, tamanhoParte - v.length);
    return saida;
  };
  return juntar(ajustar(r.conteudo), ajustar(s.conteudo));
}

/**
 * Certificados em PEM (um ou vários) para DER. Aceita também o arquivo .cer da
 * Apple só convertido para base64, sem as linhas BEGIN/END.
 */
export function pemParaDer(pem: string): Uint8Array[] {
  const blocos = [...pem.matchAll(/-----BEGIN CERTIFICATE-----([\s\S]*?)-----END CERTIFICATE-----/g)];
  if (blocos.length > 0) return blocos.map((b) => deBase64(b[1].replace(/\s+/g, "")));
  const base64 = pem.replace(/\s+/g, "");
  return base64 ? [deBase64(base64)] : [];
}
