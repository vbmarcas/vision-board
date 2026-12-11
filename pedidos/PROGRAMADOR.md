# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026. Novo agora: **rodada 3 liberada: as telas**. Os esboços foram aprovados (decisão 32), a IA entra na 1.0 (decisão 33) e o prazo é dezembro (decisão 31).

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 33 (as mais novas mandam);
  - `docs/ESTRUTURA_DO_APP.md` e `docs/PRODUTO_OBJETIVO_E_MECANICA.md`;
  - `docs/IA_CONTRATO.md`, o contrato com o servidor da IA, que **outro programador** constrói em paralelo;
  - `docs/PERMISSOES_IOS.md`, `docs/copy/TEXTOS_ACESSOS.md` e `docs/copy/FRASE_ESSENCIA.md` (opção A);
  - a skill: `C:\Users\vanes\.claude\skills\app-do-zero\references\desenvolvimento.md`, `ios-nativo-mac.md` e `design.md`.
- **Onde se programa (muda a partir de agora):**
  - O código é escrito aqui, no Windows.
  - Quem compila é um **Mac emprestado do GitHub**. Ele monta o app, abre no simulador e tira fotos das telas.
  - O Mac do namorado da Vanessa só entra no fim, se for preciso.
  - O `LumeaCore` continua testado no Windows pelo atalho `ferramentas\swift.ps1`, como antes.

Dono: "eu já aprovei, já verifiquei aqui e aprovo as telas. Então, já pode ir para o próximo passo com o que a gente conversou da IA" (11/12/2026).

## Feito antes (não refazer)

Rodadas 1, 2 e 2b: `LumeaCore` com 105 testes, revisados e no GitHub (main). A verificação do Core roda num Linux do GitHub (`core-tests.yml`).
- **Não volte esse arquivo para Mac:** o Gerente mudou para Linux porque o Mac grátis não foi alocado.

## Como usar o Mac do GitHub (regra nova)

- Continue fazendo commit na `main` local, mas **não faça push na main**.
- Para compilar no Mac, envie para o ramo remoto `app`: `git push origin HEAD:app --force-with-lease`.
- O workflow do item 10 roda a cada push nesse ramo. Leia o resultado com `gh run list --branch app` e `gh run view <id> --log-failed`, e baixe as fotos com `gh run download <id>`.
- **Teto: 8 execuções de Mac nesta rodada.** Cada minuto de Mac gasta 10 dos minutos grátis, e sobram uns 200 minutos de Mac no mês.
  - Junte mudanças antes de enviar.
  - Antes de enviar, confira no Windows o que der: o Core, a sintaxe e a lista de arquivos do `project.yml`.
  - Na 8ª execução, pare e relate.

## Rodada 3 · Telas

### Item 9 · Projeto do app, gerado por script

- **`App/project.yml` (XcodeGen).** O `.xcodeproj` é gerado e não vai para o git (já está no `.gitignore`).
- **Alvos:**
  - `Lumea`: app de iPhone, iOS 17;
  - `LumeaWidget`: extensão de widget, só o esqueleto nesta rodada;
  - `LumeaUITests`: tira as fotos.
- O `LumeaCore` entra como pacote local.
- **Configurações:** Debug, Personal e Release, cada uma com seu `.xcconfig` (skill `ios-nativo-mac.md`).
  - Identificador provisório `com.vbmarcas.lumea`, num `.xcconfig` só, marcado PROVISÓRIO.
  - App Group `group.com.vbmarcas.lumea`.
- **Sem assinatura nesta rodada:** só simulador, com `CODE_SIGNING_ALLOWED=NO`.
- **Primeiro passo, antes de qualquer tela:** um app mínimo que abre e mostra o nome, compilado verde no Mac do GitHub. Assim o resto não é escrito no escuro.

### Item 10 · Workflow `app-mac.yml`

- Roda no push do ramo `app` e à mão. Use `macos-15` (ou a mais nova disponível). Limite de 25 minutos, cancelando a execução anterior.
- Passos:
  1. instala o XcodeGen;
  2. gera o projeto;
  3. compila para o simulador;
  4. roda os testes do Core no Mac;
  5. roda `LumeaUITests`.
- `LumeaUITests` abre **cada tela da rodada** com dados de demonstração, por um argumento de abertura (sem tocar a tela inteira), e salva uma foto por tela:
  - em PT-BR e em EN;
  - num iPhone de 6,1" e num iPhone pequeno (SE ou o menor disponível).
- As fotos sobem como artefato `telas`, com nomes `NN-nome-idioma-aparelho.png`.
- Use cache do que der, para gastar menos minutos. Nenhum segredo.

### Item 11 · Base visual, igual aos esboços

- **Medidas:** as cores, fontes, tamanhos e espaçamentos estão no gerador dos esboços, `docs/esbocos/gerador_esbocos.py`. Leia as medidas de lá.
- **Cores:**

  | Uso | Cor |
  |---|---|
  | Fundo | #F4F5F0 |
  | Texto | #1F2A22 |
  | Texto secundário | #56625A |
  | Destaque | #3D5C45 |
  | Linhas | #E1E5DD |

- **Fontes:** Montserrat e Playfair Display. São de licença OFL: inclua os arquivos e a licença no app.
- **Componentes:** botão, chip, linha com marcação, cartão, colagem do mural (4, 6 e 9 fotos) e a barra de abas Hoje · Metas · Murais · Ouvir · Você.
- **Sem "cara de IA":** siga `docs/DESIGN_PRINCIPIOS.md`.
- **Textos:** em String Catalog, sempre em PT-BR e EN.

### Item 12 · As telas dos esboços aprovados

Construa cada tela **igual ao esboço** (`docs/esbocos/Tela1Onboarding.png` a `Tela7Voce.png`):

| Quadro | Telas |
|---|---|
| Onboarding 1 | Boas-vindas · Áreas · Sonho · Plano montado (com a linha de consentimento da IA) · Primeiro mural |
| Onboarding 2 | Primeira afirmação · Acesso às Fotos · Lembrete · Assinatura (linha do tempo do teste, Anual e Mensal, "Continuar com o grátis") |
| Hoje | Hoje · Mural aberto (Baixar, Enviar, Fixar, Editar) |
| Metas | Lista com o foco · Detalhe da meta com o plano · Folha "Gerar murais com esta meta?" |
| Murais | Grade com GERAR NOVOS · Passo a passo da tela de bloqueio |
| Ouvir | Ouvir · Player (3, 7 e 12 min, com a linha do obstáculo) |
| Você | Você · Widgets na tela inicial · Tela de bloqueio |

Regras:
- **Dados:** guardados no aparelho com SwiftData. A sincronização pelo iCloud fica atrás de uma chave desligada, porque precisa de assinatura (rodada 4).
- **Regras do app:** vêm do `LumeaCore`. O Hoje usa o `DailyBoardEngine`, os limites usam `Entitlements`, a folha usa `NewGoalBoardsPlanner` e o Ouvir usa o montador de blocos.
- **Áudios:** ainda não existem. O player mostra a sequência e o tempo, sem som, com a marca "áudio provisório".
- **Fotos dos murais:**
  - o pacote de imagens ainda não existe;
  - use imagens de demonstração **geradas no próprio código** (gradientes, como nos esboços);
  - nunca use fotos baixadas da internet.
- **Pré-permissões:** use os textos de `TEXTOS_ACESSOS.md`, com "Continuar" e "Agora não". Nesta rodada, nenhuma permissão real é pedida (rodada 4).
- **Assinatura:** só a tela, com preços de exemplo (decisão 29). A compra de verdade é da rodada 4.

### Item 13 · IA do lado do app (contrato em `docs/IA_CONTRATO.md`)

- **Interface única do cliente da IA**, com duas versões:
  - **falsa:** respostas de exemplo do contrato, usada nos testes e nas fotos;
  - **real:** endereço lido do `.xcconfig`. Endereço vazio = plano B.
- **Plano B no `LumeaCore`, testado no Windows:**
  - planos por modelo de cada área;
  - uma biblioteca de afirmações PROVISÓRIA, com 5 por área em PT-BR e EN (o Redator escreve as 30 depois);
  - murais pelo `BoardAssembler`, a partir dos subtemas do contrato.
- **Tratamento dos códigos de erro** conforme a tabela do contrato.
- **Consentimento:**
  - a linha do onboarding (tela 4) liga a IA;
  - um interruptor em Você desliga;
  - sem consentimento, só o plano B.
- **Cabeçalhos:** `X-Lumea-Instalacao` é UUID aleatório guardado no aparelho. Atestado e assinatura ficam vazios nesta rodada (rodada 4).

### Prova e relato da rodada 3

- `swift test` do Core no Windows, com o resumo colado.
- O link da última execução verde do `app-mac.yml` e a lista das fotos geradas.
- **Lado a lado com o esboço**, para 3 telas: Boas-vindas, Hoje e Assinatura. Junte a foto e o esboço numa imagem só em `docs/esbocos/comparacao/` e diga o que ficou diferente.
- Commits pequenos em português na `main` local. Push **só** em `origin HEAD:app`.
- Lista "só no aparelho".
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X", com as dúvidas.

## Teto desta rodada

Itens 9 a 13, no máximo 8 execuções de Mac, e parar.

## Próxima rodada (não fazer agora)

Rodada 4:
- widget de verdade;
- álbum para o Photo Shuffle;
- notificações agendadas;
- compra (StoreKit 2);
- App Attest;
- iCloud;
- assinatura e TestFlight.

Precisa de contas e chaves da Vanessa.

## Não mexer

- `server/`: é do programador do servidor.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente. A exceção é `docs/esbocos/comparacao/`, que é sua.
- O ramo `main` remoto: só o Gerente sobe.
- `core-tests.yml`: mantenha no Linux.

## Esperando o dono

1. Contas e chaves da Apple para assinar e mandar ao TestFlight (rodada 4).

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
