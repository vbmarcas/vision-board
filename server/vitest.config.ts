import { defineConfig } from "vitest/config";
import { textoMarkdown } from "./vitest.markdown.ts";

export default defineConfig({
  plugins: [textoMarkdown()],
  test: {
    include: ["test/**/*.test.ts"],
    environment: "node",
  },
});
