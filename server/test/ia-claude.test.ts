/**
 * A IA de verdade (IAClaude) com a rede trocada por um fetch falso: confere o
 * pedido que sairia para a Anthropic e como cada resposta é lida. Não gasta nada.
 */
import Anthropic from "@anthropic-ai/sdk";
import { describe, expect, it, vi } from "vitest";
import { SaidaPlano } from "../src/contrato";
import { IAClaude } from "../src/ia";
import { RESPOSTA_PLANO } from "./ajuda";

function mensagem(campos: { stop_reason: string; texto: string }) {
  return {
    id: "msg_falsa",
    type: "message",
    role: "assistant",
    model: "claude-opus-5-5",
    content: [{ type: "text", text: campos.texto }],
    stop_reason: campos.stop_reason,
    stop_sequence: null,
    usage: { input_tokens: 1800, output_tokens: 700, cache_read_input_tokens: 1200, cache_creation_input_tokens: 0 },
  };
}

function iaCom(resposta: { status?: number; corpo: unknown }) {
  const chamadas: { url: string; corpo: Record<string, unknown>; cabecalhos: Headers }[] = [];
  const fetchFalso = vi.fn(async (url: string | URL | Request, init?: RequestInit) => {
    chamadas.push({ url: String(url), corpo: JSON.parse(String(init?.body)), cabecalhos: new Headers(init?.headers) });
    return new Response(JSON.stringify(resposta.corpo), {
      status: resposta.status ?? 200,
      headers: { "content-type": "application/json" },
    });
  });
  const ia = new IAClaude({ apiKey: "chave-de-teste", modelo: "claude-opus-5-5", esforco: "medium" });
  // Troca só a rede do cliente do SDK.
  (ia as unknown as { cliente: Anthropic }).cliente = new Anthropic({
    apiKey: "chave-de-teste",
    maxRetries: 0,
    fetch: fetchFalso as unknown as typeof fetch,
  });
  return { ia, chamadas };
}

const PEDIDO = { ferramenta: "plano" as const, sistema: "instruções", usuario: '{"sonho":"x"}', esquema: SaidaPlano, prazoMs: 20_000 };

describe("IAClaude: o pedido que sai para a Anthropic", () => {
  it("usa o modelo e o esforço da configuração, JSON estruturado, cache nas instruções e modelo reserva", async () => {
    const { ia, chamadas } = iaCom({ corpo: mensagem({ stop_reason: "end_turn", texto: JSON.stringify({ recusa: null, resposta: RESPOSTA_PLANO }) }) });
    await ia.gerar(PEDIDO);
    expect(chamadas).toHaveLength(1);
    const { url, corpo, cabecalhos } = chamadas[0];
    expect(url).toContain("/v1/messages");
    expect(corpo.model).toBe("claude-opus-5-5");
    expect(corpo.max_tokens).toBe(16000);
    expect(corpo.fallbacks).toBe("default");
    expect(cabecalhos.get("anthropic-beta")).toContain("server-side-fallback-2026-07-01");
    expect(corpo.system).toEqual([{ type: "text", text: "instruções", cache_control: { type: "ephemeral" } }]);
    expect(corpo.messages).toEqual([{ role: "user", content: '{"sonho":"x"}' }]);
    const saida = corpo.output_config as { effort: string; format: { type: string; schema: { required: string[] } } };
    expect(saida.effort).toBe("medium");
    expect(saida.format.type).toBe("json_schema");
    expect(saida.format.schema.required).toEqual(["recusa", "resposta"]);
    expect(corpo).not.toHaveProperty("thinking");
    expect(corpo).not.toHaveProperty("temperature");
  });
});

describe("IAClaude: como lê a resposta", () => {
  it("end_turn com JSON → ok, com os tokens", async () => {
    const dados = { recusa: null, resposta: RESPOSTA_PLANO };
    const { ia } = iaCom({ corpo: mensagem({ stop_reason: "end_turn", texto: JSON.stringify(dados) }) });
    const r = await ia.gerar(PEDIDO);
    expect(r).toEqual({
      tipo: "ok",
      dados,
      modelo: "claude-opus-5-5",
      tokens: { entrada: 1800, saida: 700, cacheLeitura: 1200, cacheEscrita: 0 },
    });
  });

  it("texto que não é JSON → fora do formato", async () => {
    const { ia } = iaCom({ corpo: mensagem({ stop_reason: "end_turn", texto: '{"recusa": nu' }) });
    expect((await ia.gerar(PEDIDO)).tipo).toBe("fora-do-formato");
  });

  it("cortada no limite de tokens → fora do formato", async () => {
    const { ia } = iaCom({ corpo: mensagem({ stop_reason: "max_tokens", texto: '{"recusa": null, "resposta": {' }) });
    expect((await ia.gerar(PEDIDO)).tipo).toBe("fora-do-formato");
  });

  it("recusa dos filtros de segurança → recusa-seguranca", async () => {
    const { ia } = iaCom({ corpo: mensagem({ stop_reason: "refusal", texto: "" }) });
    expect((await ia.gerar(PEDIDO)).tipo).toBe("recusa-seguranca");
  });

  it("erro da API (conta, chave, fora do ar) sobe como erro → o servidor devolve 503", async () => {
    const { ia } = iaCom({ status: 401, corpo: { type: "error", error: { type: "authentication_error", message: "chave inválida" } } });
    await expect(ia.gerar(PEDIDO)).rejects.toBeInstanceOf(Anthropic.AuthenticationError);
  });
});
