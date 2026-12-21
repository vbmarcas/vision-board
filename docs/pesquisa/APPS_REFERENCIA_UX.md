# Apps de referência e um Lumea mais limpo (P5, 21/12/2026)

Documento interno. Cita concorrentes pelo nome; nada daqui vai para app, loja, site ou anúncio. Não copiar texto, arte nem nome de nenhum app: levar só a estrutura.

**Pergunta:** o que deixa os apps de metas, hábitos e vision board fáceis de usar, e como fica o Lumea mais simples, tela por tela?

**Como foi lido:**
- Páginas da App Store dos EUA, sites oficiais, centrais de ajuda e análises públicas.
- Nada foi baixado nem instalado. Por isso, **onboarding e preço não foram vistos dentro de nenhum app**, e as telas por dentro quase não aparecem nas páginas.
- O Lumea foi lido no código (`App/Lumea/Screens/`, 21/12/2026).

**Selos:**
- **visto**: página oficial ou App Store, hoje;
- **relatado**: terceiro, pode estar velho;
- **leitura minha**: interpretação.

## Resposta curta

**Os apps que parecem simples abrem no "hoje" e têm um gesto só para marcar.** Nenhum dos 5 vision boards mais avaliados nos EUA tem uma tela "hoje" com algo para marcar. Juntar o mural e a lista do dia numa tela só é o espaço livre do Lumea (leitura minha, a mesma conclusão do P4).

**O Lumea está "jogado" por 4 motivos (visto no código):**
1. **Repetição:**
   - "Esta semana" aparece duas vezes na mesma tela;
   - há 3 botões para criar meta;
   - há 5 entradas para gerar murais;
   - o favorito aparece em 3 lugares.
2. **Coisa demais em cada tela:**
   - o editor de mural tem cerca de 12 controles;
   - "Suas fotos" empilha até 5 avisos.
3. **Becos sem saída:**
   - não dá para editar nem apagar uma meta;
   - não dá para mudar a hora dos lembretes;
   - a tela de bloqueio aparece "Ativa" fixo no código.
4. **Folhas dentro de folhas:** até 5 ou 6 níveis em Você → Suas fotos → guias.

**Proposta em uma linha:**
- **4 abas: Hoje · Metas · Murais · Você.**
- "Hoje" mostra o mural do dia e os passos para marcar.
- Criar meta em 3 telas.
- Murais em grade, com um botão de gerar.
- Tudo o que é ajuste vai para Você.

## 1. Os apps de referência

### Metas

| App | Nota e avaliações (EUA) | Tela inicial | Abas | Criar | Marcar | Progresso | O que deixa limpo | Preço |
|---|---|---|---|---|---|---|---|---|
| Strides | 4,8 · ~19 mil | Lista do que vence hoje | Hoje, relatórios, etiquetas, ajustes (nomes parciais) | Mais de 150 modelos, ou do zero; 4 tipos de meta | Deslizar para sim ou não, ou digitar um número | Barra com linha de ritmo, "dia perfeito", taxa e calendário | Várias metas visíveis numa tela; um sinal por meta | Grátis com 1 a 3 itens; ~US$ 40 por ano |
| Griply | 4,7 · 214 | "Hoje", com tarefas e hábitos juntos; o atrasado passa para o dia seguinte | Hoje, Metas, Hábitos, Calendário e mais | Valor inicial, alvo e prazo; liga hábitos e tarefas à meta | Um toque; deslizar dá mais opções | Gráfico até o alvo, que fica verde em 100% | Estrutura visão → áreas → metas → passos | Grátis com 2 hábitos; US$ 20 a 50 por ano |
| Lifetick | 1,0 · 1 | Painel de metas e passos | Metas, tarefas, diário, rastreadores, valores | Escreve a meta e responde 5 perguntas (medir, realista, valor, prazo) | Marcar o passo | Passos e relatórios | Pouca evidência de uso (1 avaliação) | Grátis com 2 metas; US$ 29 a 40 por ano |

Tudo **visto**, exceto o que diz "nomes parciais".

### Hábitos

| App | Nota e avaliações (EUA) | Tela inicial | Criar | Marcar | Progresso | O que deixa limpo ou poluído | Preço |
|---|---|---|---|---|---|---|---|
| Streaks | 4,8 · ~27 mil, prêmio de design da Apple | Páginas de 6 ícones (até 24) | "+", tarefa, dias e lembrete **[relatado]** | Um toque; marca também pelo widget, relógio, Siri e Saúde | O próprio ícone mostra a sequência; tema dourado no dia completo | Limite de 6 por página; o progresso fica no item | US$ 5,99 uma vez |
| Habitify | 4,6 · ~7 mil | Lista do dia; um botão abre a semana | Nome, repetição, meta; lembrete opcional | Deslizar para um lado conclui, para o outro pula ou falha **[relatado]** | Sequência, calendário, grade de meses | Reclamação: precisa trocar de aba para ver o progresso | ~US$ 50 por ano |
| Atoms | 4,8 · ~11 mil | Lição curta ao abrir, depois os hábitos | Com guia: começar pequeno, hora e lugar, quem você quer ser | **Segurar o dedo:** o círculo enche e o celular vibra | O círculo, marcos, "dias perfeitos" | Calmo; o gesto é elogiado | Grátis com 3 hábitos; ~US$ 40 por ano |
| Fabulous | 4,4 · ~90 mil | Rotinas da manhã, tarde e noite em cartões **[relatado]** | "Jornadas" prontas | Uma tarefa por tela cheia | Pouco claro | Elogio: uma coisa por vez. Crítica: animação, notificações e ofertas demais **[relatado]** | Assinatura, preços variados |
| Finch | 4,9 · ~787 mil | O bichinho no centro, com as metas do dia | Sugestões ou escrever | Marca e ganha moedas **[relatado]** | O bichinho cresce; **não pune a falha** | Acolhedor; uma análise achou loja, moedas e missões demais **[relatado]** | Grátis completo; pago opcional |
| Structured | 4,8 · ~170 mil | Linha do tempo do dia | "+", título, hora e duração **[relatado]** | Um toque, com 3 s para desfazer e som | Quase nenhum: foco no hoje | Bonito e simples; elogiado por quem tem TDAH | Grátis; pago opcional |

### Vision board (os 5 mais avaliados nos EUA, 21/12/2026) **[visto]**

| # | App | Nota · avaliações | O que faz | Principais reclamações |
|---|---|---|---|---|
| 1 | Vision Board Perfectly Happy | 4,8 · ~4,6 mil | Fotos dela ou de banco, afirmações, música e voz, vídeo do quadro, widget | Fotos com cara de banco de imagem, voz robótica, travamentos |
| 2 | Vision Board & Goal Tracker | 4,7 · ~3,8 mil | Modelos, fotos, frases, planejador de metas, widget na tela de bloqueio | Quadros que somem, não dá para mover sem apagar, travamentos |
| 3 | Vision Board ++ | 4,9 · ~3,1 mil | Grade ou forma livre, sessões de afirmação, gravar a própria voz | É chato definir a duração da meta (2 passos); dúvida no preço |
| 4 | Vision Board 2027 | 4,6 · ~2,7 mil | Metas nas 9 áreas do Bagua, quadro rápido, senha | Poucos fundos, seletor de fotos ruim, compartilhar só por print, caro |
| 5 | Visuapp | 4,7 · ~2,2 mil | Foto, afirmação e categoria; deslizar para ver o sonho; contador de tempo visualizando | Falta um guia para montar; última versão de 2023 |

**Nenhum dos 5 mostra uma tela "hoje" com passos para marcar** (pela descrição e pelas avaliações; as telas por dentro não foram vistas).

O app de referência do onboarding está em `docs/onboarding/REFERENCIA_FLUXO.md`. Dele vêm as ideias de um toque por tela, telas condicionais e permissões depois do "sim".

## 2. O que faz parecer simples (padrões) e o que irrita

**12 padrões** (leitura minha a partir das tabelas):
1. **A primeira tela é o hoje** (Strides, Griply, Habitify, Structured), e não um painel de números.
2. **Um gesto conclui.** O resto fica num deslizar ou num toque longo.
3. **O gesto tem recompensa física:** vibração, som, um círculo que enche.
4. **O progresso fica no próprio item:** o ícone ou o círculo. Não precisa abrir gráfico.
5. **Um sinal por item:** uma barra ou um anel. Os gráficos ficam em outra tela.
6. **"Dia completo" como fechamento do dia.**
7. **Criar com sugestões ou modelos.** Começar do zero é a exceção.
8. **Poucos campos ao criar:** nome, repetição, lembrete opcional.
9. **Limite visível:** 6 por página, até 3 mudanças ao mesmo tempo.
10. **Marcar sem abrir o app:** widget, relógio, Siri.
11. **Desfazer fácil e sem culpa:** 3 s para desfazer; não punir a falha.
12. **O avançado fica escondido:** relatórios, etiquetas e IA fora da tela principal.

**5 coisas que as pessoas odeiam:**
1. Grátis que não serve para nada, ou que se diz grátis e exige assinatura.
2. Notificações e ofertas demais.
3. O jogo engolindo o hábito (moedas e lojas).
4. Perder dados ou travar. É a pior crítica nos vision boards.
5. Editar o quadro com rigidez (não move, não troca).

## 3. O Lumea de hoje, tela por tela: o que está "jogado"

Fonte: leitura do código em 21/12/2026. Abas de hoje: **Metas · Murais · Você** (Ouvir está escondida, decisão 46).

| Tela | O que está jogado |
|---|---|
| **Metas** | <ul><li>"Esta semana" aparece 2 vezes: como seção e como título dos cartões de baixo.</li><li>"+", "Planejar algo novo" e "Criar uma meta" fazem a mesma coisa.</li><li>"Suas metas" abre **fechada**, então o progresso das metas fica escondido.</li><li>Os cartões da semana pedem rolagem.</li></ul> |
| **Detalhe da meta** | <ul><li>**Não dá para editar nem apagar a meta**, embora o "Revise" diga que tudo é editável depois.</li><li>Os hábitos diários e semanais não aparecem.</li></ul> |
| **Nova meta** | <ul><li>5 telas e cerca de 6 toques.</li><li>Uma tela só para escolher a área, entre 10 chips.</li><li>O campo "Apelido" na revisão.</li><li>Depois de salvar, ainda abre uma folha automática "Gerar murais com esta meta?", com 3 escolhas.</li></ul> |
| **Murais** | <ul><li>Alternar carrossel/grade.</li><li>Chips de filtro com rolagem: Todos, Favoritos, Misturados e mais 10 áreas, que viram 12 com o P6.</li><li>Contador "1 de N".</li><li>Linha "Tela de bloqueio ativa".</li><li>O "Compartilhar" se repete na tela cheia do mural.</li></ul> |
| **Gerar murais** | <ul><li>3 perguntas (áreas, quantos, formato) antes de gerar.</li><li>Há uma segunda forma de gerar, diferente, depois de salvar a meta.</li></ul> |
| **Editar mural** | <ul><li>Cerca de 12 controles.</li><li>"Pronto" aparece em dois botões.</li><li>"Trocar todas as fotos" repete o "Trocar fotos" de outra tela.</li><li>O favorito repete o da aba.</li></ul> |
| **Você** | <ul><li>"Tela de bloqueio · Ativa" está fixo no código e pode estar errado.</li><li>"Lembretes" não abre nada depois de permitido.</li><li>O widget é só uma prévia.</li><li>Um parágrafo de 3 linhas aparece quando os lembretes são recusados.</li></ul> |
| **Suas fotos** | <ul><li>Até 5 avisos de uma linha empilhados.</li><li>Cartão "Fotos dos murais" com 2 escolhas, explicação e chave de fé.</li><li>3 botões no rodapé.</li></ul> |
| **Guias** | <ul><li>O guia da tela de bloqueio tem 3 entradas.</li><li>"Como escolher suas imagens" tem 4 entradas e ainda abre sozinho depois do primeiro mural.</li><li>Caminho mais fundo: 5 a 6 telas empilhadas.</li></ul> |

## 4. Proposta: um Lumea mais simples

### Abas: **Hoje · Metas · Murais · Você** (4, o teto da decisão 37)

- **Leitura minha:**
  - A decisão 38 pôs as ações do dia em primeiro lugar.
  - A ciência (P4) pede que o mural venha **sempre junto** de um próximo passo.
  - A aba Hoje faz as duas coisas.
  - Metas fica só com a lista das metas, e Murais com a biblioteca.
- **Alternativa, se ela preferir 3 abas:** manter Metas como a primeira, mas com a faixa do mural do dia no topo e "Suas metas" sempre aberta. É o mesmo conteúdo, em menos abas e com mais rolagem.

### Tela inicial: **Hoje**

De cima para baixo, **no máximo 3 blocos na primeira tela:**
1. **Data e uma frase curta** (uma linha).
2. **O mural do dia**, numa faixa de cerca de 1/3 da tela.
   - Toque abre em tela cheia.
   - Nenhum botão em cima da foto.
3. **Hoje**: os passos do dia.
   - A meta foco vem primeiro.
   - Cada passo é uma linha: a cor da área, o gatilho e o título ("Depois do café · estudar 30 min").
   - **Um toque marca**, com uma vibração leve e 3 s para desfazer.
   - Quando tudo estiver feito, um fechamento de "dia completo" (texto para o Redator).

Embaixo, **no máximo 1 cartão**, que aparece só quando faz sentido:
- domingo: revisar a semana;
- dia 1: foco do mês;
- depois de uma semana ruim: recomeçar na segunda;
- uma vez só: pôr os murais na tela de bloqueio.

**Sai do Hoje:**
- a seção "Esta semana" (vai para dentro de cada meta, ou para um "ver a semana");
- os cartões fixos "Revisar" e "Planejar";
- qualquer botão duplicado de criar.

### Metas

- Título "Metas" e um "+" só.
- Uma linha por meta: apelido, área e **uma barra de progresso**, sempre visível. A meta foco fica no topo, com um selo.
- "Concluídas" e "Pausadas" ficam no fim, fechadas.
- **Detalhe da meta:**
  - foto, frase e barra;
  - os hábitos da semana em 7 bolinhas;
  - as tarefas;
  - os "Murais desta meta".
  - Um menu "…" com **Editar, Pausar, Concluir e Apagar**. Isto conserta o beco sem saída.

### Criar meta: 3 telas, mais 1 opcional

1. **O sonho.** Campo de texto com sugestões em chips (um toque).
   - **A área é detectada pelas palavras.** A biblioteca já tem as palavras-chave por receita.
   - Aparece "Área: Carreira · trocar". Sai a tela só de área.
2. **O plano.** O prazo (90 dias ou 1 ano) em cima e as sugestões de passos para marcar, das decisões 50 e 51.
   - Cada hábito com **"Quando?"** de um toque (P4, item 2).
   - O "+ Escrever o meu" fica.
3. **(Opcional) O que pode atrapalhar?** Chips e um plano B sugerido (P4, item 3). Tem "Pular".
4. **Pronto.** Salva e **gera um mural sozinho** com a meta, mostrado numa animação curta, com "Ver mural".
   - **Sai** a folha "Gerar murais com esta meta?", com as 3 escolhas.
   - **Sai** o campo "Apelido" da criação: o app sugere um, que pode ser editado depois em "…".

### Murais

- Título, **"+"** (gerar) e **grade de 2 colunas**, com os novos primeiro.
- **Filtro:** "Todos", "Favoritos" e um botão "Área ▾", que abre a lista das 12. Saem os 13 chips em rolagem.
  - "Misturados" vira uma opção dentro de "Área ▾".
- **Toque num mural:** abre em tela cheia, e deslizar passa para o próximo (é o carrossel de hoje).
  - Embaixo, 3 ícones: coração, editar, compartilhar.
  - **Saem** o alternar carrossel/grade e o "1 de N".
- **Gerar (folha):** uma tela só.
  - Em cima, "Meu ano"; depois, os chips de área; e o botão "Gerar".
  - Quantidade e formato ficam num "Mais opções", fechado. O padrão é Automático com 3 murais.
- **Editar mural:**
  - a grade de fotos (toque troca a foto);
  - Título e Frase;
  - **um menu "…"** com Formato, Trocar a ordem, Trocar todas, Ver na tela de bloqueio e Excluir;
  - um "Pronto" só.
  - **Sai** o favorito duplicado.
- A linha "Tela de bloqueio ativa" sai da aba e vai para Você, mais o cartão único do Hoje.

### Você: 4 grupos, em listas simples

1. **Plano:** assinatura e restaurar.
2. **Tela de bloqueio e widgets:** o **estado real**, o guia (a única entrada) e o widget com instrução.
3. **Lembretes e revisão:** **hora editável**, quantos por dia e o dia da revisão.
4. **Fotos:** Suas fotos, o álbum ligado, "Só as minhas fotos" e "Incluir imagens de fé".

No rodapé: Privacidade e Créditos das imagens.

**Suas fotos:** **um aviso por vez**, o mais importante. "Como escolher suas imagens" fica só aqui e no guia.

### O que sai ou fica escondido

| Sai da tela principal | Para onde vai |
|---|---|
| "Esta semana" (seção e cartões) | Dentro de cada meta, e um cartão de domingo no Hoje |
| "Planejar algo novo", "Criar uma meta" | Só o "+" de Metas e o vazio inicial |
| Folha "Gerar murais com esta meta?" | O mural é gerado sozinho ao salvar |
| Tela de escolha de área na meta | Área detectada, com "trocar" |
| Alternar carrossel/grade, "1 de N" | Grade, mais tela cheia com deslizar |
| 13 chips de filtro | "Todos", "Favoritos" e "Área ▾" |
| Quantidade e formato ao gerar | "Mais opções" |
| 8 controles do editor | Menu "…" |
| Linha da tela de bloqueio em Murais | Você, mais um cartão único |
| Guia de fotos que abre sozinho | Um cartão de uma linha no Murais, uma vez |

## 5. Prioridade

### Fazer já (rodada 8)
1. **Editar, pausar, concluir e apagar meta** no "…" do detalhe. Hoje é um beco sem saída.
2. **Aba Hoje:** mural do dia, passos com um toque, desfazer e "dia completo"; no máximo 1 cartão de contexto.
3. **Metas em lista com uma barra por meta**, sem seções duplicadas.
4. **Criar meta em 3 telas:** área detectada, plano com sugestões e **"Quando?"**, mural gerado sozinho.
5. **Murais:** grade, filtro "Área ▾", gerar em uma tela com "Mais opções", editor com "…".
6. **Você:** estado real da tela de bloqueio e hora dos lembretes editável.
7. **Sequência por semana** no lugar de "dias seguidos" (P4, item 6).
8. **Cortar as entradas duplicadas:** guia de fotos (4 → 2), tela de bloqueio (3 → 2), gerar (5 → 2: "+" de Murais e detalhe da meta).

### Depois (1.0.x ou 1.1)
- "O que pode atrapalhar?", com o plano B (P4, item 3).
- Marcar pelo widget, sem abrir o app (widget interativo do iOS).
- Lembrete que se afasta depois de cerca de 8 semanas no ritmo.
- Cartões de recomeço (foco do mês, aniversário, "recomeçar na segunda").
- Compartilhar o progresso com quem ela escolher.
- Revisão semanal curta também no grátis. **É decisão de negócio da Vanessa e do Gerente.**
- Arrastar para reordenar as fotos do mural.

**Não copiar:**
- nome, ícone, texto ou visual de nenhum app citado;
- moedas, loja e bichinho virtual (o jogo engolindo o hábito);
- tela de assinatura sem saída;
- notificação de marketing.

O gesto de segurar já está no onboarding do Lumea (decisão 49). Usar no marcar do dia a dia só se o Gerente quiser; a proposta acima usa um toque.

## Dúvidas, cada uma com a minha escolha provisória

1. **4 abas contra a decisão 38 (Metas primeiro):** a aba Hoje leva as ações do dia, que ela quis em primeiro lugar, e soma o mural. *Escolha provisória: Hoje · Metas · Murais · Você, mostrada a ela no resumo visual antes de programar.*
2. **Área detectada pelas palavras pode errar:** o "trocar" fica visível. Quando a palavra não decide, o app mostra os 3 chips mais prováveis. *Escolha provisória: assim.*
3. **Mural gerado sozinho ao salvar a meta** tira uma escolha da pessoa. No grátis (1 mural), precisa da resposta à pergunta aberta da decisão 50. *Escolha provisória: no grátis, troca o mural que existe e avisa.*

## Fontes (todas lidas em 21/12/2026)

- **Strides:**
  - [App Store](https://apps.apple.com/us/app/strides-habit-tracker/id672401817)
  - [site oficial](https://www.stridesapp.com/)
- **Griply:**
  - [App Store](https://apps.apple.com/us/app/goals-oriented-tracker-griply/id1556692747)
  - [site oficial](https://www.griply.app/)
- **Lifetick:**
  - [App Store](https://apps.apple.com/us/app/lifetick-smart-goal-setting/id6474611318)
  - [site oficial](http://lifetick.com/)
- **Streaks:**
  - [App Store](https://apps.apple.com/us/app/streaks/id963034692)
  - [Headway](https://makeheadway.com/blog/streaks-app-review/)
  - [Common Sense](https://www.commonsensemedia.org/app-reviews/streaks)
- **Habitify:**
  - [App Store](https://apps.apple.com/us/app/habitify-habit-tracker/id1111447047)
  - [TechRadar](https://www.techradar.com/computing/websites-apps/habitify)
- **Atoms:**
  - [App Store](https://apps.apple.com/us/app/atoms-from-atomic-habits/id6474421906)
  - [site oficial](https://atoms.jamesclear.com)
- **Fabulous:**
  - [App Store](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637303)
  - [ChoosingTherapy](https://www.choosingtherapy.com/fabulous-app-review/)
- **Finch:**
  - [App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)
  - [Slate](https://slate.com/technology/2026/09/finch-app-self-care-wellness-review.html)
- **Structured:**
  - [App Store](https://apps.apple.com/us/app/structured-daily-planner/id1499198946)
  - [site oficial](https://structured.app/)
  - [central de ajuda](https://help.structured.app/en/articles/380546)
- **Vision board:**
  - [Perfectly Happy](https://apps.apple.com/us/app/vision-board-perfectly-happy/id1486165358)
  - [Goal Tracker](https://apps.apple.com/us/app/vision-board-goal-tracker/id1668760976)
  - [Vision Board ++](https://apps.apple.com/us/app/vision-board-app/id1609921022)
  - [Vision Board 2027](https://apps.apple.com/us/app/vision-board-2027/id1155742410)
  - [Visuapp](https://apps.apple.com/us/app/visuapp-vision-board/id1317811945)
- **Lumea:**
  - telas em `App/Lumea/Screens/` (Goals, GoalSections, TodayPlan, NewGoal, Murais, BoardOpen, GenerateBoards, BoardEdit, You, UserPhotos, guias);
  - `docs/onboarding/REFERENCIA_FLUXO.md`.
