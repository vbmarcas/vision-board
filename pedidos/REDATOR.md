# Pedido atual ao Redator (Lumea)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 21/12/2026, noite. Novo agora: **R21: textos dos achados do 1º teste no iPhone (rodada 7c, decisão 50).**

## Contexto

- **App:** Lumea, nome de trabalho. É um app iOS com vision board, metas e visualizações em áudio. As telas já existem e foram aprovadas.
- **Mudança da dona (decisão 36):** o app **não chama IA na hora**. Ela quer que a personalização seja criada agora, na construção. Você escreve, com o seu próprio raciocínio de IA, uma biblioteca grande e bem pensada. O motor do app (o Programador) escolhe e preenche o conteúdo a partir do que a pessoa escreve.
  - Palavras dela: "crie as personalizações sem uso de IA na hora, e sim na criação da inteligencia por tras do app".
- **Ler antes:**
  - `docs/PERSONALIZACAO.md` inteiro: formato, lacunas, quantidades e regras;
  - `DECISOES.md`, sobretudo as 17, 26, 34 e 36;
  - `docs/IA_CONTRATO.md`: as faixas das respostas e a lista de subtemas;
  - `docs/GUIA_ESTILO_VISUALIZACOES.md`: o tom;
  - `docs/copy/FRASE_ESSENCIA.md`;
  - `Core/Sources/LumeaCore/PlanB.swift`: as 5 afirmações provisórias por área. Pode reaproveitar.

## Feito antes (não refazer)

- **R14 a R17 (rodada 4):** entregues em 15/12/2026 (privacidade da cópia das fotos, roteiro ajustado, variantes das 10 áreas, roteiro em EN). Ficam guardados para a 1.1.
- **R11 a R13 (rodada 3):** entregues em 14/12/2026 (guia das fotos, roteiro-piloto e textos da 4e). Relato: `.relatos/redator-rodada3.md`. Os textos da 4e foram aprovados pela decisão 45 e o Programador os aplica na rodada 5b.
- **R7 a R10 (rodada 2):** entregues em 12/12/2026 (frase de privacidade, textos da revisão da semana, rascunho da política e do rótulo da loja).
- **R1 a R6, a biblioteca de personalização:** entregues e em uso no app (rodada 4 do Programador: 40 de 40 sonhos certos). A amostra `docs/copy/AMOSTRA_PERSONALIZACAO.md` está com a Vanessa para aprovar o tom. Se ela pedir mudança, vem num pedido novo.

## Itens (rodada 5 do Redator, 19/12/2026)

A Vanessa decidiu que a 1.0 sai **sem visualizações** (decisão 46). O app serve para metas, vision board e as fotos dela trocando na tela de bloqueio. Entram na 1.0 a importação de um álbum inteiro do iPhone e um passo a passo visual. O roteiro e as variantes ficam guardados para a 1.1. Leia a decisão 46 inteira.

### R21 · Achados do 1º teste no iPhone (`docs/copy/AJUSTES_TESTE_IPHONE.md`)

- **Ler antes:** `pedidos/PROGRAMADOR.md`, itens 62 a 69 da rodada 7c, que trazem os textos provisórios do Gerente. Revise todos e escreva os que faltam, em PT-BR e EN.
- **Tela 7 · fotos (item 65):** título, apoio que diz para que servem as fotos, os 2 caminhos (álbum inteiro e uma a uma) e a linha depois do álbum.
- **Tela 6 · já tentou (item 66):** a lista nova (Listas de tarefas · Apps de metas · Agenda ou planner · Caderno ou diário · Mural de papel · Alarmes e lembretes · Nada ainda) e os textos do 6b para planner, journal e reminders. Sem "Pinterest".
- **Tela 10 · seu plano (item 67), para cada uma das 10 áreas:**
  - "Onde você está hoje?": 3 opções curtas, do começo ao "já faço";
  - "Seu foco principal": confira se os subtemas da biblioteca servem como chips (nome curto e claro). Proponha o nome do chip para cada subtema;
  - sugestões de passos: pelo menos 8 por área, distribuídas em todo dia / toda semana / todo mês / uma vez. Devem ser concretas e factíveis (o que, quanto, quando), sem promessa de resultado nem conselho de saúde ou finanças que precise de profissional. Entram em `conteudo/biblioteca/<area>.json` no formato de `habits` e `tasks` e passam no validador;
  - títulos e apoios da tela, o "+ Adicionar um passo meu" e o aviso dos 6 passos.
- **Tela 2 · áreas (item 68):** apoio sem teto ("Escolha uma ou mais. A primeira é o seu foco agora.") e a linha de "Gerar murais" para mais de 3 áreas.
- **Entrega:** commit só dos seus arquivos (`docs/copy/AJUSTES_TESTE_IPHONE.md` e `conteudo/biblioteca/*.json`), sem push. Avise o Gerente.

### R18 · Passo a passo visual das fotos (`docs/copy/GUIA_FOTOS_VISUAL.md`)

- São 5 telas que a pessoa passa com o dedo. Cada uma tem uma ilustração, um título de até 5 palavras e uma linha de até 120 caracteres, em PT-BR e EN.
- Para cada tela, descreva também em 1 linha o que a ilustração mostra, para o Programador desenhar. Exemplo: "tela genérica de pasta com 6 imagens e o nome Vision Board".
- Os passos:
  1. **Pasta no Pinterest:** salvar as imagens que tocam você numa pasta chamada Vision Board.
  2. **Para o iPhone:** "Baixar imagem" em cada uma. Para quem já tem as imagens num arquivo .zip: abrir no app Arquivos, tocar para descompactar, selecionar todas e "Salvar imagens".
  3. **Álbum no Fotos:** criar o álbum "Vision Board" e juntar fotos suas, da família e de viagens.
  4. **No Lumea:** "Importar um álbum", escolher o Vision Board e conferir as áreas. Fotos novas no álbum entram sozinhas.
  5. **Na tela de bloqueio:** os murais trocando sozinhos. Aqui o passo leva ao guia que já existe.
- **Nunca cite site, app ou serviço que baixa pasta inteira do Pinterest**, nem diga de onde veio o .zip (decisões 44 e 46).
- Marque **[conferir]** nos nomes de botão do iPhone e do Pinterest que você não pôde ver.
- Feche com uma frase sobre usar imagens suas ou que a pessoa tem o direito de guardar para si. Pode ser a do `GUIA_FOTOS.md`.

### R19 · A 1.0 sem áudio (`docs/copy/TEXTOS_1_0_SEM_AUDIO.md`)

- Ache, no app e nos documentos, todo texto que fala de visualização, áudio, "ouvir", ritual ou voz, e proponha a troca em PT-BR e EN.
  - Fontes: `App/Lumea/Resources/Localizable.xcstrings`; os textos de onboarding, assinatura, lembrete e widget; `docs/copy/PRIVACIDADE_LOJA.md`; `docs/copy/POLITICA_PRIVACIDADE.md`.
  - Na política, tire o microfone e a gravação de voz da 1.0.
  - Monte uma tabela com onde fica, o texto atual e o texto novo.
- **Novo texto do pedido de acesso às fotos** (`NSPhotoLibraryUsageDescription` e `NSPhotoLibraryAddUsageDescription`), em PT-BR e EN. Ele precisa dizer:
  - que o app lê o álbum que a pessoa escolher para usar as fotos nos murais;
  - que o app cria o álbum "Lumea" para a tela de bloqueio;
  - que nada sai do aparelho.
- **Textos da importação**, em PT-BR e EN, curtos e sem pergunta na tela:
  - "Importar um álbum";
  - importando N de M;
  - "Álbum ligado: …";
  - "Desligar";
  - o aviso do teto de 300 fotos;
  - acesso limitado e acesso negado;
  - "Mudar área".
- **Política e rótulo da loja:** acrescente a leitura do álbum escolhido. O rótulo continua "Dados não coletados".

### R20 · Textos da loja da 1.0 (`docs/copy/LOJA_1_0.md`)

- Nome e subtítulo, de até 30 caracteres cada. Proponha 3 opções de subtítulo.
- Texto promocional de até 170 caracteres.
- Descrição completa, em PT-BR e EN, sobre a 1.0 real: metas com plano, murais que mudam todo dia, suas fotos e as do app, troca na tela de bloqueio, widget, privacidade, e assinatura com teste grátis de 7 dias.
- Palavras-chave de até 100 caracteres, sem marca de terceiros.
- Textos curtos para 6 fotos da loja.
- Regras da Apple (guideline 2.3):
  - nada de prometer resultado;
  - nada que a 1.0 não tenha, nem visualizações, nem "em breve";
  - não citar outros apps.

Ordem: R18, depois R19, depois R20. O Programador espera pelos R18 e R19.

## Como conferir


- Valide o JSON a cada arquivo, por exemplo com `python -c "import json;json.load(open(...,encoding='utf-8'))"`.
- O Programador está escrevendo um validador no Core, que confere idiomas, faixas, subtemas e lacunas. Quando ele existir, rode-o assim, de dentro da pasta `Core`: `powershell -NoProfile -ExecutionPolicy Bypass -File ..\ferramentas\swift.ps1 test`. Corrija tudo o que ele acusar.
- Só confira a forma do JSON e o texto. Código Swift não é seu.

## Entrega

- Commits pequenos em português na `main` local, só dos seus caminhos (`git commit -- conteudo/ docs/copy/`). Use `git -c user.name=Vanessa -c user.email=noreply@users.noreply.github.com commit ...`. **Não faça push.**
- O Programador trabalha na mesma pasta: nunca use `git add -A`, `git stash` ou `git checkout` de arquivos que não são seus.
- Relato curto ao Gerente no fim de R18 a R20, gravado em `C:\apps\vision-board\.relatos\redator-rodada5.md`. Diga "feito" ou "travado em X", e as dúvidas.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nada de marca, personagem, música ou texto protegido. Não copie frases de outros apps nem das vivências do guia de estilo.
- Nenhum dado pessoal no repositório.
