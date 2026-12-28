# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

> **29/12/2026: nada em aberto aqui.** As rodadas 8a, 8b, 9 e 10 foram feitas pelo Gerente (decisões 53 a 56) e já estão na `main`. O texto abaixo é o histórico: não comece nenhum item dele. Antes de mexer no app, leia as decisões 53 a 56.

Atualizado: 21/12/2026, noite. **Rodada 7c: os achados dela no 1º teste do onboarding novo no iPhone (decisão 50).** Valem a 36, a 45, a 46, a 48 e a 49.

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 44 (a 36 manda na IA; a 38, nas abas; a 41, no widget; a 43, a 44 e a 45, nas imagens) (as mais novas mandam);
  - `docs/ESTRUTURA_DO_APP.md` e `docs/PRODUTO_OBJETIVO_E_MECANICA.md`;
  - `docs/PERSONALIZACAO.md`, o motor de personalização sem IA (item 21);
  - `docs/IA_CONTRATO.md`, agora só pelo formato das respostas e pela lista de subtemas;
  - `docs/PERMISSOES_IOS.md`, `docs/copy/TEXTOS_ACESSOS.md` e `docs/copy/FRASE_ESSENCIA.md` (opção A);
  - a skill: `C:\Users\vanes\.claude\skills\app-do-zero\references\desenvolvimento.md`, `ios-nativo-mac.md` e `design.md`.
- **Onde se programa (muda a partir de agora):**
  - O código é escrito aqui, no Windows.
  - Quem compila é um **Mac emprestado do GitHub**. Ele monta o app, abre no simulador e tira fotos das telas.
  - O Mac do namorado da Vanessa só entra no fim, se for preciso.
  - O `LumeaCore` continua testado no Windows pelo atalho `ferramentas\swift.ps1`, como antes.

Dono: "eu já aprovei, já verifiquei aqui e aprovo as telas. Então, já pode ir para o próximo passo com o que a gente conversou da IA" (11/12/2026).

## Feito antes (não refazer)

- **Rodada 5b (itens 37 a 39): revisada pelo Gerente em 15/12/2026** (1 execução de Mac, verde 49497434096; 208 testes; commit `f1d7698`, na main remota). Relato: `.relatos/programador-rodada5b.md`. Respostas: sim, ponha `App/Lumea/Resources/Imagens/**` nos caminhos do `core-tests.yml`; e "Executar Imediatamente" com maiúsculas entra na 5c.
- **Rodada 5a (itens 34 a 36): revisada pelo Gerente em 14/12/2026** (1 execução de Mac, verde 49253594544; 202 testes; commit `efb3111`, na main remota). Relato: `.relatos/programador-rodada5a.md`. Resposta à pergunta do relato: sim, os textos da 4e (R13, `docs/copy/TEXTOS_4E.md`) e o rótulo cortado no iPhone SE vão juntos numa só execução na próxima rodada, depois de a Vanessa olhar as telas. "Usar nos murais" (texto do Redator) fica.
- Rodadas 1, 2 e 2b: `LumeaCore`, revisado e no GitHub (main). A verificação do Core roda num Linux do GitHub (`core-tests.yml`). **Não volte esse arquivo para Mac.**
- **Rodada 4f (itens 32 e 33): revisada pelo Gerente em 12/12/2026** (1 execução de Mac, verde 48981150453; 187 testes; commit `0a4b872`). Relato: `.relatos/programador-rodada4f.md`. Resposta à dúvida: as imagens do mural seguem à mostra (os widgets da tela de bloqueio não têm imagem; as da tela inicial só aparecem desbloqueado ou no modo de espera), salvo pedido da Vanessa.
- **Rodada 4e (itens 29 a 31): revisada pelo Gerente em 12/12/2026; respostas ao relato no item 32** (1 execução de Mac, verde 48937274177; 187 testes; commit `0ebc708`). Relato: `.relatos/programador-rodada4e.md`.
- **Rodada 4d (itens 27 e 28): revisada pelo Gerente em 12/12/2026** (1 execução de Mac, verde 48934651034, com a montagem para iPhone de verdade; commit `71e81b7`). Guia: `App/INSTALAR_NO_IPHONE.md`. Falta só o relato curto em `.relatos/programador-rodada4d.md`.
- **Rodada 4c (item 26): revisada pelo Gerente em 11/12/2026** (2 execuções de Mac, última verde 48767830341, commit `ccf4912`). Relato: `.relatos/programador-rodada4c.md`. As duas dúvidas do relato estão respondidas no item 28.
- **Rodada 4b (itens 23 a 25): revisada pelo Gerente em 11/12/2026** (4 execuções de Mac, última verde 48759579795, commit `29045e2`). Relato: `.relatos/programador-rodada4b.md`. A aba Murais e a revisão da semana ficam; a 4c só muda o que vai em cada aba.
- **Rodada 4 (itens 14 a 19, 21 e 22): revisada pelo Gerente em 11/12/2026.** Ele rodou os 172 testes do Core no Windows, conferiu a execução verde 48735886820 e as fotos, e subiu tudo na `main` remota (até `8e73335`). Relato: `.relatos/programador-rodada4.md`.
- **Rodada 3 (itens 9 a 13): revisada e aprovada pelo Gerente em 11/12/2026.** O Gerente rodou os 123 testes do Core no Windows, conferiu a execução verde 48722491466 e as comparações, e subiu tudo na `main` remota junto com o servidor (commit `5089cc3`).

## Como usar o Mac do GitHub (regra nova)

- Continue fazendo commit na `main` local, mas **não faça push na main**.
- Para compilar no Mac, envie para o ramo remoto `app`: `git push origin HEAD:app --force-with-lease`.
- O workflow do item 10 roda a cada push nesse ramo. Leia o resultado com `gh run list --branch app` e `gh run view <id> --log-failed`, e baixe as fotos pelo zip da API (`gh api repos/vbmarcas/vision-board/actions/artifacts/<id>/zip`), porque o `gh run download` costuma travar.
- **Teto de execuções de Mac: o que a rodada disser.** Rodadas 3 e 4 gastaram cerca de 90 minutos de Mac no mês. Cada minuto de Mac gasta 10 dos minutos grátis.
  - Junte mudanças antes de enviar.
  - Antes de enviar, confira no Windows o que der: o Core, a sintaxe e a lista de arquivos do `project.yml`.
  - Na última execução do teto, pare e relate.
  - Push que só muda imagem ou texto de `docs/` não deve disparar o Mac: ajuste o `app-mac.yml` para ignorar esses caminhos (`paths-ignore`).

## Rodada 8a · "Seu plano": sugestões de passos para marcar (decisão 53, 22/12/2026)

- **Origem:** a Vanessa procurou no iPhone "a sugestão de novas metas" e não achou, porque os itens 67 e 73 estavam em espera. Eles saem da espera agora. **Esta seção vale no lugar dos itens 67 e 73.**
- **Só o plano.** As abas, o Hoje, os Murais e Você ficam como estão: o resto do desenho novo espera ela olhar. Não mexa neles além do que está escrito aqui.
- **Fontes, nesta ordem:**
  1. esta seção;
  2. os textos do Redator: `docs/copy/AJUSTES_TESTE_IPHONE.md`, seções 5, 6 e 9;
  3. o conteúdo, já pronto nas 11 áreas: `plano` em `conteudo/biblioteca/<área>.json` (`onde`, `focos[].chip`, `focos[].passos[]`). A cópia em `BibliotecaGerada.swift` já traz esses campos; falta o código ler.
- **Visual:** as peças e as cores que o app já tem (`Chip`, `WideButton`, `.card()`, `Palette`, `Typo`).

### Item 74 · A regra no Core (com testes)

- **Leitura do `plano`** da biblioteca: 3 opções de "onde", focos com chip e passos. Passo é hábito (`frequencia`, `vezesPorPeriodo`, `vezesPorNivel`) ou tarefa (`prazoDias`). Área sem `plano` não quebra: cai nas receitas de hoje.
- **Sugestões para um sonho:**
  - o foco vem da receita que o sonho acende (`Personalization.chooseRecipe`, pelos subtemas): "aprender a falar inglês" acende Idiomas;
  - sem receita reconhecida, nenhum foco vem aceso e as sugestões são as da área toda, misturando os focos;
  - agrupe em **Todo dia · Toda semana · Todo mês · Uma vez**, sem título repetido. Mostre até 4 por grupo; o resto fica em "Ver mais".
- **"Onde você está hoje?"** ajusta as vezes por período (`vezesPorNivel`). Sem escolha, vale `vezesPorPeriodo`.
- **Nada vem marcado.** Até 6 passos; ao marcar o 7º, o aviso do Redator, sem travar os que já estão marcados.
- **"Uma vez" é tarefa**, com data de hoje + `prazoDias`. Nunca entra nos hábitos. Em Metas vale a regra que já existe: "Esta semana" quando faltam até 7 dias, "Hoje" a partir da data.
- **"Quando?"** é um campo novo e opcional do hábito (`RecurringAction`). Guarde o id da opção, para traduzir, ou o texto dela. Dado antigo sem o campo decodifica.
  - Opções: Depois do café / After coffee · No caminho / On my way · No almoço / At lunch · Ao chegar em casa / When I get home · Antes de dormir / Before bed · Escrever o meu / Write my own.
  - Aparece no subtítulo do hábito ("Depois do café · Inglês"). Os lembretes não mudam nesta rodada.
- **Prazo de 6 meses** (180 dias) entre 90 dias e 1 ano. O contrato do servidor da IA não está em uso na 1.0: não mude o servidor.
- **Meta sem passos** ("Escolher depois") é válida: progresso `nil`, widgets, Hoje e lembretes sem erro. Onde hoje sairia "0 de 0 ações" (`GoalTexts.status`), mostre "Escolher passos", que abre "Seu plano".
- **Sem marcos prontos:** a meta criada por "Seu plano" nasce com `milestones` vazio. O app não mostra os marcos em lugar nenhum, mas o `GoalAgenda.stepCount` os conta em "x de y passos". As metas antigas ficam como estão.
- **Cuidado com `GoalAgenda.isConcluded`:** hoje a meta vai sozinha para "Concluídas" quando as tarefas acabam. Com 1 tarefa e 2 hábitos marcados, ela sumiria ao fazer a tarefa. Regra nova:
  - "Concluir" grava a data numa propriedade opcional da meta (dado antigo decodifica);
  - sozinha, a meta só conclui se tiver tarefas, todas feitas, e nenhum hábito sem alvo. Os hábitos com alvo precisam ter chegado nele.

### Item 75 · A tela "Seu plano", uma peça só para os 2 lugares

- De cima para baixo:
  1. "Seu plano" e o sonho dela, numa linha própria (nunca colado dentro de outra frase);
  2. a linha "Estudos · Idiomas · **trocar**": abre uma folha com as áreas e os focos da área (focos com seleção múltipla). Quando nenhum foco foi reconhecido, os chips de foco já aparecem na tela;
  3. "Em quanto tempo?" (90 dias · 6 meses · 1 ano), só no "+" de Metas. No onboarding fica 1 ano;
  4. "Onde você está hoje?", com as 3 opções da área;
  5. os 4 grupos. Linha com caixa de marcar; hábito marcado mostra o "Quando?" embaixo; o lápis deixa mudar o texto;
  6. "+ Escrever o meu" no fim de cada grupo, já na frequência do grupo.
- **Rodapé fixo:** "Continuar" (no "+", "Salvar"), aceso com 1 passo ou mais, e o link "Escolher depois".
- Alvos de toque com 44 pt ou mais; `accessibilityLabel` com o texto do passo e se está marcado; o teclado fecha como na 7c.

### Item 76 · Onde ela entra

- **Onboarding, tela 10:** troca "Seu primeiro passo". A meta criada em "Montando" nasce sem passos, e os escolhidos entram aqui. Voltar e avançar não perde as escolhas (ficam nas respostas salvas). No modo ensaio, nada é gravado.
- **"+" de Metas, em 2 telas** no lugar das 5:
  1. **O sonho:** o campo, as ideias que ligam e desligam (as `DreamIdeas` da área achada; sem área ainda, uma de cada área) e a linha "Área: Estudos · trocar". A área é detectada enquanto ela escreve (a receita com mais palavras entre todas as áreas). Sem área detectada, os chips de área aparecem ali mesmo, e Continuar espera a escolha;
  2. **Seu plano**, com "Salvar".
  - Saem as telas de área, de prazo, do plano pronto e de revisão, e o campo "Apelido" (o app sugere, como hoje). Depois de salvar, tudo segue como está.
- **Meta aberta: um menu "…"** com **Editar** (o texto da meta, o apelido e a tela "Seu plano", com os passos atuais marcados), **Concluir** e **Apagar** (pergunta antes). Hoje não dá para mudar nem apagar uma meta.
  - Editar nunca perde as marcações já feitas de um passo que continua.
  - Apagar tira a meta das listas, dos lembretes e do widget; os murais dela continuam em Murais.

### Prova da rodada 8a

- **Testes no Core:**
  - "aprender a falar inglês" (PT e EN) acende Idiomas e traz os passos de `studies.languages`;
  - "emitir o passaporte" (Viagens) é "Uma vez" e não entra nos hábitos;
  - sonho sem palavra conhecida traz sugestões da área, sem foco aceso;
  - as 11 áreas têm sugestões nos 4 grupos, em PT-BR e EN;
  - o 7º passo não entra; o nível muda as vezes por semana; o "Quando?" vai e volta no JSON; um snapshot da 7c decodifica;
  - editar mantém as marcações; meta sem passos não quebra progresso, Hoje, widget nem lembretes;
  - 1 tarefa feita e 2 hábitos sem alvo: a meta continua ativa; "Concluir" a leva para Concluídas, e ela deixa de contar no limite do grátis;
  - a meta nova conta só os passos que ela marcou.
- Todos os testes do Core passando; `textos.py --gerar`, `traducoes.py` e `botoes.py` com saída 0.
- Revisão de compilação por leitura, como na 7c. O app só compila no Mac.
- Relato em `.relatos/programador-rodada8a.md`, com o que ficou para conferir no iPhone. Commit na main local, sem push.

### 8a.1 · Correções da revisão do Gerente (22/12/2026)

Base: e83bdad mais o meu commit de conteúdo (ver o fim). Os números 1, 2 e 4 são os mais graves.

1. **O que ela digita não pode se perder** (`PlanPickerContent`). No SwiftUI, tocar num botão não tira o foco do campo: com o teclado aberto, "Salvar" e "Continuar" não passam pelo `commit`, e o texto some. Sem nenhum passo marcado, o botão ainda fica apagado enquanto ela escreve.
   - Grave enquanto ela digita: a primeira letra em "+ Escrever o meu" já cria o passo (e acende o botão), e apagar tudo o tira. O lápis e o "Quando?" também gravam na hora. O foco serve só para fechar o campo.
   - Com 6 passos, "+ Escrever o meu" não abre: mostra o aviso.
2. **O campo novo pode fechar sozinho.** `focusedField` é ligado antes de o campo existir; o SwiftUI pode devolver `nil`, e o `onChange` fecha o campo na hora. O mesmo ao passar de um grupo para outro.
   - Ligue o foco no `.onAppear` do campo.
   - `Field` com identidade: `own(PlanGroup)`, `edit(UUID)`, `when(UUID)`. Fechar só vale para o campo que perdeu o foco.
3. **Passo marcado nunca fica escondido em "Ver mais".** No Editar, um passo que é a 5ª sugestão não aparece. Mostre os 4 primeiros e todos os marcados.
4. **O valor escrito no sonho se perdeu na 8a (falha do meu pedido).** "Juntar R$ 10 mil" perdeu o passo calculado ("Guardar R$ 833 por mês") e, com ele, o cartão de progresso. São 12 receitas com `{parcela}`, em Finanças, Casa, Amor e Viagens.
   - O hábito com valor que o motor calcula (`Personalization.plan`) entra como a 1ª sugestão do grupo dele, sem vir marcado, com a linha "Calculado pelo seu sonho" / "Worked out from your dream".
   - Marcado, vira o hábito com `amountPerOccurrence` e `targetTotal`, como era antes da 8a.
   - Mudar "Em quanto tempo?" refaz a conta, também do passo já marcado, a não ser que ela tenha mudado o texto.
   - No Editar, ele aparece marcado e guarda o valor e o que já foi somado.
5. **Os hábitos escolhidos aparecem na meta aberta.** Hoje a tela mostra só as tarefas e o de guardar dinheiro: ela marca 3 hábitos, abre a meta e não os acha. Um cartão "Hábitos" com `CheckRow`: o texto, "Depois do café · 2 de 3 nesta semana" e o marcar de hoje, com a mesma regra do Hoje. Hábitos primeiro, depois as tarefas.
6. **No onboarding, "trocar" muda só o foco.** Lá, a área vem da tela 2 e os murais já estão prontos. Com outra área, `applyPlan` não muda a área da meta, e a escolha salva é descartada na volta. No "+" e no Editar, a folha continua com as áreas.
7. **No "+", a área trocada na tela 2 vale na tela 1.** Sem isso, voltar e avançar apaga o que ela marcou (`openPlan` compara as áreas).
8. **O prazo escrito no sonho manda.** Com "em outubro de 2027", o motor ignora as 3 opções. No lugar delas, mostre "Até outubro de 2027".
9. **Editar uma meta sem passos** usa o foco do texto da meta (`recognizedFocus`): a de inglês abre em Idiomas.
10. **"Concluir" tem volta:** "Reabrir" / "Reopen" no menu da meta concluída. "Concluir" não aparece na que já foi sozinha para Concluídas.
11. **Apagar sem tela vazia:** feche o detalhe e só depois apague.
12. **Resumo do onboarding** (`ResultScreen`): o primeiro passo é o primeiro que ela marcou, hábito ou tarefa.
13. **Revisão da semana:** metas concluídas e metas sem hábito ficam de fora.
14. **`detectArea` roda a cada tecla.** Meça numa frase de 60 letras; se pesar, guarde as palavras já normalizadas.

**Conteúdo, já corrigido por mim** (não mexa em `conteudo/`): "inglês", "espanhol", "idioma" e "aprender" saíram de `career.curso`, e o passaporte entrou em Cidades e Aventura. Acerte o teste do passaporte: "emitir o passaporte", com o foco aceso, tem que trazer o passo em "Uma vez".

**Prova:** testes no Core para 3, 4, 8, 9 e 13 (o 4 com "juntar 10 mil", nos 3 prazos, e ida e volta no JSON); todos passando; os 3 verificadores com saída 0; compilação revisada por leitura. Acrescente uma seção "8a.1" no relato. Commit na main local, sem push.

## Rodada 7c · Achados do 1º teste no iPhone (decisão 50, 21/12/2026)

- **Origem:** a Vanessa começou do zero no iPhone, com a versão da 7b, e mandou prints. Prioridade: antes de ela voltar ao Mac.
- **Já feito pelo Gerente (não refazer):**
  - `eb5e010`: na versão de teste tudo vem liberado. A chave em Você virou "Tudo liberado (teste)", começa ligada e usa a chave nova `lumea.teste.tudoLiberado`.
  - `App/Lumea/Design/Keyboard.swift` (novo, ainda não estava no git quando escrevi isto; faça o commit junto): `Keyboard.hide()`, `.returnClosesKeyboard($texto)` e `.keyboardOKBar()`. Ficou em `Design/` de propósito: `Shared/` também entra no widget, onde `UIApplication.shared` não existe.
- **Textos novos:** do Redator (R21, em `docs/copy/AJUSTES_TESTE_IPHONE.md`). Enquanto ele não entrega, use os provisórios abaixo e marque `// PROVISÓRIO R21`.
- **Ordem:** 62, 63, 66, 64, 65, 68, 71, 70, 69 (a revisão geral por último). Os itens 70 a 73 entraram depois, com a decisão 51.
- **Mudança (21/12, depois da pergunta sobre os 45 testes):** a área Estudos entra já, como **item 72a**, porque o conteúdo do Redator (5dd6e14 e fc1614f) depende dela. Fica para a rodada 8 só o resto do 72: fotos novas do pacote e vetores do SigLIP.
- **Ordem com o 72a:** 72a primeiro (destrava os testes), depois 64, 65, 70, 71 e 69.
- **Itens 67 e 73:** saíram da espera em 22/12 (decisão 53). O que vale é a rodada 8a, acima.
- **EM ESPERA (decisão 52): o resto do item 72** (fotos novas do pacote e vetores do SigLIP).

### Item 62 · O teclado não fecha (bug, o mais grave)

- **O que ela viu:** no "Seu maior sonho" e no "Seu primeiro passo", o teclado não fecha e cobre o Continuar e o "Fica assim". Ela fica presa na tela.
- **Causa:** `TextField(..., axis: .vertical)` faz o Enter pular linha. Não há "OK" nem toque fora, e o `OnboardingPage` não desce o teclado ao arrastar.
- **Correção, em todos os campos do app:**
  - todo `TextField` com `axis: .vertical` ganha `.returnClosesKeyboard($texto)`. Hoje são: Onboarding.swift (sonho, "Outro", os 2 do primeiro passo), NewGoal.swift (3), BoardEdit.swift ("Sua frase");
  - `.keyboardOKBar()` uma vez na raiz do `OnboardingFlow`, do `MainView` e de cada folha ou tela cheia que tenha campo (NewGoal, BoardEdit, WeeklyReviewFlow);
  - `OnboardingPage`: `.scrollDismissesKeyboard(.interactively)` no ScrollView, e um toque no fundo (fora dos campos) chama `Keyboard.hide()`;
  - com o teclado aberto, o botão de seguir do `OnboardingPage` precisa ficar visível acima dele. Confira se algo na raiz ignora a área do teclado (o `MainView` tem `.ignoresSafeArea(.keyboard)`, que deve continuar só na barra de abas).
- **Prova:** no relato, a lista de cada campo e onde entrou o OK.

### Item 63 · Ideias do sonho: escolher várias

- **O que ela viu:** só dá para tocar numa ideia; a seguinte troca a anterior.
- **Correção:** cada ideia liga e desliga. As ligadas entram no texto separadas por ", ", sem apagar o que ela escreveu. Tocar de novo tira a ideia do texto. O chip fica marcado quando o texto contém a ideia.
- Teste no Core (a função de juntar e tirar vai para o Core): texto dela + 2 ideias; tirar uma; texto vazio.

### Item 64 · Fotos no onboarding: um álbum inteiro

- **O que ela viu:** a tela 7 abre o seletor do iOS com teto de 9, e não dá para escolher o álbum "Vision Board" inteiro.
- **Correção:** a tela 7 passa a ter 2 caminhos, com o álbum em primeiro:
  1. **"Escolher um álbum"**: a lista de álbuns do item 41 (`AlbumLibrary`/`AlbumImporter`), sem a conferência no meio. Copia o álbum para Suas fotos e separa por área com o classificador da 7a, mostrando o progresso. O primeiro mural usa até 9 fotos da área principal; se faltar, completa com as da 2ª e 3ª áreas escolhidas, e só depois com o pacote. As outras ficam em Suas fotos para os próximos murais. Mais tarde, "Organizar fotos" mostra as que ficaram sem área.
  2. **"Escolher fotos uma a uma"**: o `PhotosPicker` de hoje (até 9).
- **Permissão:** o caminho do álbum pede acesso às fotos na hora do toque, uma permissão por tela. Nenhum texto diz o que tocar no aviso do iOS. Com "Limitado" ou "Negado", mostre os textos do item 41 e deixe o caminho 2.
- **Ensaio** (`rehearsal`): não pede permissão nem copia nada; simula "120 fotos do álbum".
- **Voltar e trocar:** escolher outro álbum ou trocar as fotos substitui as do onboarding (como o `replaceOnboardingPhotos` faz hoje) e não duplica as que já estão em Suas fotos.

### Item 65 · Dizer para que servem as fotos

- **O que ela viu:** a tela não explica por que o app quer as fotos.
- **Textos provisórios:**
  - título: "Traga as fotos dos seus sonhos";
  - apoio: "Elas viram os murais da sua tela de bloqueio, que mudam todo dia para você lembrar do que quer. As fotos ficam só no seu iPhone.";
  - álbum: "Escolher um álbum", com a linha "Se você já separou um álbum de sonhos, ele entra inteiro.";
  - uma a uma: "Escolher fotos uma a uma", com a linha "Até 9 fotos.";
  - depois do álbum: "{n} fotos do álbum {nome}. As de {área} entram no seu primeiro mural.".

### Item 66 · "O que você já usou": opções reais

- **O que ela viu:** "Pinterest" não faz sentido nessa lista; ela quer o que a pessoa usa de verdade para metas.
- **Lista nova, nesta ordem:** Listas de tarefas · Apps de metas · Agenda ou planner · Caderno ou diário · Mural de papel · Alarmes e lembretes · Nada ainda.
- **Core:** `OnboardingTried` ganha `planner`, `journal`, `reminders`. O caso `pinterest` fica só para ler respostas antigas: não aparece na lista e, ao ler, vira `goalApps`. Teste de decodificação.
- **6b, por que não deu** (provisórios):
  - planner: "Seus planos à vista" / "No {app}, o passo de hoje aparece na tela de bloqueio e nos widgets, sem abrir a agenda.";
  - journal: "Do caderno para o dia a dia" / "Você escreve o sonho uma vez, e ele vira passos pequenos e um mural que você vê todo dia.";
  - reminders: "Lembrete com um porquê" / "Além do lembrete, você vê as fotos e a frase do seu sonho, para lembrar por que começou.".

### Item 67 · Primeiro passo de verdade: perguntas e sugestões para escolher

- **O que ela viu:** "Seu primeiro passo" mostra 1 passo e 1 hábito genéricos ("Marcar uma consulta…", "Caminhar 30 minutos"). Palavras dela: "dá para ter algo mais elaborado ali para a pessoa preencher e já gerar metas mais factíveis... ter ali várias opções ali de possíveis metas como sugestão para ela selecionar... dividir por diária, semanal, mensal, já ter sugestões".
- **Tela 10 nova, "Seu plano"**, em 3 partes na mesma tela (rola):
  1. **"Onde você está hoje?"**: uma escolha entre 3 opções da área principal (Redator, R21). Exemplo em Saúde: "Estou começando" · "Faço às vezes" · "Já faço com frequência". A escolha ajusta a quantidade das sugestões (começando = menos vezes por semana). A regra fica no Core, com teste.
  2. **"Seu foco principal"**: chips com seleção múltipla, vindos dos subtemas da área na biblioteca. Exemplo em Saúde: alimentação, treino, sono, medidas, energia. Os que o texto do sonho já indica vêm marcados.
  3. **"Escolha seus passos"**: as sugestões da biblioteca para os focos marcados, agrupadas em **Todo dia · Toda semana · Todo mês · Uma vez**. Cada uma tem caixa de marcar, texto editável (toque no texto) e vem com 2 ou 3 pré-marcadas. No fim, "+ Adicionar um passo meu", com o campo e a escolha da frequência.
- **Fonte:** `LibraryRecipe` (`habits` com `frequency`/`timesPerPeriod` e `tasks`). Se uma área tiver menos de 8 sugestões, o Redator completa na R21; o app não inventa texto.
- **Resultado:** a meta do onboarding é criada com os passos marcados. Limite de 6 passos, com aviso "Comece com até 6. Dá para somar depois.".
- **O mesmo nas metas novas:** o formulário do "+" em Metas (NewGoal.swift) ganha as partes 2 e 3 depois do sonho. A parte 1 é opcional ali.
- **Bug do título:** o apoio "Para Se alimentar bem…" pôs maiúscula no meio da frase. Troque por: "Seu sonho: {sonho}" na linha de cima e "Escolha por onde começar." embaixo. Sem colar o sonho dentro de outra frase.

### Item 68 · Sem teto de 3 áreas

- **O que ela viu:** no início, só dá para escolher 3 áreas. Ela pergunta por que, se a pessoa tem metas de outras áreas.
- **Decisão 50:**
  - **onboarding:** quantas áreas ela quiser (de 1 a todas). A 1ª tocada é a do sonho e a do primeiro mural; as outras entram nos murais de "Meu ano" e nas sugestões de "Mais sonhos". O apoio vira "Escolha uma ou mais. A primeira é o seu foco agora." e o aviso de máximo some;
  - **"Gerar murais":** a escolha também fica sem teto. Cada mural continua com até 3 áreas (`Board.maxAreas`); com mais, o `MuraisMisturados` já reparte as áreas entre os murais. A tela diz: "Com mais de 3 áreas, elas se dividem entre os murais.";
  - **teste no Core:** 5 áreas no onboarding; 6 áreas em "Gerar murais", 3 murais, todas as áreas aparecem em algum mural.
- O limite de 3 metas do grátis não muda: o onboarding cria só a meta da área principal.

### Item 69 · Revisão geral de bugs do mesmo tipo

- Ela pediu: "revise todos esses bugs que estão acontecendo no aplicativo". Antes de relatar, percorra **todas** as telas e procure:
  - campo cujo teclado cubra o único botão de seguir;
  - lista de uma escolha só onde o texto ou o contexto pede várias (e o contrário);
  - botão que não faz nada, beco sem saída, Continuar que nunca liga;
  - folha aberta de dentro de outra folha que não aparece ou não fecha (o `asyncAfter` do limite → planos);
  - resposta do onboarding que se perde ao voltar e seguir;
  - trava de plano que ainda bloqueia com "Tudo liberado (teste)" ligado (algo que leia `subscriptions.status` direto em vez de `model.plan`).
- Corrija o que achar e liste no relato: tela, o que a pessoa via e o que mudou.

### Item 70 · O álbum "Lumea" de verdade e a tela de bloqueio sem mentir (decisão 51)

- **O que ela viu:** o guia manda usar o álbum "Lumea", mas esse álbum não existe no Fotos dela. A aba Murais mostra "Tela de bloqueio ativa · 3 murais" assim mesmo. No iOS 27 dela (print de 21/12), a opção da galeria de fundos se chama **"Fotos Aleatórias"**, e não "Embaralhar fotos".
- **Causa:**
  - o álbum só nasce em `PhotoAlbum.prepareForLockScreen`, quando ela abre o guia da tela de bloqueio e dá acesso total às fotos;
  - no onboarding novo, ela escolhe as fotos pelo seletor do iOS, que não pede acesso, então o álbum nunca é criado;
  - `saveBoardOfTheDay` acrescenta 1 imagem por dia e nunca tira as antigas.
- **Correção:**
  1. **Botão "Criar o álbum Lumea no Fotos"** no guia da tela de bloqueio e na tela 16 do onboarding. Antes do aviso do iOS, uma linha diz para que serve. Depois, a tela mostra "Álbum Lumea criado no Fotos, com N murais.". Nenhum texto diz o que tocar no aviso do iOS.
  2. **O álbum espelha os murais da troca do dia:**
     - mural novo, editado ou excluído atualiza o álbum;
     - as imagens velhas saem do álbum com `removeAssets` e não são apagadas do Fotos, para não abrir o aviso de apagar do iOS;
     - junte as mudanças: no máximo uma atualização a cada vez que o app vai para o segundo plano.
  3. **A linha da aba Murais diz a verdade:** sem álbum, "Tela de bloqueio · Configurar"; com álbum, "Álbum Lumea · N murais". Nunca "ativa": o app não sabe se ela trocou o fundo.
  4. **Sem acesso total** (limitado, negado ou falha ao criar o álbum): explica e oferece "Salvar os murais no Fotos" (o `saveToLibrary`, todos de uma vez). O guia ensina a escolher essas fotos à mão em "Fotos Aleatórias".
  5. **Teste no Core** da regra de espelho (o que entra e o que sai) com murais novos, editados e excluídos.
- **Nomes do iOS:** "Fotos Aleatórias" está confirmado. Os outros ficam [conferir] até ela mandar o print da tela seguinte; o Redator ajusta o guia (R22).

### Item 71 · "Só as minhas fotos" na hora de escolher, e nunca foto repetida (decisão 51)

- **O que ela viu:** um mural com a mesma foto duas vezes (a rede com o livro) e com fotos do pacote, quando ela queria só as dela, as do álbum que trouxe do Pinterest.
- **Correção:**
  1. **Pergunta "Nos seus murais"** depois que ela escolhe fotos: na tela 7 do onboarding, em "Importar um álbum" e em "Adicionar do iPhone".
     - Opções: "Só as minhas fotos" · "As minhas e as do Lumea".
     - Com 9 fotos ou mais dela, vem marcada "Só as minhas". Com menos, vem "As minhas e as do Lumea", com a linha "Com poucas fotos, os murais ficam com menos quadros.".
     - A escolha grava `settings.boardPhotos` e continua editável em Suas fotos.
  2. **Nunca a mesma foto duas vezes no mesmo mural** (nem o mesmo ID, nem o mesmo `sourceHash`). Nos murais gerados juntos, também não repete enquanto houver foto diferente.
  3. **Fotos de menos:** o mural usa um formato menor (9, depois 6, depois 4). Com "Só as minhas" e menos de 4 fotos para as áreas, o mural não é criado e a tela diz quantas fotos faltam (regra da decisão 47).
  4. **Trocou para "Só as minhas":** os murais com foto do pacote são refeitos, com o reparo da decisão 47.
  5. **Investigue por que a foto repetiu** e conte no relato: foto em 2 áreas, foto importada 2 vezes com IDs diferentes ou sorteio por área sem tirar as já usadas.
  6. **Testes no Core:**
     - mural de 9 com 7 fotos diferentes vira 6 quadros, sem repetir;
     - 3 murais de 3 áreas, sem repetição entre eles;
     - com "Só as minhas", nunca entra foto do pacote.

### Item 72 · Área nova: Estudos (decisão 51)

- **O que ela viu:** criou a meta "aprender inglês" e nenhuma área serve. Ela quer que fotos de livro, leitura, Kindle e idiomas caiam nessa área e apareçam nos murais dessas metas.
- **Decisão:**
  - a 11ª área é **Estudos** (EN "Studies"), chave `studies`. Cobre idiomas, leitura, cursos, faculdade, provas e concursos;
  - **Desenvolvimento pessoal** fica com disciplina, hábitos, autoconhecimento e mente.
- **Código:**
  - `LifeArea.studies` (valor `"studies"`), com nome, cor e ícone (sugestão: `book.closed`). Na lista de áreas, entra logo depois de Carreira;
  - todos os `switch`, o widget e as traduções;
  - `DreamIdeas`, provisórias:
    - Estudos: "Aprender um idioma" · "Ler mais livros" · "Terminar um curso" · "Passar numa prova";
    - Desenvolvimento pessoal: "Ter mais disciplina" · "Cuidar da mente" · "Um hábito novo".
- **Conteúdo:** `conteudo/biblioteca/studies.json` e as palavras da área em `PalavrasDasAreas.swift` vêm do Redator (R22). Até lá, a área funciona com a receita genérica e sem quebrar o validador.
- **Fotos:**
  - os vetores do SigLIP para Estudos vêm do Programador do servidor da IA, num ramo (`pedidos/CLASSIFICADOR.md`, rodada 2). O app precisa funcionar com e sem a área nos vetores; área sem vetor usa só OCR e Vision;
  - suba a versão do motor de fotos, para que fotos de livro e estudo já guardadas passem para Estudos na próxima reorganização. Metas antigas não mudam de área sozinhas.
- **Pacote:** até chegarem fotos novas (dependem do OK dela para baixar), Estudos usa as fotos do pacote de Desenvolvimento pessoal que mostram livro, leitura ou estudo, pelos subtemas.
- **Testes:** snapshot antigo decodifica; a lista tem 11 áreas; gerar um mural de Estudos funciona; "Meu ano" inclui Estudos.

### Item 72a · A área Estudos no código, já (decisão 52, revista em 21/12)

- **Por quê:** o Redator já pôs `studies` na biblioteca e em `PalavrasDasAreas.swift`, e tirou de Carreira e de Desenvolvimento pessoal as palavras que passaram para Estudos. Sem a área no `LifeArea`, 45 testes caem. Pular `studies` deixaria essas palavras sem área.
- **Fazer:**
  - `LifeArea.studies` (valor `"studies"`), nome PT/EN "Estudos"/"Studies", cor e ícone (sugestão: `book.closed`); na lista de áreas, logo depois de Carreira;
  - todos os `switch`, o widget, as traduções e as `DreamIdeas` provisórias do item 72;
  - gerar de novo o que sai da biblioteca (`BibliotecaGerada.swift` ou o script que você usa) e rodar o validador;
  - **pacote:** até chegarem fotos próprias, Estudos usa as fotos do pacote com livro, leitura ou estudo (subtemas de Desenvolvimento pessoal e de Carreira, como `career.study`). Um mural de Estudos nunca fica vazio por falta de pacote;
  - **classificador:** a área ainda não tem vetor no `areas_siglip.json`. Área sem vetor usa só OCR, palavras e Vision, sem travar e sem cair noutra área à força;
  - **não use agora** os campos novos do Redator para o plano ("Onde você está", chips, passos por frequência): eles são da rodada 8. Basta que a leitura não quebre com eles.
- **Prova:** todos os testes do Core passando (os 319 e os novos); snapshot antigo decodifica; a lista tem 11 áreas; um mural de Estudos sai com fotos do pacote; "aprender inglês" escolhe uma receita de Estudos.

### Item 73 · Sugestões de passos para marcar, não prontas (decisão 51; ajusta o item 67)

- **O que ela viu** (print do "Revise e salve" no "+"): a meta já vem com hábitos e tarefas genéricos ("Praticar 20 minutos", "Revisar o que aprendi", "Mostrar o que aprendi para alguém"…), e ela só consegue tirar.
  - Palavras dela: "ter como sugestão para a pessoa selecionar... de práticas diárias, de práticas semanais, e não já definido... ou ela mesma escrever ali em diário, em semanal, ou uma única vez... emitir o passaporte, é uma única vez... não precisaria aparecer sempre".
- **Correção, no "Seu plano" do onboarding e no "Revise e salve" do "+":**
  - **nada vem marcado:** ela marca. Continuar e Salvar ligam com 1 passo ou mais; "Escolher depois" salva a meta sem passos;
  - **cada grupo tem seu "+ Escrever o meu"** (Todo dia · Toda semana · Todo mês · Uma vez), já na frequência do grupo;
  - **"Uma vez" é tarefa:** fica no plano até ela concluir e nunca aparece entre os hábitos de todo dia ou de toda semana;
  - **o motor escolhe pelo tema do sonho, não pela área genérica:** "aprender inglês" usa a receita de idiomas. Se não reconhecer o tema, mostra as sugestões da área, com a linha "Não achou o seu? Escreva do seu jeito.";
  - **conteúdo:** R22 do Redator, baseado na pesquisa `docs/pesquisa/ATIVIDADES_PRATICAS.md` (P4 do Pesquisador).

### Prova da rodada 7c

- Testes do Core no Windows, todos passando, com os novos dos itens 63, 66, 67 e 68.
- `textos.py`, `traducoes.py` e `botoes.py` com saída 0; toda frase nova em PT-BR e EN.
- Uma revisão de compilação por leitura (como a da 7b): o Mac só compila quando ela levar.
- Relato com o que ficou PROVISÓRIO à espera da R21.

## Rodada 7b · Onboarding novo (decisão 49, 21/12/2026)

- **Pedido da Vanessa:** modelar o onboarding do Lumea no do app de referência (`docs/onboarding/REFERENCIA_FLUXO.md`). Vale **só a estrutura**: nada de texto, arte ou nome dele.
- **Substitui** o onboarding atual de 9 passos.
- **Textos:** do Redator, em `docs/copy/ONBOARDING_NOVO.md`, revisado para esta ordem. Ele já tem um rascunho de 14 telas.
- **Esta rodada não tem Mac.** Teste o que der no Windows e revise a compilação à mão, com o mesmo cuidado da 7a.

### Item 59 · O fluxo, em ordem

| # | Tela | O que faz | Resposta |
|---|---|---|---|
| 1 | Boas-vindas | Frase-essência e "Começar". Tem "Já tenho conta" para quem assina: reconhece a assinatura pelo StoreKit e pula para o fim. | Um toque |
| 2 | Áreas | Quais áreas ela quer mudar este ano, de 1 a 3 em foco | Várias, avança com "Continuar" |
| 2b | Fé | **Só aparece** se ela marcou Espiritualidade: quer imagens de fé nos murais? (decisão 26) | Escolha única |
| 3 | Sonho | O grande sonho da 1ª área: sugestões em fichas, ou escrever, com "depois" | Ficha ou texto |
| 4 | Hoje | O que mais atrapalha: falta de tempo, esqueço, perco a motivação, não sei por onde começar, outro | Várias |
| 5 | Respiro | Mensagem curta que entra e some sozinha, em ~2,5 s. **Sem número inventado:** nenhuma estatística sem fonte. | Sem botão |
| 6 | Já tentou | Listas, apps de metas, mural de papel, Pinterest, nada ainda | Várias |
| 6b | Por que não deu | **Só aparece** para quem marcou algo diferente de "nada ainda". Texto conforme a resposta, dizendo o que o Lumea faz diferente. | Só leitura |
| 7 | Suas fotos | Escolher até 9 fotos pelo **seletor do sistema** (`PhotosPicker`, sem pedir permissão), com "Escolho depois". As fotos passam pelo motor do item 54. | Fotos |
| 8 | Montando | O primeiro mural se juntando, com as fotos dela ou as do pacote das áreas dela. ~3 s, sem botão e sem voltar. | Sem botão |
| 9 | Demonstração | Uma tela de bloqueio desenhada com o mural dela e a frase. Uma seta por vez explica o mural, a frase e que muda todo dia ("1 de 3"). Ela segue tocando no próprio mural desenhado. | Toques guiados |
| 10 | Primeiro passo | O plano da meta da área 1: o primeiro passo e o hábito, com o que já existe hoje | Um toque ou editar |
| 11 | Mais sonhos | Somar outras áreas antes do plano final, com a opção "Por enquanto, só essas". Alimenta o "Meu ano" (item 53). | Várias |
| 12 | Compromisso | Sim ou não. O sim é um botão de **segurar** (~1,5 s) com vibração que cresce. O não também segue em frente. | Segurar ou tocar |
| 13 | Resultado | A lista do que ela respondeu: áreas, sonho, primeiro passo e murais prontos. Sem julgamento. | Só leitura |
| 14 | Oferta | Os murais dela já prontos, no topo. Plano anual com 7 dias grátis e plano mensal, pelo StoreKit (item 49). **Tem fechar (X) e "Continuar grátis"** (decisão 29). "Restaurar". | Assinar ou seguir grátis |
| 15 | Parabéns | **Só depois de uma compra**, com confete leve (respeite o Reduzir Movimento) | Um botão |
| 16 | O que vem a seguir | Um caminho de 2 passos, cada um com uma comemoração curta ao concluir: (a) **Lembrete**: a tela da permissão de notificações; (b) **Tela de bloqueio**: a tela da permissão de fotos, que cria o álbum Lumea e abre o guia do item 46. Os dois podem ficar para depois. | Um botão por passo |

### Item 60 · Regras do fluxo

- **Barra de progresso:**
  - da tela 2 à 13, só cresce;
  - some nas telas de tela cheia (8, 9);
  - continua nos respiros.
- **Voltar:**
  - em todas as telas, menos 1, 8, 14, 15 e 16;
  - pula as telas que somem sozinhas e as condicionais que não apareceram.
- **Resposta salva na hora**, junto com a última tela concluída. Se o app fechar, reabre na tela certa.
- **Quem já fez o onboarding** não o vê de novo. Quem assina pula a oferta.
- **Telas de permissão** (notificações e fotos):
  - o desenho do aviso do iPhone numa moldura, sem destacar nenhum botão;
  - uma linha do que ela ganha;
  - "Continuar".
  - **Nunca** diga em que tocar (regra 5.1.1(iv)).
  - Recusar segue em frente, e o app oferece religar depois.
- **O que fica fora:**
  - rastreio de anúncios;
  - som (a 1.0 não tem áudio);
  - o gráfico de "dois futuros" (promete resultado);
  - oferta sem saída;
  - conteúdo remoto (não há servidor, decisão 36).
- **Acessibilidade:**
  - Reduzir Movimento troca as animações por um esmaecer;
  - com letra muito grande, as setas da demonstração viram um cartão embaixo;
  - toda tela funciona com VoiceOver.
- **Ao terminar:** o app abre na aba Metas, já com a meta, os murais gerados e o mural de hoje na tela de bloqueio, se ela fez o passo 16b.
- **Core:** a máquina do fluxo, com testes:
  - a ordem;
  - as condicionais;
  - o voltar que pula;
  - retomar;
  - quem assina;
  - o que é salvo em cada tela.

### Item 61 · Revisão e relato

- Revisão de compilação à mão, como no item 58.
- Rode `textos.py` e `botoes.py`.
- **Relato:** `.relatos/programador-rodada7b.md`.
- Faça commit na main local, com `[skip ci]`. Não envie ao GitHub.

## Rodada 7a · Murais de verdade e fotos bem separadas (decisão 48, 21/12/2026)

A Vanessa instalou a 6b no iPhone pelo Mac. Achados dela:
- os murais novos de Carreira não usam as fotos que ela subiu;
- no resultado de "Gerar murais" não dá para passar para o lado;
- os murais gerados não aparecem na aba Murais;
- só aparece o mural de hoje e não há onde ver todos, por área ou misturados;
- não dá para gerar mural misturando áreas (Viagem + Carreira).

Ela quer que, na próxima ida ao Mac, tudo esteja pronto e funcionando. **Esta rodada não tem Mac.** Teste tudo o que der no Windows: o Core inteiro, e as telas revisadas à mão com cuidado redobrado, porque o primeiro build é o dela.

**Ordem:** 51 → 52 → 53 → 54 → 55 → 56 → 57 → 58.

### Item 51 · Bugs dos murais (prioridade)

1. **O resultado de "Gerar murais" passa para o lado.**
   - Em `Goals.swift`, a folha do resultado (cerca das linhas 414–482) tem um `HStack` de miniaturas.
   - Troque por um carrossel de página inteira com o mesmo componente da aba Murais e a contagem "1 de N".
   - Em cada mural: Editar, Trocar fotos e Excluir.
   - Embaixo: "Ver em Murais" e "Gerar outros".
2. **Os murais novos aparecem na aba Murais, e é lá que ela cai.**
   - Ordem da lista: os fixados primeiro, depois os mais novos (`createdOn` decrescente). Corrija `boardsNewestFirst`.
   - "Ver em Murais" leva ao primeiro mural criado (`requestedBoardID`), e `MuraisView` seleciona esse mural no `onAppear` e no `onChange`.
   - Depois de gerar, a aba mostra o filtro da área gerada.
3. **Plano grátis honesto.** Os murais que não estão liberados aparecem no carrossel e na grade com cadeado. Tocar num deles abre a folha do limite. Nada some sem aviso.
4. **Modo de teste.** Só em build `DEBUG`, de Xcode ou TestFlight interno:
   - Em Você aparece a chave "Plano completo (teste)", que libera tudo sem StoreKit. Assim ela testa abrindo o app pelo ícone.
   - Proteja com `#if DEBUG`. O build de envio à Apple não pode ter a chave.
   - Diga no relato como você garantiu isso.

### Item 52 · Biblioteca de murais (aba Murais)

- **Topo:**
  - "Murais", com o botão "+" (gerar) à direita.
  - Embaixo do título, uma fileira de filtros que rola para o lado: **Todos · Favoritos · Misturados · uma ficha por área que tem mural** (com a cor da área e a contagem).
- **Duas formas de ver**, com um botão no topo:
  - **Carrossel:** um mural por vez, o padrão, como na 6b.
  - **Grade:** 2 colunas, mostra a área e a frase. Tocar abre o carrossel nesse mural.
  - O app lembra a última forma escolhida.
- **Mural de hoje:** continua o primeiro em "Todos", marcado "Mural de hoje".
- **Favoritos:** coração em cada mural, no carrossel e na grade. Pode ser o mesmo "fixar" que já existe. Unifique e diga no relato. A chave "Trocar só entre os favoritos" fica em Você → Tela de bloqueio.
- **Vazio por filtro:** uma linha com o botão "Gerar murais de {área}".
- **Core:** filtros, ordem e contagens, com testes.

### Item 53 · Gerar murais de uma ou várias áreas

- **O "+" abre uma folha "Gerar murais":**
  1. **Áreas:** fichas com as 10 áreas. Ela escolhe de 1 a 3. Atalho "Meu ano" = todas as áreas que têm meta ativa.
  2. **Quantos:** "3 murais" (padrão) ou "Usar todas as minhas fotos". A segunda gera quantos forem precisos para usar todas as fotos dela das áreas escolhidas, até 12 murais.
  3. **Formato:** Automático (padrão), 4, 6 ou 9 fotos.
  4. Botão "Gerar".
- **A mesma folha abre de "Gerar murais" numa meta,** com a área da meta já marcada.
- **Mural misturado:**
  - Ele **só usa fotos das áreas escolhidas**, e a decisão 47 continua valendo para todo o resto: nunca entra área de fora, nunca entra "Sem área".
  - As fotos se dividem entre as áreas de forma equilibrada.
  - A frase é de uma das áreas, alternando entre os murais.
  - `Board` passa a ter `areas: [LifeArea]` (1 a 3). Migre os murais de uma área sem perder nada.
  - Editar um mural misturado oferece fotos só dessas áreas.
- **Usar as fotos dela por inteiro:**
  - Cada geração passa pelas fotos dela que ainda não estão em mural, antes de repetir.
  - Use o subtema da meta quando houver (`AreaBoards.catalog`, hoje sem uso em `generateThree`).
  - No modo misto (Lumea + minhas), as dela vêm primeiro e o pacote completa só o que faltar.
- **Core:** divisão por área, uso total das fotos (nenhuma foto dela fica de fora quando "Usar todas"), migração e regra de exclusão, com testes.

### Item 54 · Separação das fotos por área, inteligente (o motor)

O motor de hoje usa só as etiquetas da Vision (`VNClassifyImageRequest`) e uma tabela pequena. Imagens de Pinterest caem quase todas em "Sem área" ou na área errada. Exemplos: xícara de café vai para Saúde, e frase vai para Desenvolvimento.

**Motor novo, em camadas.** A primeira que tiver certeza decide:
1. **Texto na imagem (frases):**
   - `VNRecognizeTextRequest` com `pt-BR` e `en-US`.
   - Com 4 palavras ou mais, compare com um dicionário de palavras por área e subtema, em PT e EN, sem acento.
   - Exemplos: "dinheiro, investir, wealth" → Finanças; "fé, Deus, blessed" → Espiritualidade.
   - O dicionário fica no Core, em JSON, com testes. Faça o primeiro e peça ao Redator para revisar.
2. **Modelo que entende a imagem (SigLIP 2, licença Apache 2.0, roda no iPhone, sem custo):**
   - Quem prepara o modelo é a sessão "lumea-servidor-ia" (pedido próprio). Ela entrega:
     - `App/Lumea/Resources/Classificador/areas_siglip.json`, com os vetores das frases de cada área e subtema já calculados;
     - os limites calibrados;
     - o script que converte o modelo para Core ML no Mac.
   - **Você escreve:**
     - o código que carrega `SigLIPImagem.mlpackage`, se ele existir no app;
     - o cálculo do vetor da foto e a comparação com os vetores das áreas;
     - a regra de aceitar: nota acima do limite **e** folga sobre a 2ª área.
   - **Se o modelo não estiver no app,** o motor segue sem ele. O app tem que compilar e funcionar com e sem o `.mlpackage`.
3. **Aprende com ela:**
   - Toda vez que ela muda a área de uma foto, guarde o vetor dessa foto.
   - Foto nova parecida (os 5 vizinhos mais próximos, com semelhança alta) segue a escolha dela.
   - Tudo no aparelho.
4. **Reserva:** as etiquetas da Vision com a tabela atual, ampliada com rótulos reais de Pinterest. Confira os nomes em `supportedIdentifiers()` no teste do Mac.
5. **Sem certeza:** a foto fica "Sem área", com as 3 áreas mais prováveis guardadas para o item 55.

**Mais regras:**
- **Área principal e secundária:** se duas áreas ficam perto, guarde as duas. Exemplo: casal viajando.
- **Guarde também o subtema** (`UserPhoto.subthemeID`).
- **Reclassificação:** ao atualizar o app, as fotos já importadas passam pelo motor novo, com progresso. Nunca mude a área que ela escolheu à mão.
- **Teste `ClassificadorTests`** (Mac): mostre a nota por camada e no total, nas 252 fotos do pacote, usando a área do manifest como gabarito. **Meta: 85% certas e no máximo 10% sem área.**
- **No Windows:** teste no Core o dicionário, a combinação das camadas, os limites e os vizinhos, com vetores falsos.

### Item 55 · Organizar fotos à mão, fácil

- **Em Você → Suas fotos, quando há fotos sem área,** aparece o aviso com "Organizar agora", que abre um modo uma por uma:
  - a foto grande;
  - embaixo, as 3 áreas mais prováveis em botões grandes, e "Outra área" (as 10);
  - passar para o lado = pular;
  - "Desfazer" no topo e a contagem "12 de 40".
  - Cada escolha alimenta o item 54.3.
- **Na grade de Suas fotos:**
  - filtro por área, e "Sem área";
  - seleção de várias, com "Mudar área", que já existe.
- **Na edição de um mural:** "Adicionar do iPhone" abre o seletor do sistema (sem pedir permissão). A foto já entra com a área do mural.
- **Core:** a fila de organizar, desfazer e o efeito em murais (a foto passa a valer na próxima geração), com testes.

### Item 56 · Editor de mural mais completo

- Trocar o formato: 4, 6 ou 9 fotos.
- Mudar a ordem das fotos arrastando, ou com "Trocar de lugar", se arrastar for arriscado sem Mac. Diga no relato o que escolheu.
- Mudar o título e a frase, ou escrever a sua.
- Coração de favorito.
- **Pré-visualização da tela de bloqueio:** o mural com o relógio desenhado por cima, e a frase fora da área do relógio. Confira o iPhone SE.
- Mantenha o que já existe: trocar foto, trocar todas, excluir.

### Item 57 · Meta ↔ murais

Na tela da meta, uma seção "Murais desta meta":
- as miniaturas que passam para o lado;
- "Gerar murais", que abre a folha do item 53 com a área da meta;
- tocar abre o mural no carrossel.

### Item 57b · Licenças completas

- A Apache 2.0 do SigLIP 2 pede que o app traga o texto completo da licença e o NOTICE, se houver.
- Em Você → Créditos, crie a linha "Licenças", que abre uma tela que rola, com:
  - o texto completo da Apache 2.0 (em `App/Lumea/Resources/Licencas/`);
  - a atribuição do SigLIP 2 (Google);
  - as que já existem (Pexels e pinturas em domínio público).
- Os textos curtos são os da seção 8 do `AJUSTES_FOTOS_E_MURAIS.md`.

### Item 58 · Revisão de compilação

- Antes do relato, releia **todas** as telas mexidas procurando erro de compilação de SwiftUI. Os pontos de risco são:
  - `TabView` com `.page` dentro de `ScrollView` (dê altura);
  - `onChange` com a assinatura do iOS 17;
  - `Transferable`;
  - `#if DEBUG`;
  - o carregamento opcional do Core ML.
- Rode `textos.py` e `botoes.py`.
- **Relato:** grave em `.relatos/programador-rodada7a.md`, com os testes, o que ficou para o Mac e as perguntas, que não vão na tela.
- Faça commit na main local, com `[skip ci]`. **Não envie ao GitHub:** o Gerente revisa e sobe.

## Rodada 6b · Achados da Vanessa no iPhone (19/12/2026)

Ela instalou a rodada 6 no iPhone pelo Mac e testou. Os textos estão em `docs/copy/AJUSTES_FOTOS_E_MURAIS.md`, do Redator.

### Item 44 · Escolher de onde vêm as fotos dos murais

- Em Você → Suas fotos, acrescente a seção "Fotos dos murais", com duas opções:
  - "Fotos do Lumea e as minhas", o padrão;
  - "Só as minhas fotos".
  - Ao fim da importação do álbum, mostre a linha que leva a essa troca. Ela não pode ser uma pergunta.
- **Com "Só as minhas fotos":** os murais usam só as fotos importadas, por área.
  - Se a área não tiver foto da pessoa, **não use foto de outra área** (achado do item 47). O mural da área não é criado. Mostre o aviso com o botão "Importar um álbum". **Nunca use as do pacote.**
  - Sem nenhuma foto importada, mostre o aviso e o botão "Importar um álbum". A opção não liga.
  - Com poucas fotos, o mural repete as que há, com o aviso. Use o mínimo real do mural no lugar do [conferir].
- A escolha vale para os murais novos e para a troca do dia. Os murais que já existem são remontados na próxima troca.
- **Core:** a regra de escolha de fotos com essa opção, com testes.
- **Créditos:** com "Só as minhas fotos", nada muda. A lista continua a do pacote.

### Item 45 · Mostrar os murais gerados

- Em Metas → Gerar murais, mostre "Criando seus murais…" enquanto gera.
- Ao terminar, abra uma folha com os murais criados e os textos do arquivo do Redator:
  - um "Editar" por mural, que leva à edição que já existe (trocar foto e frase);
  - "Ver em Murais";
  - "Gerar outros".
- **Plano grátis (1 mural):**
  - Confira como o app trata hoje quem está no grátis e toca em Gerar.
  - A folha precisa deixar claro quantos murais ficaram e mostrar a linha do limite.
  - Não esconda nada sem avisar.

### Item 47 · O mural precisa combinar com a meta (bug, prioridade)

- **Achado dela, com prints:**
  - "Cada dia de estudo amplia meus caminhos" saiu com fotos de comida;
  - "Eu cuido do meu dinheiro com atenção e calma" saiu com planta, mesa e caixa de notebook.
  - A frase estava certa e as fotos não.
- **Investigue primeiro e diga no relato a causa real.** Pode ser:
  - foto "Sem área" entrando em qualquer mural;
  - sugestão da Vision aceita sem conferência;
  - foto de outra área completando o mural;
  - subtema ignorado.
  - Escreva um teste no Core que reproduza o caso: meta de estudo, fotos importadas de saúde e sem área, e o mural não pode trazê-las.
- **Causa confirmada pela Vanessa:** em Você → Suas fotos aparece "Vision Board · 228 fotos", e **todas** estão "Sem área".
  - A sugestão de área (Vision, no aparelho) não roda ou falha na importação do álbum. Confira se ela é chamada no caminho do álbum, e não só no seletor avulso.
  - Confira também o limite de confiança e a tabela de rótulo para área. Imagens no estilo Pinterest (decoração, comida, paisagem, mesa de estudo, dinheiro) precisam cair em alguma área.
  - Rode a classificação sem travar a tela, com o progresso "Organizando as fotos por área… {N} de {M}".
  - Classifique também as 228 já importadas, sem pedir nada.
  - Meta: a maior parte fica com área sugerida. O que sobrar mostra "Sem área ainda. Toque para escolher a área." Os textos estão no `AJUSTES_FOTOS_E_MURAIS.md`, seção 4.
  - Diga no relato quantas de 252 fotos do pacote o classificador acerta, usando a área do manifesto como gabarito. É um teste do Core, se a Vision rodar só no iPhone, um teste de UI.
  - **Ordem:** a classificação vem antes da regra de "Sem área fora do mural". Senão, os murais saem vazios.
- **Regra nova, no Core e com testes:**
  1. O mural de uma meta só usa fotos da **área da meta**. Dentro da área, prefira o **subtema** da meta (estudo, finanças etc.).
  2. Fotos "Sem área" **nunca** entram em mural. Elas ficam em Suas fotos até a pessoa dar uma área.
  3. Com "Fotos do Lumea e as minhas": primeiro as dela da área, depois o pacote da mesma área e subtema. Nunca outra área.
  4. Com "Só as minhas fotos": só as dela da área. Com poucas, repete. Com zero, o mural dessa área **não é criado** (nada de mural vazio ou só de gradiente). Mostre o aviso com "Importar um álbum".
  5. A Fé continua com a regra dela.
- **Aviso:**
  - Quando o pacote completar o mural: "Poucas fotos de {área}. Completei com fotos do Lumea."
  - No modo só as minhas: os avisos da seção 3 do `AJUSTES_FOTOS_E_MURAIS.md` (com algumas fotos e sem nenhuma).
- **Murais que já existem:** remonte os que ficaram errados na próxima troca, ou ao abrir o app depois da atualização.
- **Conferência:** depois de importar, a sugestão de área continua sendo só sugestão. A pessoa confirma em lote, e o "Mudar área" já existe.

### Item 46 · Tela de bloqueio em passo a passo visual

- **Achado dela:** em Murais, a parte "Tela de bloqueio" e "Atalho" não ficou clara. Ela quer que o app prepare o que der e que ela só toque.
- **O que o iOS permite:**
  - o app não cria automação nem muda o papel de parede sozinho;
  - o app não abre a tela certa do Atalhos nem dos Ajustes, e link privado dos Ajustes faz a Apple recusar o app.
- **Caminho principal: "Embaralhar fotos" com o álbum "Lumea".** Troque o guia (16) por telas visuais, no mesmo molde do passo a passo das fotos (item 42).
  - Os textos virão do Redator em `docs/copy/GUIA_BLOQUEIO_VISUAL.md`.
  - Antes de mostrar o guia, garanta que o álbum "Lumea" existe e tem murais. É o único "Permitir" do caminho: o acesso às fotos.
- **Caminho avançado (atalho), opcional:**
  - Confira se "Mural do dia" já é um App Shortcut (`AppShortcutsProvider`), que aparece sozinho no Atalhos. Se não for, faça.
  - Ponha um botão "Abrir Atalhos" (`shortcuts://`).
  - Mantenha o guia com o mínimo de passos.
- **Atalho completo por link do iCloud:** fica para depois, porque alguém precisa criá-lo uma vez no iPhone. Anote no relato.

### Item 48 · Aba Murais mais limpa, um mural por vez (desenho do Gerente)

- **Achado dela:** a aba está poluída e confusa: o mural do dia, depois "Seus murais" com "Gerar novos", e uma grade de 11 miniaturas iguais.
  - Ela quer tocar num mural e passar para o lado entre eles, editar cada um (fotos e frase) e ter a tela limpa, com um mural por vez.
- **Desenho novo:**
  - **Topo:** o título "Murais" e, à direita, um botão "+" para "Gerar novos".
  - **Meio:** um carrossel de página inteira com um mural por vez, grande (perto de 70% da altura) e com cantos arredondados. A pessoa passa com o dedo para o lado.
    - O mural de hoje vem primeiro, marcado "Mural de hoje".
    - Embaixo do carrossel, a contagem "3 de 11", discreta.
  - **Embaixo do mural:** a área e a frase, e duas ações: **Editar** e **Compartilhar**. Compartilhar é o mesmo menu que já existe, com Baixar e Enviar.
  - Tocar no mural abre em tela cheia, como hoje.
  - **Sai da aba:**
    - a grade de miniaturas;
    - a linha "Adicionar suas fotos", que já existe em Você;
    - a pílula "Tela de bloqueio ativa", que vira uma linha pequena no fim da aba, com o plural certo: "1 mural" / "3 murais" (`stringsdict` ou String Catalog com plural).
- **Editar um mural (folha):**
  - Tocar numa foto do mural troca essa foto. A escolha vem das fotos da mesma área: as dela primeiro e o pacote, se o modo permitir (item 47).
  - **Trocar frase:** mostra as sugestões da mesma área e uma opção de escrever a própria frase.
  - **Trocar todas as fotos:** remonta o mural.
  - **Excluir este mural:** pede confirmação.
  - Salva sozinho. A troca de hoje usa a versão editada.
- **Plano grátis (1 mural):** o carrossel mostra só o mural liberado. O "+" leva à assinatura com a linha do limite que já existe.
- **Core:** editar uma foto ou a frase, e a regra de quais fotos podem entrar, com testes.
- **Textos:** do Redator, em `AJUSTES_FOTOS_E_MURAIS.md`, seção 5. Siga o estilo visual atual (cores, letras, cantos): só muda a organização.

### Item 49 · Assinatura testável e sem "—" nos preços

- **Achado dela:** ao planejar uma meta nova, abriu a tela "Começar 7 dias grátis" e ela não conseguiu ver o fluxo. Os preços apareceram como "—" ("Cobrança de —", "— por mês"): os produtos da loja não carregaram.
- **Arquivo de teste do StoreKit:** crie `App/Lumea/Lumea.storekit`, com os mesmos ids de produto do código (anual com 7 dias grátis e mensal).
  - Ligue o arquivo ao esquema de execução pelo Xcode (Run). Assim, quem instala pelo Mac pode "assinar" de teste, sem dinheiro e sem App Store Connect.
  - O build de envio à Apple não usa o arquivo.
  - Diga no relato como o Claude do Mac liga e desliga isso.
- **Preços que não carregam:** nunca mostre "—".
  - Mostre "Não foi possível carregar os preços agora." com "Tentar de novo", e desative o botão de assinar.
  - Os textos são do Redator, seção 6 do `AJUSTES_FOTOS_E_MURAIS.md`.
- **Limite do plano grátis (3 metas):** antes de abrir a assinatura, mostre uma folha curta com a linha do limite, "Ver planos" e "Agora não". Hoje a tela de assinatura abre de repente.
  - Confira por que ela bateu no limite. Se as metas de demonstração contam como metas dela, isso é bug: elas não podem contar.

### Item 50 · Aba Metas mais limpa, com seções que abrem e fecham (desenho do Gerente)

- **Achado dela:** a aba entra com todas as metas de uma vez e fica poluída. Ela quer seções que abrem e fecham, mais limpas e visuais.
- **Desenho novo, de cima para baixo:**
  1. **Hoje (aberta):** os passos de hoje de todas as metas, numa lista de marcar, com a cor da área à esquerda. Sem passos, uma linha só do estado vazio.
  2. **Esta semana (aberta):** os passos dos próximos 7 dias, agrupados por dia, com no máximo 5 visíveis e "Ver todos".
  3. **Suas metas (fechada por padrão):** uma linha compacta por meta, com cor da área, título, barra de progresso e a contagem "3 de 8 passos". Tocar abre a meta, como hoje.
  4. **Concluídas (fechada):** aparece só se existir.
- Cada seção tem o título com a contagem (plural certo) e uma seta. O app lembra o que a pessoa deixou aberto ou fechado.
- O botão de nova meta continua onde está. Siga o estilo visual atual.
- **Core:** quais passos são de hoje, da semana e de depois, com testes, incluindo passos repetidos e sem data.
- **Textos:** do Redator, seção 7 do `AJUSTES_FOTOS_E_MURAIS.md`.

### Prova da rodada 6b

- Sem o Mac do GitHub, que a cobrança da conta bloqueou. Teste tudo o que der no Windows e cole o resumo do `swift test`.
- **Envie ao ramo `app` sem disparar o Mac:** o run vai falhar pela cobrança, e tudo bem. O Gerente compila e instala pelo Mac do namorado, pela conversa "Instalar Lumea no iPhone".
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada6b.md`.**

## Rodada 6 · A 1.0 sem visualizações, o álbum inteiro e o passo a passo visual (decisão 46)

Dono (19/12/2026): "O objetivo é que a pessoa faça ali as metas, crie o Vision Board, que ela importe as imagens, que essas imagens fiquem trocando ali no início [...] do celular."

### Item 40 · Esconder as visualizações na 1.0

- **Use uma chave só no código** (por exemplo, `Recursos.visualizacoes = false`) para esconder tudo:
  - a aba Ouvir: as abas ficam Metas · Murais · Você;
  - o botão "Ritual da manhã" do mural de hoje;
  - "Minha voz" em Você;
  - o "Visualizar · 3 min" do widget da tela de bloqueio;
  - o "+ visualização" do lembrete;
  - qualquer passo do onboarding ou linha da assinatura que fale de visualização ou áudio.
- **Não apague o código nem os testes:** a 1.1 liga a chave de volta.
- **Tire do `project.yml` a permissão de microfone** e qualquer outra que só o Ouvir use, para a 1.0 não pedir o que não usa. Diga no relato quais saíram.
- **Tire a linha "iCloud · Em breve"** de Você.
- **Os textos de troca vêm do Redator (R19, `docs/copy/TEXTOS_1_0_SEM_AUDIO.md`):**
  - se chegarem antes do envio ao Mac, aplique-os;
  - se não, use os textos atuais sem a parte de áudio e marque no relato.

### Item 41 · Importar um álbum inteiro

- **Em "Suas fotos", acrescente a ação "Importar um álbum"** ("Import an album").
  - Ela lista os álbuns do próprio iPhone, com capa e número de fotos.
  - A pessoa escolhe um, por exemplo "Vision Board", e o app traz todas as fotos dele de uma vez.
- **Acesso:**
  - Peça leitura das fotos só nessa hora, nunca na abertura do app.
  - Com acesso **limitado**, mostre só o que o iPhone liberou e uma linha com o botão do próprio iOS para escolher mais.
  - Com acesso **negado**, mostre o caminho para os Ajustes e ofereça o seletor de fotos avulsas, que continua como está.
  - Reescreva os textos `NSPhotoLibraryUsageDescription` e `NSPhotoLibraryAddUsageDescription` em PT-BR e EN. Eles precisam dizer que o app lê o álbum que a pessoa escolher para usar as fotos nos murais, e que nada sai do aparelho. Se o Redator mandar texto (R19), use o dele.
- **Cópia:**
  - Mesma regra da 5a: JPEG regravado sem metadado, lado maior de até 1600 px, com a mesma proteção de arquivo.
  - Não duplique a mesma foto (use o `sourceHash` ou o id do asset).
  - Ponha um teto: 300 fotos por álbum. Acima disso, avise e traga as 300 mais recentes.
  - Mostre o progresso, sem travar a tela.
- **Álbum ligado:**
  - Guarde o id do álbum escolhido.
  - Quando o app abre ou volta para a frente, traga as fotos novas desse álbum, sem pedir nada.
  - Em "Suas fotos", mostre "Álbum ligado: Vision Board · 42 fotos" com a opção "Desligar".
  - Foto apagada do álbum não é apagada do app sem a pessoa pedir.
- **Conferência das áreas:**
  - Depois de importar, a tela de conferência da 5a mostra as fotos novas com a área sugerida no aparelho.
  - Acrescente seleção em lote: tocar em várias fotos e "Mudar área" de uma vez.
  - "Sem área" aparece primeiro, para ela resolver.
  - Uma foto pode ter só uma área.
- **Core:** leve para o `LumeaCore`, com testes, a lógica que não depende do iPhone:
  - deduplicação;
  - teto;
  - diferença entre o álbum e o que já foi importado;
  - mudança de área em lote.
- **Murais e tela de bloqueio:**
  - As fotos importadas entram nos murais da área com prioridade, como já fazem as da 5a.
  - Os murais continuam indo para o álbum "Lumea", que o iPhone embaralha na tela de bloqueio. Não mude isso.

### Item 42 · Passo a passo visual

- **Troque o guia de texto (27) por um passo a passo de telas**, uma por passo, que a pessoa passa com o dedo.
  - Cada tela tem uma ilustração simples desenhada em SwiftUI, no estilo do app, imitando a tela do iPhone de forma genérica.
  - **Nada de logotipo do Pinterest nem da Apple.** O nome "Pinterest" pode aparecer em texto.
  - Por baixo, um título curto e uma linha.
- **Os passos (decisão 46):**
  1. pasta no Pinterest;
  2. baixar as imagens: o "Baixar imagem" de cada uma e, para quem já tem um .zip, abrir no app Arquivos e salvar todas no Fotos;
  3. criar o álbum "Vision Board" no Fotos e juntar fotos suas, da família e de viagens;
  4. "Importar um álbum" no Lumea e conferir as áreas;
  5. pôr os murais trocando na tela de bloqueio, levando ao guia que já existe (16).
- **Textos:** os do Redator, em `docs/copy/GUIA_FOTOS_VISUAL.md` (R18). Se não chegarem a tempo, use os do `GUIA_FOTOS.md` atual e marque no relato.
- **Nunca cite nem ponha link para site que baixa pasta inteira do Pinterest.**
- **Onde abre:**
  - em "Suas fotos";
  - depois do primeiro mural, uma vez, como sugestão que se pode pular;
  - em Você.

### Item 43 · Pequenos da 5b

- "Executar Imediatamente" com maiúsculas no guia dos Atalhos.
- O `core-tests.yml` também roda quando muda `App/Lumea/Resources/Imagens/**`.

### Fotos e prova da rodada 6

- Fotos no SE e no iPhone grande, em PT-BR, e as do álbum também em EN:
  - abas sem Ouvir;
  - mural de hoje sem o ritual;
  - Você;
  - lista de álbuns, importando, álbum ligado e conferência com seleção em lote;
  - as 5 telas do passo a passo;
  - widget da tela de bloqueio.
- No modo de demonstração, use um álbum de exemplo feito com fotos do próprio pacote.
- O passo "montar para iPhone de verdade" precisa ficar verde na mesma execução.
- Cole o resumo do `swift test` do Core no Windows e o link da execução verde.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada6.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito", "travado em X" ou "parei em N%: falta X".

## Teto desta rodada

Itens 40 a 43, **1 execução de Mac**. Restam cerca de 15 minutos de Mac até 1º/01, quando o mês vira. Confira no Windows tudo o que der antes de enviar. Se a execução falhar por erro seu, pare, corrija no Windows e relate. A 2ª execução fica para depois de 1º/01, ou para o Mac do namorado, que o Gerente combina.

## Próxima rodada (não fazer agora)

- **O que a Vanessa achar no iPhone.**
- **Rodada 8, com a conta da Apple do namorado:**
  - App Store Connect;
  - assinaturas no StoreKit;
  - TestFlight pelo Xcode do Mac dele;
  - endereço real da privacidade;
  - 2ª passagem do Auditor;
  - achado 8 do Auditor.
- **1.1:** religar as visualizações (chave do item 40) quando houver voz aprovada.

## Não mexer

- `server/`: o servidor da IA está parado (decisão 36). Não mexa.
- `conteudo/biblioteca/`: o conteúdo é do Redator. Você só converte o conteúdo inicial do item 21 e pode corrigir a forma do JSON quando o validador acusar; o texto não.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente. A exceção é `docs/esbocos/comparacao/`, que é sua.
- O ramo `main` remoto: só o Gerente sobe.
- `core-tests.yml`: mantenha no Linux.

## Esperando o dono

1. O namorado da Vanessa com o Mac dele e a conta paga, para a 1ª instalação no iPhone dela (item 27), e depois o App Store Connect e o TestFlight (rodada 5).
2. Voz das visualizações: fica para a 1.1 (decisão 46).

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
