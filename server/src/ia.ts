/**
 * A IA vista pelo servidor. Há duas: a de verdade (Claude, pelo SDK oficial da
 * Anthropic) e a falsa, usada nos testes, que nunca gasta dinheiro.
 */
import Anthropic from "@anthropic-ai/sdk";
import { betaZodOutputFormat } from "@anthropic-ai/sdk/helpers/beta/zod";
import type * as z from "zod/v4";

export interface Tokens {
  entrada: number;
  saida: number;
  cacheLeitura: number;
  cacheEscrita: number;
}
export const SEM_TOKENS: Tokens = { entrada: 0, saida: 0, cacheLeitura: 0, cacheEscrita: 0 };

export interface PedidoIA {
  ferramenta: "plano" | "mural" | "revisao";
  /** Instruções fixas (prompts/*.md). */
  sistema: string;
  /** O pedido da pessoa, já validado, em texto. */
  usuario: string;
  /** Formato que a IA deve seguir. */
  esquema: z.ZodType;
  /** Tempo máximo desta tentativa. */
  prazoMs: number;
}

export type RespostaIA =
  /** A IA respondeu; `dados` ainda não foi validado pelo servidor. */
  | { tipo: "ok"; dados: unknown; tokens: Tokens; modelo: string }
  /** A resposta não é JSON ou foi cortada no meio. */
  | { tipo: "fora-do-formato"; tokens: Tokens; modelo: string }
  /** Os filtros de segurança do provedor recusaram o pedido. */
  | { tipo: "recusa-seguranca"; tokens: Tokens; modelo: string };

export interface IA {
  /** Lança erro só quando o provedor falha (rede, conta, tempo esgotado). */
  gerar(pedido: PedidoIA): Promise<RespostaIA>;
}

export type Esforco = "low" | "medium" | "high" | "xhigh" | "max";

export interface ConfigClaude {
  apiKey: string;
  modelo: string;
  esforco: Esforco;
}

/** IA de verdade: Claude pela Messages API, com saída em JSON estruturado. */
export class IAClaude implements IA {
  private cliente: Anthropic;

  constructor(private config: ConfigClaude) {
    // Sem novas tentativas automáticas do SDK: o servidor controla o tempo
    // (o app desiste em 30 s) e decide sozinho quando tentar de novo.
    this.cliente = new Anthropic({ apiKey: config.apiKey, maxRetries: 0 });
  }

  async gerar(pedido: PedidoIA): Promise<RespostaIA> {
    const resposta = await this.cliente.beta.messages.create(
      {
        model: this.config.modelo,
        max_tokens: 16000,
        // Se o modelo pedido recusar por política, o próprio provedor tenta de
        // novo num modelo reserva escolhido por ele, dentro da mesma chamada.
        betas: ["server-side-fallback-2026-07-01"],
        fallbacks: "default",
        system: [{ type: "text", text: pedido.sistema, cache_control: { type: "ephemeral" } }],
        output_config: {
          effort: this.config.esforco,
          format: betaZodOutputFormat(pedido.esquema),
        },
        messages: [{ role: "user", content: pedido.usuario }],
      },
      { timeout: pedido.prazoMs },
    );

    const u = resposta.usage;
    const tokens: Tokens = {
      entrada: u.input_tokens ?? 0,
      saida: u.output_tokens ?? 0,
      cacheLeitura: u.cache_read_input_tokens ?? 0,
      cacheEscrita: u.cache_creation_input_tokens ?? 0,
    };
    const modelo = resposta.model;

    if (resposta.stop_reason === "refusal") return { tipo: "recusa-seguranca", tokens, modelo };
    if (resposta.stop_reason !== "end_turn") return { tipo: "fora-do-formato", tokens, modelo };

    const texto = resposta.content
      .filter((b): b is Anthropic.Beta.BetaTextBlock => b.type === "text")
      .map((b) => b.text)
      .join("");
    try {
      return { tipo: "ok", dados: JSON.parse(texto), tokens, modelo };
    } catch (erro) {
      if (erro instanceof SyntaxError) return { tipo: "fora-do-formato", tokens, modelo };
      throw erro;
    }
  }
}

/**
 * IA falsa para os testes. Recebe uma função que decide a resposta de cada
 * pedido e guarda tudo o que recebeu, para os testes conferirem.
 */
export class IAFalsa implements IA {
  pedidos: PedidoIA[] = [];

  constructor(private responder: (pedido: PedidoIA, tentativa: number) => RespostaIA | Promise<RespostaIA>) {}

  async gerar(pedido: PedidoIA): Promise<RespostaIA> {
    this.pedidos.push(pedido);
    return this.responder(pedido, this.pedidos.length);
  }
}
