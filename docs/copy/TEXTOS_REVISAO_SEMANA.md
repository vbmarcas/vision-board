# Textos da revisão da semana (R8)

Redator, 12/12/2026. **Tudo PROVISÓRIO até a Vanessa aprovar.** Fonte: `App/Lumea/Screens/WeeklyReviewFlow.swift` e `App/Lumea/Resources/Localizable.xcstrings`. Quem troca no app é o Programador.

Critérios: o guia de estilo (voz próxima, sem pressa, sem culpa) e o tom do `revisao.json`: "pesou" no lugar de "atrapalhou"/"falta"; nada que aponte falha; **nenhuma pergunta na tela**.
"= " significa que o texto está bom e fica como está.

## Passo 1 · Como foi

| Onde | PT-BR atual | PT-BR novo | EN atual | EN novo |
|---|---|---|---|---|
| Título | Como foi a sua semana | = | How your week went | = |
| Subtítulo | Pelo que você marcou em cada meta. | = | Based on what you checked off for each goal. | = |
| Selo fraco | Pesou um pouco | = | A bit heavy | = |
| Selo médio | No caminho | = | On track | = |
| Selo forte | Semana forte | = | Strong week | = |
| Selo mensal ok | Mês em dia | = | Month done | **Month on track** |
| Selo mensal aberto | Falta este mês | **Para este mês** | Due this month | = |
| Contagem diária | %lld de %lld dias | = | %lld of %lld days | = |
| Contagem semanal | %lld de %lld nesta semana | = | %lld of %lld this week | = |
| Botão | Continuar | = | Continue | = |

Motivos: "Falta" cobra, "Para este mês" só informa. EN "Month done" dizia outra coisa que o PT ("em dia" = no ritmo), então "on track".

## Passo 2 · O que pesou

| Onde | PT-BR atual | PT-BR novo | EN atual | EN novo |
|---|---|---|---|---|
| Título | O que mais atrapalhou nesta semana? | **O que mais pesou nesta semana** | What got in the way most this week? | **What weighed on your week most** |
| Subtítulo | Escolha uma. Ajuda a sugerir o próximo passo. | **Escolha uma opção. Ela ajuda a sugerir o próximo passo.** | Pick one. It helps suggest your next step. | **Choose one. It helps suggest your next step.** |
| Opção | Nada atrapalhou | **Nada em especial** | Nothing got in the way | **Nothing in particular** |
| Opção | Falta de tempo | **Pouco tempo** | Short on time | = |
| Opção | Cansaço | = | Tiredness | = |
| Opção | Esqueci | = | I forgot | = |
| Opção | Motivação | **Pouca motivação** | Motivation | **Low motivation** |
| Opção | Saúde | = | Health | = |
| Opção | Dinheiro | = | Money | = |
| Opção | Outra coisa | = | Something else | = |

Motivos: o título era uma pergunta; vira frase. "Atrapalhou" põe a culpa no que a pessoa fez; "pesou" fala do que ela sentiu, igual ao selo "Pesou um pouco". "Motivação" sozinha não diz se faltou ou sobrou.

## Passo 3 · Ajustes

| Onde | PT-BR atual | PT-BR novo | EN atual | EN novo |
|---|---|---|---|---|
| Título | Ajustes para a próxima semana | = | Adjustments for next week | = |
| Subtítulo | Aceite só o que fizer sentido para você. | = | Accept only what feels right to you. | = |
| Sem ações | Nenhuma ação diária ou semanal para ajustar agora. | **Nada para ajustar por agora.** | No daily or weekly actions to adjust right now. | **Nothing to adjust for now.** |
| Sugestão | Sugestão: %@ | = | Suggestion: %@ | = |
| Botão | Aceitar | = | Accept | = |
| Botão | Manter | = | Keep | = |
| Link | Trocar a ação | = | Swap this action | = |
| Link | Manter a ação | = | Keep this action | = |
| Campo | Nova ação | = | New action | = |
| Botão | Concluir | = | Finish | = |
| Frequência | 3x por semana / todo dia / todo mês | = | 3x a week / every day / every month | = |

Motivo da mudança do "sem ações": a frase antiga lista o que a pessoa **não tem**; a nova só diz que está tudo bem.

## Passo 4 · Pronto

| Onde | PT-BR atual | PT-BR novo | EN atual | EN novo |
|---|---|---|---|---|
| Título | Semana revista | = | Week reviewed | = |
| Subtítulo | Seu plano da próxima semana está pronto. | = | Your plan for next week is ready. | = |
| Botão | Voltar aos murais | = | Back to boards | = |

## Frases do `revisao.json` (as sugestões que aparecem no passo 3)

Vi no meu próprio arquivo frases que terminam em pergunta: "Que tal reduzir…?", "Vamos facilitar?", "Que tal um próximo degrau?" (e no EN "How about…", "Shall we…", "Ready for the next step?"). Elas são convites e a pessoa responde com Aceitar/Manter, mas a minha regra é nunca perguntar na tela. **Dúvida para o Gerente:** quer que eu troque essas por frases afirmativas ("Reduzir para {vezes} por semana ajuda a voltar com leveza.")? Não mexi, porque mudaria a biblioteca embutida no app (o Programador teria de rodar o gerador de novo).

## Notas

- Esta lista não traz a linha "Revisões / Semanal · domingo" da aba Você: está boa.
- Chaves do `.xcstrings` que mudam: as do PT-BR acima marcadas em negrito. O Programador troca a chave e o texto.
