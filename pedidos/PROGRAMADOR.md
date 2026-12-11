# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026, à noite (rodada 4b). **Decisão 37: o app passa a ter 4 abas (Murais · Metas · Ouvir · Você); Hoje e Murais viram uma aba só, chamada Murais.** A decisão 36 continua valendo: a 1.0 não chama IA.

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 37 (a 36 manda na IA; a 37, nas abas) (as mais novas mandam);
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
- **Rodada 4 (itens 14 a 19, 21 e 22): revisada pelo Gerente em 11/12/2026.** Ele rodou os 172 testes do Core no Windows, conferiu a execução verde 48735886820 e as fotos, e subiu tudo na `main` remota (até `8e73335`). Relato: `.relatos/programador-rodada4.md`.
- **Rodada 3 (itens 9 a 13): revisada e aprovada pelo Gerente em 11/12/2026.** O Gerente rodou os 123 testes do Core no Windows, conferiu a execução verde 48722491466 e as comparações, e subiu tudo na `main` remota junto com o servidor (commit `5089cc3`).

## Como usar o Mac do GitHub (regra nova)

- Continue fazendo commit na `main` local, mas **não faça push na main**.
- Para compilar no Mac, envie para o ramo remoto `app`: `git push origin HEAD:app --force-with-lease`.
- O workflow do item 10 roda a cada push nesse ramo. Leia o resultado com `gh run list --branch app` e `gh run view <id> --log-failed`, e baixe as fotos com `gh run download <id>`.
- **Teto de execuções de Mac: o que a rodada disser.** Rodadas 3 e 4 gastaram cerca de 90 minutos de Mac no mês. Cada minuto de Mac gasta 10 dos minutos grátis.
  - Junte mudanças antes de enviar.
  - Antes de enviar, confira no Windows o que der: o Core, a sintaxe e a lista de arquivos do `project.yml`.
  - Na última execução do teto, pare e relate.
  - Push que só muda imagem ou texto de `docs/` não deve disparar o Mac: ajuste o `app-mac.yml` para ignorar esses caminhos (`paths-ignore`).

## Rodada 4b · 4 abas e a revisão da semana (decisão 37)

A Vanessa viu o esboço e aprovou: "O nome deve ser Murais, e aí no topo, assim, quando a pessoa clica, deve ter o diário, né? Que é o mais importante, depois o restante para ela editar e tal." O "diário" é o mural do dia.

### Item 23 · Aba Murais (junta Hoje e Murais)

- **Abas:** Murais · Metas · Ouvir · Você. Somem as abas Hoje e Murais antigas. O app abre em Murais. Ícone: o de Murais.
- **Ordem da tela, de cima para baixo:**
  1. **Mural do dia**, como no topo do Hoje atual: as fotos, a data com "MURAL DE HOJE" / "TODAY'S BOARD", a afirmação e o botão do ritual da manhã. Tocar no mural abre o mural aberto (tela 11), com Baixar, Enviar, Fixado e Editar.
  2. **Hoje:** o foco do mês e as ações de hoje para marcar, como no Hoje atual (com o apelido).
  3. **Esta semana:** dois cartões lado a lado.
     - "Revisar a semana" (com o dia e "3 min"): abre a revisão do item 24.
     - "Planejar algo novo" ("meta ou ação"): abre o formulário de meta nova do item 15.
  4. **Seus murais:** os outros murais em miniatura (tocar abre o mural), "Gerar novos" à direita do título e a linha "Tela de bloqueio ativa · N murais" que leva ao guia (tela 16).
- Tudo que antes abria Hoje ou Murais (widget, notificação, links internos) passa a abrir a aba Murais.
- Referência visual: o esboço aprovado está em `docs/esbocos/Tela8MuraisQuatroAbas.png`. Ele é um rascunho de ordem; mantenha o estilo das telas aprovadas (32).

### Item 24 · Tela da revisão da semana

- Usa o `Personalization.review` que já está no Core (`revisao.json`). Nada de IA.
- Passos curtos, uma pergunta por vez: como foi cada meta na semana (a faixa vem do que foi marcado), o motivo, e os ajustes sugeridos (mudar a quantidade de vezes, manter, trocar uma ação). A pessoa aceita ou não cada ajuste, e o app grava.
- Dia da revisão: o que está em Você ("Revisões · Semanal"); se não houver dia escolhido, domingo. A linha de Você deixa de ser fixa e abre a escolha do dia.
- **Grátis × pago (decisão 29):** a revisão guiada é do pago. No grátis, o cartão aparece e abre a tela de assinatura, como a 4ª meta.
- Textos novos em PT-BR e EN, PROVISÓRIOS, para o Redator revisar.

### Item 25 · Respostas às dúvidas da rodada 4

1. Revisão guiada: entra agora (item 24).
2. Sugestão de outra área: não mostrar nas telas por enquanto.
3. Cabeçalho `X-Lumea-Assinatura` no Core: deixe como está, parado junto com o servidor. Não gaste tempo nisso.
4. Endereço de Privacidade: continua provisório; vem na rodada 5 com o vendedor da conta (decisão 35).
5. Pasta `.build` dividida: continue com a sua `--scratch-path`.

### Fotos e prova da rodada 4b

- Fotos: a aba Murais inteira (rolando, se a tela for longa: topo e fim), a revisão (2 passos) e Você. Tire as fotos antigas de Hoje (10) e Murais (15), ou renomeie, sem deixar foto de tela que não existe mais.
- `swift test` do Core no Windows, com o resumo colado.
- Link da última execução verde do `app-mac.yml`.
- **Grave o relato em `C:ppsision-board\.relatos\programador-rodada4b.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X", com as dúvidas.

## Teto desta rodada

Itens 23 a 25, **no máximo 3 execuções de Mac**, e parar. Restam cerca de 110 minutos de Mac no mês.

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
