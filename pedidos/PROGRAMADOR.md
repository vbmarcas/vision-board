# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026, à noite (rodada 4c). **Decisão 38: Metas vem primeiro e o app abre nela, com as ações do dia; Murais fica só com o mural do dia e os outros murais.** Ajusta a 37. A decisão 36 continua valendo: a 1.0 não chama IA.

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 38 (a 36 manda na IA; a 38, nas abas) (as mais novas mandam);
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

## Rodada 4c · Metas primeiro (decisão 38)

A Vanessa aprovou o esboço `docs/esbocos/Tela9MetasPrimeiro.png`. Palavras dela: "Essas metas diárias não faz mais sentido ficar em metas, essa parte ali do diário, e não em murais? E metas vir antes ali no aplicativo da aba de murais?", e depois "Sim".

### Item 26 · Trocar o que vai em cada aba

- **Abas, nesta ordem:** Metas · Murais · Ouvir · Você. **O app abre em Metas.**
- **Metas, de cima para baixo:**
  1. Título "Metas" com o "+" (como hoje).
  2. **Hoje:** rótulo com a data ("HOJE · SEXTA, 11 DE DEZEMBRO" / "TODAY · FRIDAY, DECEMBER 11") e as ações de hoje para marcar, com o apelido, que saem da aba Murais.
  3. **Esta semana:** os dois cartões Revisar a semana e Planejar algo novo, que saem da aba Murais. "Planejar algo novo" e o "+" abrem o mesmo formulário.
  4. **Suas metas:** o foco do mês e a lista de prioridades com progresso e arrastar para ordenar (como hoje).
- **Murais, de cima para baixo:**
  1. O mural do dia com "MURAL DE HOJE", a afirmação e o ritual da manhã, como hoje. O foco do mês sai daqui e fica só em Metas.
  2. **Seus murais:** os outros murais, Gerar novos e a linha da tela de bloqueio.
  - Mantenha o fundo da barra de status ao rolar, se a tela ainda rolar.
- Widget, notificação e links internos: o lembrete do ritual abre Murais; o que for das ações do dia abre Metas.
- Nada muda no Core além do que a troca pedir.

### Fotos e prova da rodada 4c

- Fotos: Metas (topo e fim, se rolar), Murais (topo e fim, se rolar), nos dois iPhones, PT-BR e EN. Renomeie as fotos para não sobrar foto de tela que não existe mais.
- Faça a comparação de Metas e Murais com o esboço em `docs/esbocos/comparacao/`.
- `swift test` do Core no Windows, com o resumo colado, e o link da última execução verde.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada4c.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X".

## Teto desta rodada

Item 26, **no máximo 2 execuções de Mac**, e parar. Restam cerca de 70 minutos de Mac no mês. Confira tudo o que der no Windows antes de enviar.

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
