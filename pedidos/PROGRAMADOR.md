# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026, à noite. Novo agora: **rodada 3 revisada e aprovada pelo Gerente; rodada 4 liberada** (o que dá para fazer sem as contas da Apple). As duas dúvidas da rodada 3 foram resolvidas na decisão 34.

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 34 (as mais novas mandam);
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

- Rodadas 1, 2 e 2b: `LumeaCore`, revisado e no GitHub (main). A verificação do Core roda num Linux do GitHub (`core-tests.yml`). **Não volte esse arquivo para Mac.**
- **Rodada 3 (itens 9 a 13): revisada e aprovada pelo Gerente em 11/12/2026.** O Gerente rodou os 123 testes do Core no Windows, conferiu a execução verde 48722491466 e as comparações, e subiu tudo na `main` remota junto com o servidor (commit `5089cc3`).

## Como usar o Mac do GitHub (regra nova)

- Continue fazendo commit na `main` local, mas **não faça push na main**.
- Para compilar no Mac, envie para o ramo remoto `app`: `git push origin HEAD:app --force-with-lease`.
- O workflow do item 10 roda a cada push nesse ramo. Leia o resultado com `gh run list --branch app` e `gh run view <id> --log-failed`, e baixe as fotos com `gh run download <id>`.
- **Teto: 6 execuções de Mac nesta rodada.** A rodada 3 gastou cerca de 50 minutos de Mac; sobram uns 150 no mês. Cada minuto de Mac gasta 10 dos minutos grátis, e sobram uns 200 minutos de Mac no mês.
  - Junte mudanças antes de enviar.
  - Antes de enviar, confira no Windows o que der: o Core, a sintaxe e a lista de arquivos do `project.yml`.
  - Na 6ª execução, pare e relate.
  - Push que só muda imagem ou texto de `docs/` não deve disparar o Mac: ajuste o `app-mac.yml` para ignorar esses caminhos (`paths-ignore`).

## Rodada 4 · O que dá para fazer sem as contas da Apple

Ordem sugerida: 14 e 15 primeiro (são do Core e do formulário, testáveis no Windows); depois 16 a 20, juntando várias mudanças em cada execução do Mac.

### Item 14 · Apelido da meta (decisão 34)

- `Goal` ganha `apelido` (nome curto, de 1 a 2 palavras, até 16 caracteres). Dados antigos sem apelido continuam abrindo.
- O contrato mudou: `/v1/plano` devolve `meta.apelido` (`docs/IA_CONTRATO.md`). O app valida o tamanho; se vier fora, corta com cuidado ou usa o nome curto da área.
- Plano B: nome curto da área, em PT-BR e EN.
- Hoje mostra o apelido em cada ação, como no esboço ("Japão · R$ 3.500 de R$ 9.000", "Corpo · 2 de 3 nesta semana").
- Testes no Core.

### Item 15 · Formulário de meta nova (o "+" de Metas)

- Reaproveita os passos e componentes do onboarding: sonho, área, prazo (90 dias ou 1 ano), plano montado (IA ou plano B), revisar e salvar.
- Na revisão, a pessoa edita o apelido, o texto da meta, os hábitos e as tarefas.
- Ao salvar, abre a folha "Gerar murais com esta meta?" (`NewGoalBoardsPlanner`), que já existe.
- O limite do grátis continua valendo (3 metas): no limite, abre a tela de assinatura.
- Foto nova no `LumeaUITests`: o formulário no passo do plano montado.

### Item 16 · Compra de verdade (StoreKit 2), testada sem a loja

- Use um arquivo `.storekit` local (configuração de teste do Xcode). Não precisa de conta da Apple.
- Produtos PROVISÓRIOS, num lugar só: `com.vbmarcas.lumea.anual` (R$ 129,90, 7 dias grátis) e `com.vbmarcas.lumea.mensal` (R$ 24,90, sem teste). Preços de exemplo (decisão 29).
- A tela de assinatura passa a comprar, restaurar e mostrar o preço vindo da loja (nunca escrito no código), com a linha do tempo do teste.
- O direito ao pago vem de `Transaction.currentEntitlements` e escuta `Transaction.updates`. Alimenta o `Entitlements` do Core.
- Nas rotas pagas da IA, o cabeçalho `X-Lumea-Assinatura` leva o JWS da transação (contrato).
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

### Item 20 · App Attest no app

- Gera a chave, faz o atestado uma vez e a asserção em cada pedido, no formato do contrato (`X-Lumea-Atestado`).
- A montagem do texto assinado e do cabeçalho fica numa parte testável no Windows (Core), com testes.
- O simulador não tem App Attest: lá o cabeçalho vai vazio e o servidor responde 401 → plano B. Isso é esperado. A prova real fica para o aparelho (lista "só no aparelho").

### Prova e relato da rodada 4

- `swift test` do Core no Windows, com o resumo colado.
- O link da última execução verde do `app-mac.yml` e a lista das fotos novas.
- Commits pequenos em português na `main` local. Push **só** em `origin HEAD:app`.
- Lista "só no aparelho", atualizada.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada4.md`** (pasta fora do git; crie se não existir) e diga o caminho completo na resposta.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X", com as dúvidas.

## Teto desta rodada

Itens 14 a 20, no máximo 6 execuções de Mac, e parar.

## Próxima rodada (não fazer agora)

Rodada 5, com as contas da Apple: assinatura do app, iCloud, App Store Connect e TestFlight. Depois: som do Ouvir (voz escolhida) e o pacote de imagens.

## Não mexer

- `server/`: é do programador do servidor. Desde 11/12 ele está na `main` (o Gerente juntou); não mexa.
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
