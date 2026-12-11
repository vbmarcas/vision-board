import type { Plugin } from "vite";

/**
 * As instruções da IA ficam em prompts/*.md. No Worker, o wrangler junta esses
 * arquivos como texto (regra "Text" no wrangler.toml). Nos testes, este plugin
 * faz o mesmo: `import texto from "../prompts/plano.md"` vira uma string.
 */
export function textoMarkdown(): Plugin {
  return {
    name: "lumea-markdown-como-texto",
    transform(codigo, id) {
      if (!id.endsWith(".md")) return null;
      return { code: `export default ${JSON.stringify(codigo)};`, map: null };
    },
  };
}
