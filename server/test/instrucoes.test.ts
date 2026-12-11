import { readFileSync, readdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";
import { AREAS, SUBTEMAS, SUBTEMAS_POR_AREA } from "../src/contrato";
import { falaDeFe } from "../src/fe";
import { instrucoes } from "../src/prompts";

const caminho = (relativo: string) => fileURLToPath(new URL(relativo, import.meta.url).href);

describe("instruções da IA (prompts/*.md)", () => {
  it("os três arquivos existem e estão marcados PROVISÓRIO", () => {
    for (const f of ["plano.md", "mural.md", "revisao.md"]) {
      expect(readFileSync(caminho(`../prompts/${f}`), "utf8")).toContain("PROVISÓRIO");
    }
  });

  it("comentários do arquivo não vão para a IA", () => {
    for (const f of ["plano", "mural", "revisao"] as const) {
      expect(instrucoes(f)).not.toContain("<!--");
      expect(instrucoes(f)).not.toContain("PROVISÓRIO");
    }
  });

  it.each(["plano", "mural", "revisao"] as const)("%s traz as regras que valem para todas as respostas", (f) => {
    const t = instrucoes(f);
    expect(t).toContain("neutra e espiritualista");
    expect(t).toContain("sem citar Deus");
    expect(t).toMatch(/dieta extrema/);
    expect(t).toMatch(/promessa de dinheiro|promessa de ganho/);
    expect(t).toMatch(/conselho médico, jurídico ou de investimento/);
    expect(t).toContain("`recusa`");
    expect(t).toContain('"pt-BR" é português do Brasil');
    expect(t).toContain('"en" é inglês americano');
  });

  it("plano e mural pedem afirmações na 1ª pessoa e no presente", () => {
    expect(instrucoes("plano")).toContain("1ª pessoa e no presente");
    expect(instrucoes("mural")).toContain("1ª pessoa e no presente");
  });

  it("o mural traz a lista completa de subtemas do contrato e a regra de fé", () => {
    const t = instrucoes("mural");
    expect(t).not.toContain("{{SUBTEMAS}}");
    for (const id of SUBTEMAS) expect(t).toContain(id);
    expect(t).toContain("`spirituality.faith` só pode sair se o texto de alguma meta falar de fé");
  });

  it("a lista de subtemas tem as 10 áreas e 41 subtemas do contrato", () => {
    expect(AREAS).toHaveLength(10);
    expect(SUBTEMAS).toHaveLength(41);
    expect(Object.keys(SUBTEMAS_POR_AREA.spirituality)).toContain("faith");
  });

  it("o contrato e o código têm a mesma lista de subtemas", () => {
    const contrato = readFileSync(caminho("../../docs/IA_CONTRATO.md"), "utf8");
    for (const area of AREAS) {
      const linha = contrato.split("\n").find((l) => l.startsWith(`| \`${area}\``));
      expect(linha, area).toBeDefined();
      const ids = [...linha!.matchAll(/`([a-z_]+)`/g)].map((m) => m[1]).slice(1);
      expect(ids, area).toEqual(Object.keys(SUBTEMAS_POR_AREA[area]));
    }
  });

  it("nenhum arquivo do servidor guarda chave da IA", () => {
    const pastas = ["../src", "../prompts", "."];
    for (const p of pastas) {
      const dir = caminho(`${p}/`);
      for (const f of readdirSync(dir)) {
        if (!/\.(ts|md|toml|json)$/.test(f)) continue;
        expect(readFileSync(`${dir}/${f}`, "utf8"), f).not.toMatch(/sk-ant-[a-z0-9]/i);
      }
    }
    expect(readFileSync(caminho("../wrangler.toml"), "utf8")).not.toMatch(/sk-ant-|ANTHROPIC_API_KEY\s*=/);
  });
});

describe("quem fala de fé", () => {
  it.each([
    "Ir à missa todo domingo",
    "Fortalecer minha fé",
    "Rezar o terço com minha mãe",
    "Voltar para a igreja",
    "Ler a Bíblia todo dia",
    "Pray every morning",
    "Grow closer to God",
    "Join a church choir",
  ])("%s → fala de fé", (t) => expect(falaDeFe(t)).toBe(true));

  it.each([
    "Meditar 10 minutos por dia",
    "Ser mais grata",
    "Praticar yoga",
    "Viver com mais leveza e espiritualidade",
    "Café da manhã saudável",
    "Ganhar massa muscular",
    "Build muscle mass",
    "Feel more grounded",
    "Fechar a festa de fim de ano",
  ])("%s → não fala de fé", (t) => expect(falaDeFe(t)).toBe(false));
});
