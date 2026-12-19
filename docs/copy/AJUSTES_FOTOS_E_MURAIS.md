# Ajustes pelo teste da Vanessa no iPhone (19/12/2026)

Dois achados dela, com os textos. Sem pergunta na tela. Lógica e telas são do Programador.

## 1. Escolher de onde vêm as fotos dos murais

Achado: os murais misturam as fotos do app com as que ela importou. Ela quer poder usar só as suas.

Onde: em Você → Suas fotos (e, se couber, ao fim da importação do álbum).

| Item | PT-BR | EN |
|---|---|---|
| Título da seção | Fotos dos murais | Photos in your boards |
| Opção 1 | Fotos do Lumea e as minhas | Lumea photos and mine |
| Opção 2 | Só as minhas fotos | Only my photos |
| Apoio (opção 2 ligada) | Os murais usam apenas as fotos que você importou. | Boards use only the photos you imported. |
| Apoio (opção 1 ligada) | Os murais misturam as fotos do app com as suas. | Boards mix the app's photos with yours. |
| Sem fotos importadas (opção 2 tocada) | Você ainda não importou fotos. Importe um álbum para usar só as suas. | You haven't imported photos yet. Import an album to use only yours. |
| Botão desse aviso | Importar um álbum | Import an album |
| Poucas fotos importadas (menos de 6, [conferir] o mínimo do mural) | Poucas fotos por enquanto. Os murais vão repetir as que você tem. | Few photos so far. Boards will repeat the ones you have. |

Sugestão de padrão: opção 1 até a pessoa importar um álbum; depois da primeira importação, oferecer a troca com a linha "Quer usar só as suas? Mude em Você → Suas fotos." (sem pergunta: "Para usar só as suas, mude em Você → Suas fotos." / "To use only yours, change it in You → Your photos.")

## 2. Depois de gerar murais, mostrar o resultado

Achado: ela tocou em Gerar murais e nada mudou na tela; precisou ir à aba Murais para saber se tinha gerado.

Proposta: ao terminar, abrir uma tela (ou folha) com os murais criados, cada um editável na hora.

| Item | PT-BR | EN |
|---|---|---|
| Enquanto gera | Criando seus murais… | Creating your boards… |
| Título do resultado | {N} murais prontos para {área} | {N} boards ready for {area} |
| Um mural só | 1 mural pronto para {área} | 1 board ready for {area} |
| Linha de apoio | Toque em um mural para ajustar fotos e frases. | Tap a board to adjust photos and phrases. |
| Botão por mural | Editar | Edit |
| Botão principal | Ver em Murais | See in Boards |
| Botão secundário | Gerar outros | Generate others |
| Aviso rápido (se for só um toast) | {N} murais criados em {área}. Veja em Murais. | {N} boards created in {area}. See them in Boards. |
| Limite do plano grátis atingido | Seu plano grátis tem 1 mural. Os outros ficam no plano completo. | Your free plan has 1 board. The others come with the full plan. |

Observação: o limite grátis é 1 mural (`freeBoardLimit = 1`). Se "Gerar murais" cria 3 para quem está no grátis, a tela de resultado precisa dizer isso, senão a pessoa fica sem entender. A última linha cobre esse caso. [conferir] com o Programador como o app trata hoje.

## 3. Poucas fotos da área do mural (item 47 do Programador)

Achado: os murais traziam fotos que não combinavam com a meta. Regra nova do app: o mural usa fotos da área da meta; foto "Sem área" nunca entra; dentro da área, prefere o subtema da meta. Quando faltam fotos, a tela avisa, sem culpa e sem pergunta.

| Situação | PT-BR | EN |
|---|---|---|
| Modo misto (fotos do Lumea e as minhas), faltam fotos da área | Poucas fotos de {área}. Completei com fotos do Lumea. | Few photos for {area}. I filled in with Lumea photos. |
| Modo "Só as minhas fotos", há algumas da área | Poucas fotos de {área}. O mural repete as que você tem. | Few photos for {area}. The board repeats the ones you have. |
| Modo "Só as minhas fotos", nenhuma da área | Você ainda não tem fotos de {área}. Importe um álbum para montar este mural. | You don't have photos for {area} yet. Import an album to build this board. |
| Botão (nos dois últimos casos) | Importar um álbum | Import an album |

Notas:
- Os avisos ficam em letra pequena, sob o mural ou no resultado do "Gerar murais" (seção 2).
- No caso sem nenhuma foto, o mural não é criado vazio: o aviso e o botão ocupam o lugar dele. [conferir] com o Programador.
- Quem quiser mais fotos da área também pode usar "Mudar área" numa foto já importada (texto em `TEXTOS_1_0_SEM_AUDIO.md`).

## 4. Estados da classificação por área (fotos importadas)

Achado: no álbum ligado, todas as fotos apareciam como "Sem área". O app precisa mostrar que está organizando e o que fazer com a que ficar sem área. Sem pergunta na tela.

| Situação | PT-BR | EN |
|---|---|---|
| Organizando (durante a importação) | Organizando as fotos por área… {N} de {M} | Sorting photos by area… {N} of {M} |
| Organizando, apoio | Pode sair desta tela. Continuamos em segundo plano. [conferir] | You can leave this screen. We keep going in the background. [conferir] |
| Terminou | {N} fotos organizadas por área. | {N} photos sorted by area. |
| Terminou, com sobras | {N} organizadas. {K} ficaram sem área. | {N} sorted. {K} have no area. |
| Foto sem área, em uma só linha (pedido do Gerente) | Sem área ainda. Toque para escolher a área. | No area yet. Tap to choose one. |
| Rótulo da foto sem área | Sem área ainda | No area yet |
| Linha de ajuda (ao tocar na foto) | Escolha a área para ela entrar nos murais. | Choose an area so it can join your boards. |
| Botão na foto | Mudar área | Change area |
| Aviso no topo da lista (há fotos sem área) | {K} fotos sem área não entram nos murais. Toque em uma para escolher. | {K} photos with no area stay out of your boards. Tap one to choose. |
| Falha na classificação | Não foi possível organizar as fotos agora. Elas continuam salvas. Tente de novo ao abrir o app. [conferir] | We couldn't sort the photos right now. They're still saved. Try again next time you open the app. [conferir] |
| Botão da falha | Organizar de novo | Sort again |

Notas:
- "Sem área ainda" substitui "Sem área": o "ainda" diz que é passageiro.
- O aviso de topo e a regra "foto sem área nunca entra em mural" precisam andar juntos: sem o aviso, a pessoa não entende por que o mural ficou com poucas fotos.

## 5. Aba Murais redesenhada (item 48 do Programador)

Desenho: carrossel com um mural por vez (o primeiro é o "Mural de hoje"); sob cada mural, área, frase, "Editar" e "Compartilhar"; "+" no topo para gerar novos; folha de edição; a linha da tela de bloqueio vai para o fim. Sem pergunta na tela.

### Carrossel e contagem

| Item | PT-BR | EN |
|---|---|---|
| Rótulo do primeiro | Mural de hoje | Today's board |
| Contagem | {N} de {M} | {N} of {M} |
| Botão sob o mural | Editar | Edit |
| Botão sob o mural | Compartilhar | Share |
| Botão do topo (acessibilidade) | Gerar novos murais | Generate new boards |
| Área e frase | {área} · (frase do mural) | {area} · (board phrase) |

### Linha da tela de bloqueio (fim da aba, com plural)

| Quantos | PT-BR | EN |
|---|---|---|
| 0 | Tela de bloqueio: nenhum mural ainda | Lock Screen: no boards yet |
| 1 | Tela de bloqueio ativa · 1 mural | Lock Screen on · 1 board |
| N | Tela de bloqueio ativa · {N} murais | Lock Screen on · {N} boards |

(Usar a regra de plural do sistema; no EN, "1 board" e "{N} boards".)

### Folha de edição

| Item | PT-BR | EN |
|---|---|---|
| Título da folha | Editar mural | Edit board |
| Dica, sob o título | Toque em uma foto para trocar. | Tap a photo to change it. |
| Botão da foto (acessibilidade) | Trocar esta foto | Change this photo |
| Seção da frase | Frase | Phrase |
| Botão | Trocar frase | Change phrase |
| Subtítulo das sugestões | Sugestões para {área} | Suggestions for {area} |
| Opção própria | Escrever a minha | Write my own |
| Campo (texto de exemplo) | Sua frase | Your phrase |
| Botão do campo | Usar esta frase | Use this phrase |
| Botão | Trocar todas as fotos | Change all photos |
| Apoio do botão | Escolhemos outras fotos da área {área}. | We pick other photos from {area}. |
| Botão (vermelho, fim) | Excluir este mural | Delete this board |
| Fechar | Pronto | Done |
| Aviso rápido após trocar | Mural atualizado. | Board updated. |

### Confirmação de excluir

| Item | PT-BR | EN |
|---|---|---|
| Título | Excluir este mural | Delete this board |
| Texto | Ele sai da sua lista de murais. Suas fotos continuam salvas. | It leaves your list of boards. Your photos stay saved. |
| Botão destrutivo | Excluir | Delete |
| Botão de saída | Cancelar | Cancel |
| Aviso rápido depois | Mural excluído. | Board deleted. |
| Linha a mais, se era o único mural | A tela de bloqueio deixa de trocar até você gerar outro mural. | The Lock Screen stops changing until you generate another board. |

### Estado vazio

| Situação | PT-BR | EN |
|---|---|---|
| Sem murais, com metas | **Nenhum mural ainda**<br>Gere murais a partir das suas metas.<br>Botão: Gerar murais | **No boards yet**<br>Generate boards from your goals.<br>Button: Generate boards |
| Sem murais e sem metas | **Nenhum mural ainda**<br>Crie uma meta e gere murais com as suas fotos.<br>Botão: Criar uma meta | **No boards yet**<br>Create a goal and generate boards with your photos.<br>Button: Create a goal |

### Linha do plano grátis (ao tocar no "+")

| Item | PT-BR | EN |
|---|---|---|
| Título | Seu plano grátis tem 1 mural | Your free plan has 1 board |
| Texto | Para criar mais murais, assine o plano completo. Teste grátis por 7 dias. | To create more boards, get the full plan. Free for 7 days. |
| Botão principal | Ver planos | See plans |
| Botão de saída | Agora não | Not now |

Notas:
- "Gerar novos" some da tela; o "+" no topo leva ao mesmo fluxo de "Gerar murais" (seção 2).
- O aviso de poucas fotos da área (seção 3) aparece sob o mural afetado, em letra pequena.
- Textos "Trocar frase" usam as frases da biblioteca da área (já escritas); a frase própria não passa por sugestão.

## 6. Assinatura: preços e limite do plano grátis (item 49)

| Situação | PT-BR | EN |
|---|---|---|
| Preços não carregaram | Não foi possível carregar os preços agora. | We couldn't load the prices right now. |
| Botão | Tentar de novo | Try again |
| Apoio (se continuar falhando) | Confira sua conexão. Você pode continuar no plano grátis. | Check your connection. You can continue on the free plan. |
| Limite, folha antes da assinatura (meta) | Seu plano grátis chegou a 3 metas. | Your free plan has reached 3 goals. |
| Limite, folha (mural) | Seu plano grátis tem 1 mural. | Your free plan has 1 board. |
| Botão principal | Ver planos | See plans |
| Botão de saída | Agora não | Not now |

Notas: a folha tem uma linha só, com os dois botões. No lugar de "—" nunca aparece traço: se o preço faltar, mostrar o aviso e o botão "Tentar de novo", e deixar "Começar 7 dias grátis" desligado até carregar.

## 7. Aba Metas organizada (item 50)

Ordem, de cima para baixo: Hoje (aberta), Esta semana (aberta), Suas metas (fechada), Concluídas (fechada, só se existir). Sem pergunta na tela.

### Títulos com contagem

| Seção | PT-BR | EN |
|---|---|---|
| Hoje, 0 | Hoje | Today |
| Hoje, 1 | Hoje · 1 passo | Today · 1 step |
| Hoje, N | Hoje · {N} passos | Today · {N} steps |
| Esta semana, 0 | Esta semana | This week |
| Esta semana, 1 | Esta semana · 1 passo | This week · 1 step |
| Esta semana, N | Esta semana · {N} passos | This week · {N} steps |
| Suas metas, 1 | Suas metas · 1 | Your goals · 1 |
| Suas metas, N | Suas metas · {N} | Your goals · {N} |
| Concluídas, 1 | Concluída · 1 | Done · 1 |
| Concluídas, N | Concluídas · {N} | Done · {N} |

### Linhas

| Item | PT-BR | EN |
|---|---|---|
| Contagem na linha da meta | {N} de {M} passos | {N} of {M} steps |
| Meta sem passos | Sem passos ainda | No steps yet |
| Ver todos (Esta semana, após 5) | Ver todos | See all |
| Recolher | Ver menos | See less |

### Dias relativos (Esta semana)

| Dia | PT-BR | EN |
|---|---|---|
| Amanhã | Amanhã | Tomorrow |
| 2 a 6 dias à frente | Nome do dia: Quinta, Sexta, Sábado… (com a data, ex.: "Quinta · 24") | Day name: Thursday, Friday… (with date, e.g. "Thursday · 24") |
| 7 dias à frente ou mais | Data: {dia} de {mês} | Date: {month} {day} |

(Hoje não aparece em "Esta semana", porque já está na primeira seção. Nome do dia pelo calendário do sistema, na língua do app.)

### Estados vazios

| Seção | PT-BR | EN |
|---|---|---|
| Hoje, sem passos | Nada para hoje. Aproveite o dia. | Nothing for today. Enjoy your day. |
| Hoje, tudo feito | Tudo feito por hoje. | All done for today. |
| Esta semana, vazia | Nenhum passo marcado para os próximos dias. | No steps planned for the coming days. |
| Suas metas, nenhuma | **Nenhuma meta ainda**<br>Crie sua primeira meta e o app monta o plano.<br>Botão: Criar uma meta | **No goals yet**<br>Create your first goal and the app builds the plan.<br>Button: Create a goal |
| Concluídas | (a seção não aparece se estiver vazia) | (section hidden when empty) |

Notas:
- "Aproveite o dia" é pedido leve, sem cobrança. Não usar "Parabéns" nem pontuação.
- A linha de meta, ao tocar, abre a meta; "{N} de {M} passos" não mostra porcentagem, para não pesar.
