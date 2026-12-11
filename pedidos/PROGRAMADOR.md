# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026, à noite (2ª versão). **Mudança de rumo (decisão 36): a 1.0 não chama IA.** A personalização vai pronta dentro do app: biblioteca escrita pelo Redator + motor de regras no Core (`docs/PERSONALIZACAO.md`). Saem o item 20 (App Attest), o cabeçalho de assinatura do item 16 e a parte de IA da tela 4 e de Você. Entram os itens 21 e 22. A conta da Apple é a do namorado da Vanessa (decisão 35).

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 36 (a 36 manda na IA) (as mais novas mandam);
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

- Rodadas 1, 2 e 2b: `LumeaCore`, revisado e no GitHub (main). A verificação do Core roda num Linux do GitHub (`core-tests.yml`). **Não volte esse arquivo para Mac.**
- **Rodada 3 (itens 9 a 13): revisada e aprovada pelo Gerente em 11/12/2026.** O Gerente rodou os 123 testes do Core no Windows, conferiu a execução verde 48722491466 e as comparações, e subiu tudo na `main` remota junto com o servidor (commit `5089cc3`).

## Como usar o Mac do GitHub (regra nova)

- Continue fazendo commit na `main` local, mas **não faça push na main**.
- Para compilar no Mac, envie para o ramo remoto `app`: `git push origin HEAD:app --force-with-lease`.
- O workflow do item 10 roda a cada push nesse ramo. Leia o resultado com `gh run list --branch app` e `gh run view <id> --log-failed`, e baixe as fotos com `gh run download <id>`.
- **Teto: 6 execuções de Mac nesta rodada.** A rodada 3 gastou cerca de 50 minutos de Mac; sobram uns 150 no mês. Cada minuto de Mac gasta 10 dos minutos grátis.
  - Junte mudanças antes de enviar.
  - Antes de enviar, confira no Windows o que der: o Core, a sintaxe e a lista de arquivos do `project.yml`.
  - Na 6ª execução, pare e relate.
  - Push que só muda imagem ou texto de `docs/` não deve disparar o Mac: ajuste o `app-mac.yml` para ignorar esses caminhos (`paths-ignore`).

## Rodada 4 · O que dá para fazer sem as contas da Apple

Ordem sugerida: 14 e 15 primeiro (são do Core e do formulário, testáveis no Windows); depois 16 a 20, juntando várias mudanças em cada execução do Mac.

### Item 14 · Apelido da meta (decisão 34)

- `Goal` ganha `apelido` (nome curto, de 1 a 2 palavras, até 16 caracteres). Dados antigos sem apelido continuam abrindo.
- O apelido vem do motor (item 21): o lugar do sonho, se houver; senão, o apelido da receita; senão, o nome curto da área, em PT-BR e EN.
- Hoje mostra o apelido em cada ação, como no esboço ("Japão · R$ 3.500 de R$ 9.000", "Corpo · 2 de 3 nesta semana").
- Testes no Core.

### Item 15 · Formulário de meta nova (o "+" de Metas)

- Reaproveita os passos e componentes do onboarding: sonho, área, prazo (90 dias ou 1 ano), plano montado (pelo motor do item 21), revisar e salvar.
- Na revisão, a pessoa edita o apelido, o texto da meta, os hábitos e as tarefas.
- Ao salvar, abre a folha "Gerar murais com esta meta?" (`NewGoalBoardsPlanner`), que já existe.
- O limite do grátis continua valendo (3 metas): no limite, abre a tela de assinatura.
- Foto nova no `LumeaUITests`: o formulário no passo do plano montado.

### Item 16 · Compra de verdade (StoreKit 2), testada sem a loja

- Use um arquivo `.storekit` local (configuração de teste do Xcode). Não precisa de conta da Apple.
- Produtos PROVISÓRIOS, num lugar só: `com.vbmarcas.lumea.anual` (R$ 129,90, 7 dias grátis) e `com.vbmarcas.lumea.mensal` (R$ 24,90, sem teste). Preços de exemplo (decisão 29).
- A tela de assinatura passa a comprar, restaurar e mostrar o preço vindo da loja (nunca escrito no código), com a linha do tempo do teste.
- O direito ao pago vem de `Transaction.currentEntitlements` e escuta `Transaction.updates`. Alimenta o `Entitlements` do Core.
- Teste no `LumeaUITests` ou num teste de unidade com `SKTestSession`: compra do anual, compra do mensal, restaurar, teste grátis.
- Termos e Privacidade: links PROVISÓRIOS num lugar só.

### Item 17 · Notificações agendadas

- Depois da pré-permissão (tela Lembrete), pede a permissão real.
- Lembrete diário do ritual na hora escolhida; textos em PT-BR e EN, de `docs/copy/TEXTOS_ACESSOS.md` ou PROVISÓRIOS.
- O aviso do fim do teste é da Apple; não agende cobrança.
- Recusou a permissão: o app segue normal e Você mostra como ligar depois.

### Item 18 · Widget de verdade

- O app grava um retrato do dia (`AppSnapshot`) no App Group; o widget lê.
- Tamanhos pequeno, médio e de tela de bloqueio, como no esboço "Widgets na tela inicial" e "Tela de bloqueio".
- Atualiza quando o dia vira e quando o mural muda.
- Se o App Group não funcionar sem assinatura no simulador, relate "travado em X" com o erro e deixe pronto para a rodada 5.

### Item 19 · Álbum para o Photo Shuffle

- Depois da pré-permissão (Acesso às Fotos), pede só "adicionar fotos" (`.addOnly`), se der para criar o álbum assim; senão, o mínimo que funcionar. Explique no relato qual acesso ficou e por quê.
- Cria o álbum "Lumea" e salva o mural do dia. O passo a passo da tela de bloqueio aponta para ele.

### Item 20 · App Attest: SAIU (decisão 36)

Sem servidor, não há o que proteger. Se já escreveu algo (por exemplo `AppAttest.swift`), não apague: deixe fora do app e anote no relato. O que estiver pronto fica para quando o servidor voltar.

### Item 21 · Motor de personalização no Core (`docs/PERSONALIZACAO.md`)

- **É o coração desta rodada.** Leia o arquivo inteiro antes de começar.
- O motor lê `conteudo/biblioteca/*.json` e devolve plano, murais e revisão no formato de `docs/IA_CONTRATO.md`. Ele substitui o plano B atual, e as telas não mudam.
- Escolha a forma de levar os JSON para o app que funcione **no Windows e no iPhone**: recurso do pacote, ou um script que gera Swift a partir dos JSON, conferido no teste. Explique a escolha no relato.
- **Conteúdo inicial:** converta as receitas e afirmações provisórias de `PlanB.swift` para o formato novo, uma receita genérica por área. O Redator enche a biblioteca em paralelo, nos mesmos arquivos. Se ele já tiver entregue alguma área, use a dele.
- **Regras 1 a 8 do arquivo, com testes:** escolha da receita, número, prazo, lugar, lacunas, faixas, semente e coerência da parcela.
- **Validador:** um teste que lê todos os JSON e falha se faltar idioma, se uma faixa estiver errada, se houver subtema fora da lista ou lacuna desconhecida. O Redator roda esse mesmo teste.
- **Conjunto de 40 sonhos** (`conteudo/biblioteca/sonhos_teste.json`, do Redator): o teste mede os acertos e falha abaixo de 36. Enquanto o arquivo não existir, o teste é pulado com aviso.
- O cliente de IA e o `AIService` podem ficar no código, mas o app sempre usa o motor.

### Item 22 · Tirar a IA das telas

- **Tela 4 (plano montado):** sai a linha de consentimento da IA. A tela fica sem nada no lugar.
- **Você:** sai a linha "IA para planos e murais".
- **Privacidade:** onde o app explicar dados, diga que o texto das metas fica só no iPhone. Use frase PROVISÓRIA em PT-BR e EN, para o Redator revisar.
- Fotos novas da tela 4 e de Você.

### Prova e relato da rodada 4

- `swift test` do Core no Windows, com o resumo colado.
- O link da última execução verde do `app-mac.yml` e a lista das fotos novas.
- Commits pequenos em português na `main` local. Push **só** em `origin HEAD:app`.
- Lista "só no aparelho", atualizada.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada4.md`** (pasta fora do git; crie se não existir) e diga o caminho completo na resposta.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X", com as dúvidas.

## Teto desta rodada

Itens 14 a 19, 21 e 22, no máximo 6 execuções de Mac, e parar. O item 21 é só Core: não gaste Mac com ele.

## Próxima rodada (não fazer agora)

Rodada 5, com a conta da Apple do namorado da Vanessa: assinatura do app, iCloud, App Store Connect e TestFlight. Depois: som do Ouvir (voz escolhida) e o pacote de imagens.

## Não mexer

- `server/`: o servidor da IA está parado (decisão 36). Não mexa.
- `conteudo/biblioteca/`: o conteúdo é do Redator. Você só converte o conteúdo inicial do item 21 e pode corrigir a forma do JSON quando o validador acusar; o texto não.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente. A exceção é `docs/esbocos/comparacao/`, que é sua.
- O ramo `main` remoto: só o Gerente sobe.
- `core-tests.yml`: mantenha no Linux.

## Esperando o dono

1. Acesso à conta da Apple do namorado da Vanessa (decisão 35) e as chaves para assinar, iCloud e TestFlight (rodada 5).
2. Voz das visualizações (Kokoro × ElevenLabs): o som do Ouvir espera essa escolha.
3. Pacote de imagens: até lá, os gradientes de demonstração continuam.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
