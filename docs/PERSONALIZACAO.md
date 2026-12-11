# Personalização pronta: a "inteligência" do Lumea sem IA na hora

Escrito pelo Gerente em 11/12/2026 (decisão 36). Só o Gerente muda este arquivo. Quem precisar de mudança pede no relato.

## A ideia

O app não chama IA. Ele tem uma **biblioteca** escrita agora, durante a construção, e um **motor de regras** no `LumeaCore`.
- O motor lê o que a pessoa escreveu (o sonho), a área e o prazo.
- Depois escolhe a receita certa da biblioteca e preenche com os dados dela: valor, unidade, mês, lugar.
- Tudo acontece no iPhone, sem custo por uso. O texto da pessoa nunca sai do aparelho.

A saída do motor tem **o mesmo formato** das respostas de `docs/IA_CONTRATO.md` (plano, murais e revisão). As telas não mudam.

## Quem faz o quê

| Parte | Quem | Onde |
|---|---|---|
| Conteúdo da biblioteca (receitas, afirmações, lugares, regras da revisão, títulos de murais) | Redator (`pedidos/REDATOR.md`) | `conteudo/biblioteca/*.json` |
| Motor que lê o conteúdo e monta as respostas, com testes | Programador (`pedidos/PROGRAMADOR.md`) | `Core/` |
| Revisão do tom e de uma amostra | Vanessa | — |

O Programador começa com um conteúdo inicial pequeno (as receitas provisórias que já existem em `PlanB.swift`, convertidas para o formato abaixo). O Redator enche a biblioteca em paralelo. Os dois só combinam pelo formato deste arquivo.

## Formato do conteúdo

Todos os textos vêm em PT-BR e EN: `{ "pt-BR": "...", "en": "..." }`. Sem gênero ("Eu escolho", nunca "Estou pronta"). Linguagem da decisão 26: neutra e espiritualista, sem religião. Sem dieta extrema, sem promessa de dinheiro, sem promessa mágica.

### `conteudo/biblioteca/<area>.json`, um por área (10 arquivos)

```json
{
  "area": "finances",
  "generica": { "...": "uma receita, usada quando nenhuma outra combina" },
  "receitas": [
    {
      "id": "finances.reserva",
      "palavras": { "pt-BR": ["reserva", "emergencia", "guardar", "poupar", "economizar"],
                    "en": ["emergency", "savings", "save", "rainy"] },
      "subtemas": [ { "id": "finances.savings", "peso": 3 }, { "id": "finances.freedom", "peso": 1 } ],
      "tipoNumero": "dinheiro",
      "apelido": { "pt-BR": "Reserva", "en": "Savings" },
      "meta": { "pt-BR": "Juntar {valor} para a reserva até {mes}",
                "en": "Save {valor} for my emergency fund by {mes}" },
      "metaSemNumero": { "pt-BR": "Montar minha reserva até {mes}",
                         "en": "Build my emergency fund by {mes}" },
      "habitos": [
        { "titulo": { "pt-BR": "Guardar {parcela}", "en": "Set aside {parcela}" },
          "frequencia": "mensal", "vezesPorPeriodo": 1, "precisaNumero": true },
        { "titulo": { "pt-BR": "Anotar os gastos do dia", "en": "Write down today's spending" },
          "frequencia": "diaria", "vezesPorPeriodo": 1 }
      ],
      "tarefas": [ { "titulo": { "pt-BR": "Abrir uma conta só para a reserva", "en": "Open an account just for savings" }, "prazoDias": 7 } ],
      "marcos": [ { "titulo": { "pt-BR": "Primeiro quarto do caminho", "en": "First quarter of the way" }, "fracaoDoPrazo": 0.25 } ],
      "afirmacoes": [ { "pt-BR": "Cada valor guardado me dá mais tranquilidade.", "en": "Every amount I save gives me more peace of mind." } ]
    }
  ]
}
```

- **Quantidade:** 8 receitas por área, mais a genérica. Em `personal_growth`, uma das 8 é "largar um hábito" (fumar, beber, celular, doce, roer unha), com hábitos de observação e troca e uma tarefa de procurar apoio profissional, se fizer sentido. Sem conselho médico e sem promessa. Cada receita tem de 2 a 3 hábitos, de 1 a 2 tarefas, de 2 a 4 marcos e de 5 a 8 afirmações. São as mesmas faixas do contrato.
- **`palavras`:** escritas sem acento e em minúsculas. Vale o começo da palavra: "econom" pega "economizar" e "economia". Inclua sinônimos e jeitos comuns de falar.
  - Pode ter mais de uma palavra ("renda extra", "nome sujo", "lose weight"). Nesse caso, a expressão inteira precisa aparecer no sonho, já normalizado, nessa ordem; o começo de palavra vale só para a última.
- **`subtemas`:** de 2 a 6, só da lista de `docs/IA_CONTRATO.md`. O subtema `spirituality.faith` só entra numa receita cujas palavras falem de fé.
- **`tipoNumero`:** `dinheiro`, `peso`, `distancia`, `contagem` ou `nenhum`.
  - Se o sonho trouxer um número do tipo certo, usa `meta`.
  - Senão, usa `metaSemNumero`, e os hábitos com `precisaNumero` saem.
  - Se sobrarem menos de 2 hábitos, entram os da genérica.
- **`fracaoDoPrazo`:** de 0 a 1; o marco cai nessa fração do prazo.

### Lacunas que o motor preenche

| Lacuna | O que vira | Exemplo |
|---|---|---|
| `{valor}` | número com a unidade, no formato do idioma | "R$ 9.000", "6 kg", "12 livros" |
| `{numero}`, `{unidade}` | as partes separadas | "6", "kg" |
| `{parcela}` | valor ÷ número de períodos até o prazo, arredondado para cima | "R$ 900 por mês" |
| `{mes}` | mês e ano do prazo | "outubro de 2027" |
| `{lugar}`, `{doLugar}`, `{paraLugar}` | lugar encontrado no sonho, com a preposição certa | "Japão", "do Japão", "para o Japão" |
| `{apelido}` | apelido da meta (decisão 34) | "Japão" |

**Escolha do texto da meta (regra fechada em 11/12, depois das dúvidas do Redator):**
- A receita pode ter até 4 versões da meta. O motor tenta nesta ordem e fica com a **primeira cujas lacunas tenham todas um dado**:
  1. `metaLugar` (opcional): número e lugar juntos, como "Juntar {valor} para viajar {paraLugar} até {mes}";
  2. `meta`;
  3. `metaSemNumero`;
  4. `metaSemLugar`.
- Pelo menos uma das versões precisa usar só `{mes}` e `{apelido}`, para nunca ficar sem texto. O validador confere isso.
- Uma receita sem número (`tipoNumero: "nenhum"`) pode repetir o mesmo texto em `meta` e `metaSemNumero`.

**Qualquer outra frase** (hábito, tarefa, marco ou afirmação) que tenha uma lacuna sem dado é pulada. `precisaNumero` e `precisaLugar` podem ser escritos para deixar claro, mas o motor pula a frase mesmo sem eles. Se, depois de pular, uma faixa ficar abaixo do mínimo, o motor completa com a genérica da área.

### `conteudo/biblioteca/lugares.json`

Cerca de 150 destinos comuns para quem fala português e inglês: países, cidades e regiões famosas.

```json
[ { "id": "japao", "nomes": { "pt-BR": ["japao", "japão", "toquio", "tokyo"], "en": ["japan", "tokyo"] },
    "lugar": { "pt-BR": "Japão", "en": "Japan" },
    "doLugar": { "pt-BR": "do Japão", "en": "Japan" },
    "paraLugar": { "pt-BR": "para o Japão", "en": "to Japan" } } ]
```

Com lugar encontrado, o apelido passa a ser o lugar ("Japão"). Isso vale em qualquer área.

### `conteudo/biblioteca/afirmacoes.json`

30 afirmações gerais por área, as mesmas do plano antigo do Redator. São usadas no ritual e no mural quando a receita não tem o bastante.

### `conteudo/biblioteca/revisao.json` (revisão guiada)

- **Por hábito:** a taxa da semana (cumpridas ÷ vezes por período) decide a faixa:

  | Faixa | Taxa | O que o motor faz |
  |---|---|---|
  | `fraco` | abaixo de 40% | sugere reduzir: uma vez a menos, ou metade do valor |
  | `medio` | de 40% a 89% | sugere manter |
  | `forte` | 90% ou mais | elogia e, depois de 3 semanas, sugere subir um pouco |

  Cada faixa tem frases prontas com lacunas `{habito}` e `{vezes}`.
- **Pelas respostas:** "o que travou" é lido por palavras e cai num motivo: `tempo`, `cansaco`, `esqueci`, `dinheiro`, `motivacao`, `saude` ou `outro`. Cada motivo tem de 3 a 5 sugestões gentis.
- A saída é `{ sugestao, ajustes[] }`, igual ao contrato.

### `conteudo/biblioteca/murais.json`

Modelos de título para os murais ("{apelido1} e {apelido2}", "Foco: {area}", "Meu {mes}") e regras de peso: o foco do mês ocupa metade das fotos, como já está no Core.

## Regras do motor (Programador)

1. **Normalizar:** minúsculas, sem acento, sem pontuação.
2. **Escolher a receita:**
   - Dentro da área escolhida, ganha quem tiver mais palavras encontradas.
   - Empate: vale a ordem do arquivo. Nenhuma palavra: usa a genérica.
   - Se outra área tiver pelo menos 2 palavras a mais, a tela de plano pode sugerir trocar de área. Essa sugestão é só um aviso; nunca muda sozinha.
3. **Achar o número:**
   - Dinheiro: "R$ 9.000", "9 mil", "9k", "9000 reais", "$5,000".
   - Peso: "6 kg", "6 quilos".
   - Distância: "10 km", "5k" numa receita de corrida.
   - Contagem: "12 livros".
   - Número de tipo errado para a receita é ignorado.
   - Número absurdo também é ignorado, e vale a versão sem número. Peso: acima de 30 kg em 90 dias ou de 50 kg em 1 ano. Distância: acima de 100 km. Contagem: acima de 365.
4. **Achar o prazo:** um mês escrito no sonho ("em outubro de 2027") ganha do prazo escolhido, se couber nele. Senão, vale o prazo escolhido: 90 dias ou 1 ano.
5. **Achar o lugar:** pela lista de `lugares.json`.
6. **Montar:**
   - preencher as lacunas;
   - pular frases sem dado;
   - garantir as faixas do contrato (hábitos, tarefas, marcos, afirmações e apelido de até 16 caracteres).
7. **Variar sem sortear à toa:** quando houver mais afirmações do que o necessário, escolher com o gerador com semente que já existe (`SeededRandom`). A mesma pessoa vê a mesma escolha no mesmo dia.
8. **Coerência:** a parcela tem de caber no prazo. "Guardar R$ 500 por mês, 7 de 18 meses" com prazo de 10 meses é erro, e precisa de teste.

## Prova de qualidade

- **Um teste para cada receita**, com um sonho de exemplo em PT-BR e outro em EN. O teste confere a receita escolhida e um plano completo e dentro das faixas.
- **Um conjunto de 40 sonhos reais de exemplo**, escritos pelo Redator do jeito que as pessoas falam (com erro de digitação, gíria, sem acento), mais o resultado esperado de cada um. O motor precisa acertar a receita em pelo menos 36 deles.
- O Core continua testado no Windows.
