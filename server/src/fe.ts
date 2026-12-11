/**
 * Regra do contrato: o subtema `spirituality.faith` só sai se o texto da pessoa
 * falar de fé, oração ou religião (leitura do Gerente; a Vanessa ainda confirma).
 *
 * A IA recebe a regra nas instruções, e o servidor confere de novo aqui,
 * porque instrução não é garantia. Palavras ambíguas ficaram de fora de propósito
 * ("santo", "pastor", "mass", "espiritual"): na dúvida, nada de imagem de fé.
 */

const PALAVRAS_DE_FE = [
  // português
  "fé", "oração", "orações", "orar", "oro", "rezar", "rezo", "reza", "terço",
  "deus", "jesus", "cristo", "cristã", "cristão", "cristãos", "igreja", "igrejas",
  "religião", "religiões", "religioso", "religiosa", "bíblia", "bíblica", "evangelho",
  "culto", "missa", "louvor", "templo", "terreiro", "umbanda", "candomblé", "espírita",
  "espiritismo", "sinagoga", "mesquita", "alá", "orixá", "orixás",
  // inglês
  "faith", "pray", "praying", "prayer", "prayers", "god", "jesus", "christ", "christian",
  "church", "churches", "religion", "religious", "bible", "biblical", "gospel", "worship",
  "synagogue", "mosque", "allah", "rosary", "scripture", "scriptures",
];

const EXPRESSAO = new RegExp(
  `(?<![\\p{L}\\p{N}])(${PALAVRAS_DE_FE.map((p) => p.normalize("NFC")).join("|")})(?![\\p{L}\\p{N}])`,
  "iu",
);

/** O texto fala de fé, oração ou religião? */
export function falaDeFe(texto: string): boolean {
  return EXPRESSAO.test(texto.normalize("NFC"));
}
