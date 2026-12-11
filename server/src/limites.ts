/**
 * Estado de cada instalação: os limites do contrato e a chave do App Attest.
 *
 * Onde conta: um Durable Object por instalação (`Instalacao`, com SQLite, que o
 * plano grátis da Cloudflare cobre). Por que não KV: o KV demora a espalhar as
 * gravações (dois pedidos juntos leriam o mesmo número) e o plano grátis só
 * permite 1.000 gravações por dia. O Durable Object atende um pedido de cada vez
 * por instalação, então a conta é exata.
 *
 * O estado guarda só números, a data do dia e a chave pública do App Attest.
 * Nenhum texto da pessoa (decisão 29).
 */
import type { Ferramenta } from "./contrato";

export interface Armazenamento {
  get<T>(chave: string): Promise<T | undefined>;
  put<T>(chave: string, valor: T): Promise<void>;
}

export interface ChaveAtestado {
  keyId: string;
  /** Chave pública (SPKI, base64). */
  chavePublica: string;
  contador: number;
}

export interface PedidoReserva {
  ferramenta: Ferramenta;
  /** A pessoa mandou uma assinatura válida. */
  pago: boolean;
  /** Dia em UTC, AAAA-MM-DD. */
  dia: string;
  agoraMs: number;
  limiteDia: number;
  limiteMuralGratis: number;
}

export type ResultadoReserva = "ok" | "limite-dia" | "precisa-assinatura";

export interface PedidoCancelamento {
  ferramenta: Ferramenta;
  pago: boolean;
  dia: string;
}

/** Teto do servidor inteiro, todas as pessoas juntas (LIMITE_GLOBAL_DIA). */
export interface ContadorGlobal {
  /** Conta 1 chamada; `false` se o teto do dia já foi atingido (e aí não conta). */
  reservar(p: { dia: string; limite: number }): Promise<boolean>;
}

export interface ConfirmacaoChave {
  keyId: string;
  chavePublica: string;
  contador: number;
  /** Chave recém-atestada: substitui a anterior. */
  nova: boolean;
}

/** O que o servidor pede ao estado de uma instalação. */
export interface Armazem {
  reservar(p: PedidoReserva): Promise<ResultadoReserva>;
  concluir(p: { ferramenta: Ferramenta; pago: boolean; sucesso: boolean }): Promise<void>;
  /** Desfaz uma reserva que não chegou à IA (ex.: o teto global barrou). */
  cancelar(p: PedidoCancelamento): Promise<void>;
  lerChave(): Promise<ChaveAtestado | null>;
  confirmarChave(c: ConfirmacaoChave): Promise<boolean>;
}

/** Reserva de mural grátis em andamento vence sozinha se o servidor cair no meio. */
const RESERVA_VENCE_MS = 60_000;

interface Uso {
  dia: string;
  chamadas: number;
}

/** As regras em si, sobre um armazenamento qualquer (Durable Object ou memória). */
export class RegrasDaInstalacao implements Armazem {
  /** Uma operação de cada vez, mesmo que o armazenamento seja assíncrono. */
  private fila: Promise<unknown> = Promise.resolve();

  constructor(private armazenamento: Armazenamento) {}

  private emFila<T>(operacao: () => Promise<T>): Promise<T> {
    const resultado = this.fila.then(operacao, operacao);
    this.fila = resultado.catch(() => undefined);
    return resultado;
  }

  reservar(p: PedidoReserva): Promise<ResultadoReserva> {
    return this.emFila(() => this.reservarAgora(p));
  }

  private async reservarAgora(p: PedidoReserva): Promise<ResultadoReserva> {
    const a = this.armazenamento;
    if (p.ferramenta === "mural" && !p.pago) {
      const usados = (await a.get<number>("muraisGratis")) ?? 0;
      const reservaDesde = (await a.get<number>("muralGratisReservadoEm")) ?? 0;
      const reservaViva = reservaDesde > 0 && p.agoraMs - reservaDesde < RESERVA_VENCE_MS;
      if (usados + (reservaViva ? 1 : 0) >= p.limiteMuralGratis) return "precisa-assinatura";
    }

    const uso = (await a.get<Uso>("uso")) ?? { dia: p.dia, chamadas: 0 };
    const hoje: Uso = uso.dia === p.dia ? uso : { dia: p.dia, chamadas: 0 };
    if (hoje.chamadas >= p.limiteDia) return "limite-dia";

    await a.put<Uso>("uso", { dia: p.dia, chamadas: hoje.chamadas + 1 });
    if (p.ferramenta === "mural" && !p.pago) await a.put("muralGratisReservadoEm", p.agoraMs);
    return "ok";
  }

  /** O mural grátis só conta quando dá certo: se a IA falhar, a pessoa tenta de novo. */
  concluir(p: { ferramenta: Ferramenta; pago: boolean; sucesso: boolean }): Promise<void> {
    return this.emFila(() => this.concluirAgora(p));
  }

  cancelar(p: PedidoCancelamento): Promise<void> {
    return this.emFila(async () => {
      const a = this.armazenamento;
      const uso = await a.get<Uso>("uso");
      if (uso && uso.dia === p.dia && uso.chamadas > 0) await a.put<Uso>("uso", { dia: p.dia, chamadas: uso.chamadas - 1 });
      if (p.ferramenta === "mural" && !p.pago) await a.put("muralGratisReservadoEm", 0);
    });
  }

  private async concluirAgora(p: { ferramenta: Ferramenta; pago: boolean; sucesso: boolean }): Promise<void> {
    if (p.ferramenta !== "mural" || p.pago) return;
    const a = this.armazenamento;
    await a.put("muralGratisReservadoEm", 0);
    if (p.sucesso) await a.put("muraisGratis", ((await a.get<number>("muraisGratis")) ?? 0) + 1);
  }

  async lerChave(): Promise<ChaveAtestado | null> {
    return (await this.armazenamento.get<ChaveAtestado>("chave")) ?? null;
  }

  /** Grava a chave nova ou avança o contador; recusa contador repetido (reenvio). */
  confirmarChave(c: ConfirmacaoChave): Promise<boolean> {
    return this.emFila(() => this.confirmarChaveAgora(c));
  }

  private async confirmarChaveAgora(c: ConfirmacaoChave): Promise<boolean> {
    if (!c.nova) {
      const atual = await this.lerChave();
      if (!atual || atual.keyId !== c.keyId || c.contador <= atual.contador) return false;
    }
    await this.armazenamento.put<ChaveAtestado>("chave", {
      keyId: c.keyId,
      chavePublica: c.chavePublica,
      contador: c.contador,
    });
    return true;
  }
}

/** O teto global, sobre um armazenamento qualquer: guarda só o dia e o número. */
export class RegrasGlobais implements ContadorGlobal {
  private fila: Promise<unknown> = Promise.resolve();

  constructor(private armazenamento: Armazenamento) {}

  reservar(p: { dia: string; limite: number }): Promise<boolean> {
    const operacao = async () => {
      const uso = (await this.armazenamento.get<Uso>("usoGlobal")) ?? { dia: p.dia, chamadas: 0 };
      const hoje = uso.dia === p.dia ? uso.chamadas : 0;
      if (hoje >= p.limite) return false;
      await this.armazenamento.put<Uso>("usoGlobal", { dia: p.dia, chamadas: hoje + 1 });
      return true;
    };
    const resultado = this.fila.then(operacao, operacao);
    this.fila = resultado.catch(() => undefined);
    return resultado;
  }
}

/** Nome do Durable Object único do teto global (os das instalações são UUIDs). */
export const NOME_DO_GLOBAL = "teto-global";

/** Armazenamento em memória, para os testes. */
export class MemoriaArmazenamento implements Armazenamento {
  dados = new Map<string, unknown>();
  async get<T>(chave: string) {
    return this.dados.get(chave) as T | undefined;
  }
  async put<T>(chave: string, valor: T) {
    this.dados.set(chave, structuredClone(valor));
  }
}

// ------------------------------------------------------- Durable Object

type Operacao =
  | { op: "reservar"; p: PedidoReserva }
  | { op: "concluir"; p: { ferramenta: Ferramenta; pago: boolean; sucesso: boolean } }
  | { op: "cancelar"; p: PedidoCancelamento }
  | { op: "reservarGlobal"; p: { dia: string; limite: number } }
  | { op: "lerChave" }
  | { op: "confirmarChave"; c: ConfirmacaoChave };

/**
 * Durable Object: um por instalação (nome = UUID da instalação), mais um único
 * para o teto global (nome = NOME_DO_GLOBAL).
 * Cada pedido roda inteiro antes do próximo, então reservar é atômico.
 */
export class Instalacao {
  private regras: RegrasDaInstalacao;
  private global: RegrasGlobais;

  constructor(estado: { storage: Armazenamento }, _env?: unknown) {
    this.regras = new RegrasDaInstalacao(estado.storage);
    this.global = new RegrasGlobais(estado.storage);
  }

  async fetch(pedido: Request): Promise<Response> {
    const o = (await pedido.json()) as Operacao;
    let resultado: unknown;
    switch (o.op) {
      case "reservar":
        resultado = await this.regras.reservar(o.p);
        break;
      case "concluir":
        resultado = await this.regras.concluir(o.p);
        break;
      case "cancelar":
        resultado = await this.regras.cancelar(o.p);
        break;
      case "reservarGlobal":
        resultado = await this.global.reservar(o.p);
        break;
      case "lerChave":
        resultado = await this.regras.lerChave();
        break;
      case "confirmarChave":
        resultado = await this.regras.confirmarChave(o.c);
        break;
      default:
        return new Response("operação desconhecida", { status: 400 });
    }
    return Response.json({ resultado: resultado ?? null });
  }
}

type Stub = { fetch(url: string, init: RequestInit): Promise<Response> };

async function chamarDurable<T>(stub: Stub, o: Operacao): Promise<T> {
  const r = await stub.fetch("https://instalacao/op", { method: "POST", body: JSON.stringify(o) });
  if (!r.ok) throw new Error(`Durable Object respondeu ${r.status}`);
  return ((await r.json()) as { resultado: T }).resultado;
}

/** O lado do Worker: fala com o Durable Object do teto global. */
export class ContadorGlobalDurable implements ContadorGlobal {
  constructor(private stub: Stub) {}
  reservar(p: { dia: string; limite: number }) {
    return chamarDurable<boolean>(this.stub, { op: "reservarGlobal", p });
  }
}

/** O lado do Worker: fala com o Durable Object da instalação. */
export class ArmazemDurable implements Armazem {
  constructor(private stub: Stub) {}

  private chamar<T>(o: Operacao): Promise<T> {
    return chamarDurable<T>(this.stub, o);
  }
  reservar(p: PedidoReserva) {
    return this.chamar<ResultadoReserva>({ op: "reservar", p });
  }
  concluir(p: { ferramenta: Ferramenta; pago: boolean; sucesso: boolean }) {
    return this.chamar<void>({ op: "concluir", p });
  }
  cancelar(p: PedidoCancelamento) {
    return this.chamar<void>({ op: "cancelar", p });
  }
  lerChave() {
    return this.chamar<ChaveAtestado | null>({ op: "lerChave" });
  }
  confirmarChave(c: ConfirmacaoChave) {
    return this.chamar<boolean>({ op: "confirmarChave", c });
  }
}
