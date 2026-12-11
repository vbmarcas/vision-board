/** Lê a configuração do Worker (wrangler.toml, segredos e .dev.vars). */
import type { ConfigAssinatura } from "./assinatura";
import type { ConfigAtestado } from "./atestado";
import { pemParaDer } from "./bytes";
import type { Esforco } from "./ia";
import { RAIZ_APP_ATTEST_PEM, RAIZ_G3_PEM } from "./raizes";

export interface Env {
  /** Segredo: `wrangler secret put ANTHROPIC_API_KEY`. Localmente, em .dev.vars. */
  ANTHROPIC_API_KEY?: string;
  MODELO?: string;
  ESFORCO?: string;
  EXIGIR_ATESTADO?: string;
  APPLE_APP_ID?: string;
  APPLE_BUNDLE_ID?: string;
  APP_ATTEST_ACEITAR_DESENVOLVIMENTO?: string;
  /** Opcional: troca a "Apple App Attestation Root CA" do código, sem deploy. */
  APPLE_RAIZ_APP_ATTEST?: string;
  /** Opcional: troca a "Apple Root CA - G3" do código, sem deploy. */
  APPLE_RAIZ_G3?: string;
  STOREKIT_AMBIENTES?: string;
  STOREKIT_PRODUTOS?: string;
  LIMITE_DIA?: string;
  LIMITE_MURAL_GRATIS?: string;
  LIMITE_GLOBAL_DIA?: string;
  TEMPO_TOTAL_MS?: string;
  INSTALACOES: DurableObjectNamespace;
}

export interface Config {
  modelo: string;
  esforco: Esforco;
  exigirAtestado: boolean;
  atestado: ConfigAtestado;
  assinatura: ConfigAssinatura;
  limiteDia: number;
  limiteMuralGratis: number;
  /** Chamadas por dia (UTC) no servidor inteiro, todas as pessoas juntas. */
  limiteGlobalDia: number;
  /** Tempo total do servidor por chamada, com a 2ª tentativa incluída. O app desiste em 30 s. */
  tempoTotalMs: number;
}

/** Modelo padrão: o recomendado pela skill `claude-api` em 11/12/2026. */
export const MODELO_PADRAO = "claude-opus-5-5";

const ESFORCOS: Esforco[] = ["low", "medium", "high", "xhigh", "max"];

const lista = (v?: string) =>
  (v ?? "")
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean);
/** O segredo, quando preenchido, tem prioridade sobre a raiz do código. */
const raiz = (segredo: string | undefined, doCodigo: string) =>
  pemParaDer(segredo && segredo.trim() ? segredo : doCodigo);

const numero = (v: string | undefined, padrao: number) => {
  const n = Number(v);
  return Number.isFinite(n) && n > 0 ? n : padrao;
};

export function lerConfig(env: Partial<Env>): Config {
  const esforco = (env.ESFORCO ?? "medium") as Esforco;
  return {
    modelo: env.MODELO || MODELO_PADRAO,
    esforco: ESFORCOS.includes(esforco) ? esforco : "medium",
    // Ligado a menos que digam "false" com todas as letras: na dúvida, protege.
    exigirAtestado: (env.EXIGIR_ATESTADO ?? "true").trim().toLowerCase() !== "false",
    atestado: {
      raizes: raiz(env.APPLE_RAIZ_APP_ATTEST, RAIZ_APP_ATTEST_PEM),
      appId: env.APPLE_APP_ID ?? "",
      aceitarDesenvolvimento: env.APP_ATTEST_ACEITAR_DESENVOLVIMENTO === "true",
    },
    assinatura: {
      raizes: raiz(env.APPLE_RAIZ_G3, RAIZ_G3_PEM),
      bundleId: env.APPLE_BUNDLE_ID ?? "",
      ambientes: env.STOREKIT_AMBIENTES ? lista(env.STOREKIT_AMBIENTES) : ["Production", "Sandbox"],
      produtos: lista(env.STOREKIT_PRODUTOS),
    },
    limiteDia: numero(env.LIMITE_DIA, 30),
    limiteMuralGratis: numero(env.LIMITE_MURAL_GRATIS, 1),
    limiteGlobalDia: numero(env.LIMITE_GLOBAL_DIA, 3000),
    tempoTotalMs: numero(env.TEMPO_TOTAL_MS, 25_000),
  };
}
