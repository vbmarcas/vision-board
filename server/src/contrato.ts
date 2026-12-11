/**
 * Formatos do contrato da IA (docs/IA_CONTRATO.md). Só o Gerente muda o contrato;
 * se este arquivo divergir dele, o contrato manda.
 */
import * as z from "zod/v4";

export const IDIOMAS = ["pt-BR", "en"] as const;
export type Idioma = (typeof IDIOMAS)[number];

/** Ids de `LifeArea` (Core/Sources/LumeaCore/LifeArea.swift). */
export const AREAS = [
  "health_body",
  "finances",
  "career",
  "love",
  "family",
  "spirituality",
  "home",
  "travel",
  "personal_growth",
  "leisure",
] as const;
export type Area = (typeof AREAS)[number];

/** Subtemas de imagem, PROVISÓRIOS no contrato. Descrição só para a IA entender. */
export const SUBTEMAS_POR_AREA: Record<Area, Record<string, string>> = {
  health_body: { food: "alimentação saudável", movement: "atividade física", rest: "descanso e sono", energy: "bem-estar e energia" },
  finances: { savings: "reserva e organização", investing: "investimentos", freedom: "liberdade", business: "negócio próprio" },
  career: { workspace: "espaço de trabalho", stage: "palco e reconhecimento", study: "estudo e diploma", team: "equipe e liderança" },
  love: { couple: "casal", romance: "encontros", wedding: "casamento", selflove: "amor-próprio" },
  family: { children: "filhos", gathering: "família reunida", play: "brincar", care: "cuidar de quem amamos" },
  spirituality: {
    meditation: "meditação",
    nature: "natureza e silêncio",
    gratitude: "gratidão",
    yoga: "yoga",
    faith: "fé (só quando a meta fala de fé, oração ou religião)",
  },
  home: { own_home: "casa própria", decor: "decoração", garden: "jardim", order: "organização" },
  travel: { beach: "praia", mountains: "montanha", cities: "cidades", adventure: "aventura" },
  personal_growth: { reading: "leitura", discipline: "rotina e disciplina", skills: "novas habilidades", confidence: "confiança" },
  leisure: { creativity: "arte e criatividade", music: "música", friends: "amigos", outdoors: "ar livre" },
};

export const SUBTEMAS = AREAS.flatMap((area) =>
  Object.keys(SUBTEMAS_POR_AREA[area]).map((id) => `${area}.${id}`),
) as [string, ...string[]];

export const SUBTEMA_FE = "spirituality.faith";

/** Lista legível dos subtemas, para as instruções da IA. */
export function listaDeSubtemas(): string {
  return AREAS.map(
    (area) =>
      `- ${area}: ` +
      Object.entries(SUBTEMAS_POR_AREA[area])
        .map(([id, desc]) => `${area}.${id} (${desc})`)
        .join(" · "),
  ).join("\n");
}

const texto = (max: number) => z.string().trim().min(1).max(max);
const area = z.enum(AREAS);
const idioma = z.enum(IDIOMAS);
const frequencia = z.enum(["diaria", "semanal", "mensal"]);

// ---------------------------------------------------------------- pedidos

export const PedidoPlano = z.object({
  sonho: texto(500),
  area,
  prazo: z.enum(["90d", "ano"]),
  idioma,
});
export type PedidoPlano = z.infer<typeof PedidoPlano>;

export const PedidoMural = z
  .object({
    metas: z
      .array(z.object({ id: texto(64), area, texto: texto(500) }))
      .min(1)
      .max(20),
    focoDoMes: area.nullable(),
    quantidade: z.number().int().min(1).max(3),
    idioma,
  })
  .refine((p) => new Set(p.metas.map((m) => m.id)).size === p.metas.length, {
    message: "ids de metas repetidos",
  });
export type PedidoMural = z.infer<typeof PedidoMural>;

export const PedidoRevisao = z.object({
  meta: z.object({ texto: texto(500), area }),
  habitos: z
    .array(
      z.object({
        titulo: texto(120),
        frequencia,
        vezesPorPeriodo: z.number().int().min(1).max(31),
        cumpridasNaSemana: z.number().int().min(0).max(100),
      }),
    )
    .max(10),
  respostas: z.object({
    deuCerto: z.string().max(1000),
    travou: z.string().max(1000),
    muda: z.string().max(1000),
  }),
  idioma,
});
export type PedidoRevisao = z.infer<typeof PedidoRevisao>;

// ---------------------------------------------------------------- respostas

const Afirmacoes = z.array(texto(160)).min(3).max(5);

export const RespostaPlano = z.object({
  meta: z.object({
    texto: texto(140),
    // Nome curto da meta (decisão 34): até 16 caracteres; as 1 a 2 palavras são conferidas em conferirSaida.
    apelido: texto(16),
    numero: z.number().nullable(),
    unidade: z.string().trim().max(20).nullable(),
    prazoDias: z.number().int().min(1).max(366),
  }),
  habitos: z
    .array(
      z.object({
        titulo: texto(80),
        frequencia,
        vezesPorPeriodo: z.number().int().min(1).max(31),
        valor: z.number().nullable(),
        unidade: z.string().trim().max(20).nullable(),
      }),
    )
    .min(2)
    .max(3),
  tarefas: z
    .array(z.object({ titulo: texto(80), prazoDias: z.number().int().min(0).max(366) }))
    .min(1)
    .max(2),
  marcos: z
    .array(z.object({ titulo: texto(80), aposDias: z.number().int().min(1).max(366) }))
    .min(2)
    .max(4),
  afirmacoes: Afirmacoes,
});
export type RespostaPlano = z.infer<typeof RespostaPlano>;

export const MuralSugerido = z.object({
  titulo: texto(60),
  layout: z.union([z.literal(4), z.literal(6), z.literal(9)]),
  metas: z.array(texto(64)).min(1).max(20),
  subtemas: z
    .array(
      z.object({
        id: z.enum(SUBTEMAS),
        peso: z.number().int().min(1).max(3),
        palavras: z.array(texto(30)).max(6),
      }),
    )
    .min(2)
    .max(6),
  afirmacoes: Afirmacoes,
});
export const RespostaMural = z.object({ murais: z.array(MuralSugerido).min(1).max(3) });
export type RespostaMural = z.infer<typeof RespostaMural>;

export const RespostaRevisao = z.object({
  sugestao: texto(500),
  ajustes: z
    .array(z.object({ habito: texto(120), vezesPorPeriodo: z.number().int().min(1).max(31) }))
    .max(3),
});
export type RespostaRevisao = z.infer<typeof RespostaRevisao>;

// ------------------------------------------------- o que a IA devolve
// A IA devolve sempre { recusa, resposta }: exatamente um dos dois vem preenchido.
// O servidor transforma isso no formato do contrato (200 ou 422).

function saidaDaIA<T extends z.ZodType>(resposta: T) {
  return z.object({ recusa: z.string().trim().min(1).max(400).nullable(), resposta: resposta.nullable() });
}
export const SaidaPlano = saidaDaIA(RespostaPlano);
export const SaidaMural = saidaDaIA(RespostaMural);
export const SaidaRevisao = saidaDaIA(RespostaRevisao);

export const FERRAMENTAS = ["plano", "mural", "revisao"] as const;
export type Ferramenta = (typeof FERRAMENTAS)[number];
