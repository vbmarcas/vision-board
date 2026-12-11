/** Monta as instruções da IA a partir de prompts/*.md. */
import plano from "../prompts/plano.md";
import mural from "../prompts/mural.md";
import revisao from "../prompts/revisao.md";
import { listaDeSubtemas, type Ferramenta } from "./contrato";

function limpar(texto: string): string {
  return texto.replace(/<!--[\s\S]*?-->/g, "").trim();
}

const INSTRUCOES: Record<Ferramenta, string> = {
  plano: limpar(plano),
  mural: limpar(mural).replace("{{SUBTEMAS}}", listaDeSubtemas()),
  revisao: limpar(revisao),
};

/** Texto fixo por ferramenta: igual em toda chamada, para o cache do provedor funcionar. */
export function instrucoes(ferramenta: Ferramenta): string {
  return INSTRUCOES[ferramenta];
}

/** O pedido da pessoa, com a data de hoje, como a mensagem para a IA. */
export function mensagemDoPedido(pedido: object, hoje: string): string {
  return JSON.stringify({ ...pedido, hoje }, null, 2);
}
