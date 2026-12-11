# Estrutura do app: as 4 abas e como elas conversam

Data: 10/12/2026. Ideia da Vanessa, compilada aqui. Ela vai mandar mais ideias, e este arquivo cresce com elas.

**Marcas usadas no texto:**
- **[Vanessa]:** decisão ou ideia dela.
- **[proposta]:** sugestão minha, que espera o "sim" dela.
- **[verificar no aparelho]:** só o iPhone confirma.

## Em uma linha

**As metas alimentam o mural, o mural alimenta a tela do celular, e cada imagem que aparece convida para uma visualização.** É um ciclo só:

```
Metas  ──►  Vision Board  ──►  Tela de bloqueio / tela inicial  ──►  Notificação  ──►  Visualização
  ▲                                (imagens + afirmações trocando)                            │
  └──────────────────────────── revisão das metas ◄──────────────────────────────────────────┘
```

## As 4 abas

| Aba | O que faz | Origem |
|---|---|---|
| **Vision Board** | Murais por meta, montados pela IA a partir das metas; a pessoa escolhe, edita e cria novos | [Vanessa] |
| **Metas** | Planejamento: sonhos, metas com prazo, plano de ação diário e semanal, revisões | [Vanessa] |
| **Visualizações** | Visualizações guiadas em áudio ligadas às metas e aos murais | [Vanessa] |
| **Perfil** | Ajustes, assinatura, idioma, nível espiritual, notificações, privacidade, créditos das fotos | [Vanessa] |

**[Vanessa] Abas da 1.0 (decisões 37 e 38, 11/12/2026):** Metas · Murais · Ouvir · Você. O app abre em Metas, com as ações de hoje, a revisão da semana e as metas. Murais tem o mural do dia e os outros murais. O texto abaixo é o plano antigo.

**[proposta, antiga] Ordem das abas:** Vision Board · Metas · Visualizações · Perfil. O mural é o que a pessoa quer ver ao abrir, e a aba Metas abre direto em **"Hoje"**, com as ações do dia.

---

## Aba Metas: o planejamento

### Três níveis, e não mais [proposta]

Mais níveis que isso confunde. A regra da skill é que, se a regra é difícil de entender, o desenho está complexo demais.

| Nível | O que é | Exemplo | Prazo |
|---|---|---|---|
| **1. Sonho** (longo prazo) | Quem a pessoa quer ser ou ter. Sem número | "Ter um corpo saudável e cheio de energia" | 3 a 5 anos, ou sem prazo |
| **2. Meta** (curto prazo ou anual) | O resultado medível que aproxima do sonho | "Emagrecer 10 kg até dez/2027" | 90 dias **ou** 1 ano (a pessoa escolhe) |
| **3. Plano de ação** | O que a pessoa faz. Dois tipos: **hábito** (repete) e **tarefa** (uma vez) | Hábito: "treinar 3x por semana" · Tarefa: "marcar nutricionista" | Diário / semanal / data |

**Como os níveis se ligam:**
- Cada sonho pertence a uma **área da vida**: Saúde e corpo, Finanças, Carreira, Amor, Família, Espiritualidade, Casa, Viagens, Desenvolvimento pessoal ou Lazer.
- Uma meta anual pode ganhar **marcos** ("-3 kg até março"). Os marcos são opcionais e aparecem só se a pessoa quiser.
- Meta com número (kg, R$, livros) tem **registro de progresso**: a pessoa anota o valor de vez em quando e vê a linha subir.
- Meta sem número avança pelas ações cumpridas.

### "Hoje": a tela que a pessoa mais abre

- Mostra as ações do dia, com um toque para concluir. Concluir dá uma pequena comemoração.
- **Sem culpa:** nada de "você falhou 5 vezes". Hábito perdido some do dia sem cobrança. Isso segue a regra de tom da skill.
- Mostra a semana em pontinhos, para ver o ritmo.

### A IA ajuda a montar o plano [proposta]

- A pessoa escreve a meta do jeito que sair, por exemplo "quero emagrecer".
- A IA devolve uma proposta pronta:
  - a meta com número e prazo;
  - 2 ou 3 hábitos;
  - 1 ou 2 tarefas;
  - os marcos.
- **A pessoa edita tudo antes de salvar.** Não é um chat; é um botão "transformar em plano".

### Revisão das metas

| Revisão | Quando | Leva | O que pergunta |
|---|---|---|---|
| **Semanal** | Domingo (horário escolhido) | 3 a 5 min | O que deu certo · o que travou · o que muda na próxima semana |
| **Mensal** | Dia 1 | 5 a 10 min | Progresso de cada meta · manter, ajustar ou pausar |
| **Trimestral** | A cada 90 dias | 10 min | Metas de 90 dias: concluir, renovar ou trocar |
| **Anual** | Dezembro/janeiro | 15 a 20 min | Fechar o ano, celebrar, definir o próximo. É o pico de busca por "vision board", e o momento do marketing |

- Em cada revisão, a pessoa pode **ajustar** a meta (prazo, número), **pausar** sem perder nada ou **concluir**, com celebração e a meta indo para "Conquistas".
- **[proposta]** A IA lê as respostas da revisão e sugere um ajuste ("treinar 3x está pesado; que tal 2x?"). Na 1.0, isso fica só na revisão semanal. A versão completa vai para a 1.1 (PROXIMAS_VERSOES.md).

---

## Aba Vision Board: os murais

### A IA organiza as imagens por meta [Vanessa]

- Cada meta abre um **grupo de imagens** com subtemas.
- **A IA não desenha as imagens: ela escolhe.** Ela lê a meta, decide a área e os subtemas e busca as fotos:
  - no nosso pacote próprio;
  - no banco de imagens (decisão 11, IMAGENS_LICENCAS.md).
- Custa centavos, porque é só texto, e cumpre a regra de "IA só para visualizações e textos".

| Área | Subtemas de imagem (exemplos) |
|---|---|
| Saúde e corpo | Alimentação saudável · atividade física · corpo em forma · descanso e sono · bem-estar |
| Finanças | Casa própria · viagem · investimentos · liberdade · negócio próprio |
| Carreira | Escritório dos sonhos · palco/palestra · diploma · equipe |
| Amor e família | Casal · casamento · filhos · família reunida |
| **Espiritualidade** | Meditação · yoga · natureza e silêncio · **oração** · **fé cristã** (Jesus, Bíblia, igreja) · gratidão |

**Fé de acordo com a pessoa [Vanessa]:**
- No onboarding, a pessoa escolhe o nível espiritual (neutro / espiritual universal / cristão, como no guia de visualizações).
- O app usa essa escolha para os subtemas de espiritualidade. Quem escolhe "cristão" vê oração, Jesus e Bíblia. Quem escolhe "neutro" vê meditação e natureza.
- A pessoa pode trocar no Perfil.

**[proposta] "Corpo ideal" com cuidado:**
- corpos diversos e reais;
- nada de "antes e depois";
- foco em energia e saúde.

Isso evita o tom de culpa e a crítica de "imagem corporal" que um app de bem-estar recebe nas avaliações. As fotos de banco com pessoas não têm autorização de modelo garantida, então ficam dentro do app, nunca em loja ou anúncio.

### Como funciona a pré-seleção de imagens (confirmado pela Vanessa em 10/12)

Vanessa: "quero que o sistema já pré-selecione as imagens que têm relação [...] tipo físico, espiritual, família, para a pessoa selecionar ali dentro dessa seleção".

Sim, é possível. Funciona em três camadas:

1. **Coleções curadas por nós, uma vez.** Para cada área e subtema (por exemplo, Saúde e corpo › Alimentação saudável), montamos uma **coleção no Unsplash** com de 30 a 60 fotos escolhidas a dedo.
   - O app busca as fotos dessas coleções pela API, com o crédito do fotógrafo, o que cumpre a regra deles.
   - A IA ajuda a pré-filtrar as fotos pelas palavras-chave, e uma pessoa aprova.
   - **Tamanho do trabalho:** cerca de 40 subtemas × 40 fotos ≈ 1.600 fotos revisadas. É trabalho de curadoria, não de código.
2. **Pacote próprio embutido** (60 a 120 imagens), para o 1º minuto, para usar sem internet e para o widget antes do primeiro mural. Ver IMAGENS_LICENCAS.md.
3. **Busca livre**, para quem quer algo que não está na pré-seleção ("cachorro golden", "Paris").

Na tela de escolha, a pessoa vê primeiro **as categorias das metas dela**, e cada categoria abre os subtemas. Também há as fotos dela, do rolo da câmera.

**Fé:** a coleção de Espiritualidade se abre conforme a linguagem escolhida no onboarding. Quem escolheu "cristão" vê primeiro oração, Bíblia, igreja e Jesus. Ainda é preciso conferir se o Unsplash tem fotos boas e variadas de temas cristãos [verificar]. Se faltar, o pacote próprio cobre.

### Murais prontos e murais novos

- **Pronto pela IA [Vanessa]:** depois do onboarding, a IA monta **2 ou 3 murais sugeridos** a partir das metas. Cada um tem layout, fotos e afirmações. A pessoa escolhe um e ajusta. Como a IA faz isso:
  1. lê o que a pessoa escreveu ("emagrecer 10 kg, ter energia para brincar com meus filhos");
  2. escolhe as áreas e os subtemas (Saúde e corpo › treino, alimentação; Família › brincar com os filhos);
  3. pega as fotos dessas coleções que combinam com as palavras dela;
  4. escreve de 3 a 5 afirmações ("Meu corpo fica mais forte e leve a cada dia");
  5. encaixa tudo num modelo de layout.

  A IA só escreve texto e escolhe imagens. Por isso o custo é de centavos por pessoa, e a regra de "IA não gera imagem" (decisão 11) é cumprida.
- **Novo pela pessoa [Vanessa]:** criar do zero, escolhendo a meta, o grupo de imagens, as próprias fotos e as frases.
- **[proposta]** 1 mural por meta, mais 1 mural geral "Meu ano". No plano grátis, 1 mural (PESQUISA_MERCADO.md §10).

### Afirmações [Vanessa]

- Cada mural tem afirmações ligadas à meta. A IA escreve a partir da meta, em primeira pessoa e no presente; a pessoa edita.
- Exemplo: "Meu corpo fica mais forte a cada treino."
- Há também uma biblioteca fixa por área.

---

## A tela do celular: imagens e afirmações trocando [Vanessa]

Este é o objetivo desde o início. **O que o iPhone deixa e o que não deixa:**

| Onde | O que dá para fazer | Limite |
|---|---|---|
| **Tela de bloqueio: papel de parede** | Usar o **Photo Shuffle** num **álbum** do app. O iPhone troca a foto sozinho ao tocar, ao bloquear, de hora em hora ou por dia. Escolher um álbum existe desde o iOS 17.1. **O app gera as imagens já com a afirmação escrita**, e coloca no álbum "Vision Board" | **O app não troca o papel de parede sozinho: a Apple não deixa.** A pessoa configura uma vez, com o nosso guia animado. Fotos novas entrarem no shuffle sozinhas **não é garantido**: relatos dizem que algumas ficam de fora [verificar no aparelho] |
| **Tela de bloqueio: widget** | Afirmação que troca ao longo do dia, com o ícone da área e o progresso da meta | O iPhone desenha esses widgets **sem cor**, desbotados, então **foto não funciona ali**. É lugar de frase |
| **Tela inicial: widget** | **Imagens do mural trocando**, com a afirmação por cima, em cores, nos tamanhos pequeno, médio e grande. O app controla a troca | O iPhone decide a frequência exata de atualização |
| **StandBy** (celular carregando, deitado) | O mesmo widget da tela inicial, em tela cheia | — |

O caminho para "imagens oscilando com afirmações na tela de bloqueio" é **Photo Shuffle com imagens compostas (foto + frase)**. Isso também resolve a licença das fotos de banco: a imagem composta é obra nova, e não a foto isolada (IMAGENS_LICENCAS.md §4).

Fontes:
- [Photo Shuffle por álbum, iOS 17.1 (MacRumors)](https://www.macrumors.com/how-to/iphone-lock-screen-shuffle-between-photos-album/);
- [relatos de fotos que não entram](https://forums.macrumors.com/threads/lock-screen-photo-shuffle-problem.2468827) e [limite de fotos por álbum (Apple Community)](https://discussions.apple.com/thread/256228476);
- [widgets da tela de bloqueio em modo sem cor (Apple)](https://developer.apple.com/documentation/widgetkit/widgetrenderingmode).

---

## Notificações que levam à visualização [Vanessa]

- Exemplo: *"Uma nova imagem do seu mural de Saúde está na sua tela. Quer ativar com uma visualização de 7 minutos?"*
- A notificação traz a imagem; um toque abre a visualização daquela área.
- **[proposta]** A pessoa escolhe quantas por dia (0 a 3) e o horário. São IDs fixos, sem repetir, sem série.
- O pedido de permissão vem depois de uma prévia que explica para quê, com o botão "Continuar" (regras da Apple).
- **[proposta]** Os "Vision Moments" da pesquisa viram isto: imagem + afirmação + **próxima ação do dia** + convite para a visualização.

## Aba Visualizações [Vanessa]

- A lista é organizada **pelas metas da pessoa**: Saúde e corpo, Finanças, Espiritualidade...
- No topo fica "Para a sua meta de hoje".
- **Com a biblioteca fixa** (8 a 12 faixas por área), a ligação com a meta é pela **área**: a meta "emagrecer 10 kg" leva à visualização de Saúde e corpo.
- **Com a personalizada** (opção 1B do áudio), a visualização usa o texto da meta e as imagens do mural da própria pessoa.
- **Decidido (decisão 17):** na 1.0, a ligação é feita pela montagem de blocos. A visualização junta as cenas da área da meta, a linguagem de fé da pessoa e as afirmações dela, inclusive as gravadas na própria voz. A personalizada por IA ficou para o futuro.
- O player é simples:
  - tocar e pausar;
  - temporizador para dormir;
  - toca com a tela bloqueada;
  - mostra as imagens do mural da área durante a faixa.

---

## O onboarding passa a montar tudo [proposta]

Este rascunho junta a pesquisa de onboarding com a ideia de hoje. **Ele não é o esboço:** os esboços das telas vêm na etapa 3, com A/B/C.

1. Promessa (uma frase, a frase-essência).
2. Nome.
3. **Áreas da vida** que a pessoa quer mudar este ano (tocar, até 3).
4. Para cada área: **o sonho**, em texto livre, com exemplos para tocar.
5. **Meta e prazo**: 90 dias ou o ano.
6. **Nível espiritual / fé**, com "Prefiro não responder".
7. **Consentimento de IA**: "para montar seu plano e seu mural, suas respostas vão para nossa IA". Regra da Apple 5.1.2(i).
8. "Eu ouvi": a frase dela de volta.
9. **O plano montado**: a meta com 2 hábitos e 1 tarefa, editável.
10. **Os 2 ou 3 murais sugeridos**: ela escolhe um.
11. **Primeira afirmação + visualização curta de 3 minutos**: entrega algo pessoal antes de cobrar.
12. **Levar para a tela**: guia animado do Photo Shuffle + widget + notificações, com o botão "Continuar".
13. Paywall honesto: anual com 7 dias grátis, linha do tempo do teste, valor cobrado em destaque e "continuar grátis".

São cerca de 13 a 15 telas. Na pesquisa, quem cobra mais tarde entrega algo pessoal antes, e aqui a pessoa sai com **plano + mural + afirmação + visualização**.

## Perguntas que ficam para a Vanessa

1. **Ordem das abas.**
   - A) Vision Board, Metas, Visualizações, Perfil.
   - B) Metas primeiro.
   - Recomendo **A**.
2. **Níveis do planejamento.**
   - A) Sonho → Meta → Plano de ação (hábito/tarefa).
   - B) Mais níveis (anual → trimestral → mensal → semanal).
   - Recomendo **A**, com marcos opcionais dentro da meta.
3. **Visualização personalizada.** Com a ideia de visualização ligada à meta, ela ganha peso. Entra na 1.0? Esta é a pergunta 1 do áudio, ainda em aberto.
