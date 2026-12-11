import { defineConfig } from "vitest/config";
import { textoMarkdown } from "./vitest.markdown.ts";

// Só para `npm run teste-real`: chama a IA de verdade e gasta dinheiro.
export default defineConfig({
  plugins: [textoMarkdown()],
  test: {
    include: ["teste-real/**/*.test.ts"],
    environment: "node",
    testTimeout: 180_000,
    fileParallelism: false,
  },
});
