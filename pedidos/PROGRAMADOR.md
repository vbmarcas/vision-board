# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 12/12/2026 (rodada 4d). **Decisão 40: deixar o app pronto para o namorado da Vanessa instalar no iPhone dela pelo Mac dele, com cabo.** Valem a 38 (Metas primeiro) e a 36 (a 1.0 não chama IA).

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 40 (a 36 manda na IA; a 38, nas abas; a 40, no aparelho) (as mais novas mandam);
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

## Rodada 4d · Pronto para instalar no iPhone da Vanessa (decisão 40)

A Vanessa quer testar o app no iPhone dela: "para testar no iphone na verdade". O caminho escolhido (decisão 40) é o Mac do namorado dela. Ele liga o iPhone da Vanessa por cabo e instala o app pelo Xcode, com a conta paga de desenvolvedor dele (decisão 35). Não vai chave nenhuma para o GitHub e não se gastam minutos do Mac do GitHub. O namorado não programa: tudo o que ele fizer tem de estar escrito passo a passo.

### Item 27 · Assinatura no aparelho, sem segredo no repositório

- **Configuração Personal** (a do aparelho):
  - liga a assinatura automática (`CODE_SIGNING_ALLOWED = YES`, `CODE_SIGN_STYLE = Automatic`), por cima do `Base.xcconfig`;
  - lê a equipe da conta dele (`DEVELOPMENT_TEAM`) de um arquivo local opcional, `App/Config/Equipe.xcconfig.local`, com `#include?`. Esse nome já está no `.gitignore` (`**/*.xcconfig.local`). Confira com `git check-ignore`.
  - o mesmo arquivo local pode trocar `LUMEA_BUNDLE_ID` e `LUMEA_APP_GROUP`, caso `com.vbmarcas.lumea` já esteja em uso na Apple.
- **Release:** a mesma assinatura automática pelo mesmo arquivo local, para o Archive da rodada 5.
- **Debug continua sem assinatura.** O Mac do GitHub tem de seguir montando e tirando fotos como hoje.
- **Modelo no repositório:** `App/Config/Equipe.xcconfig.exemplo`, com `DEVELOPMENT_TEAM =` vazio e um comentário dizendo onde ele acha o código da equipe (developer.apple.com, Conta, Detalhes da assinatura). O código da equipe dele **não** entra no git.
- **Esquema "Lumea no iPhone":** Run na configuração Personal, com o `Lumea.storekit` para a loja de teste, e sem dados de demonstração. A Vanessa deve ver o app como uma pessoa nova: boas-vindas, primeira meta, plano. Se der para ligar a demonstração por um argumento desmarcado no esquema, melhor.
- **Widget e App Group:** confirme que a assinatura automática registra sozinha o app, o widget e o grupo na conta dele. Se algum passo for manual no site da Apple, escreva-o no guia.
- **Script `App/scripts/preparar_mac.sh`** (para o Mac dele):
  - confere se há Xcode e XcodeGen. Se faltar, **não instala nada sozinho**: mostra o comando (`brew install xcodegen`) e para;
  - cria o `Equipe.xcconfig.local` a partir do modelo, se não existir, e pede o código da equipe na tela;
  - roda `xcodegen generate` e abre o projeto.
- **Guia `App/INSTALAR_NO_IPHONE.md`**, em português simples, para o namorado. Um passo por linha:
  - o que instalar (Xcode pela App Store);
  - entrar com a conta Apple dele no Xcode (Ajustes, Contas);
  - baixar o código. O repositório é privado: a Vanessa precisa convidá-lo no GitHub, ou mandar o zip;
  - rodar o script;
  - preparar o iPhone dela: cabo, "Confiar neste computador", Modo de Desenvolvedor (Ajustes, Privacidade e Segurança) e reiniciar;
  - escolher o esquema "Lumea no iPhone" e o aparelho, e apertar Run;
  - os erros mais comuns e o que fazer em cada um: identificador já em uso, aparelho não registrado, desenvolvedor não confiável, Modo de Desenvolvedor desligado, versão do iOS mais nova que a do Xcode;
  - como instalar de novo uma versão nova (puxar o código e Run de novo), e quanto tempo a instalação dura no aparelho.
- **Prova sem conta da Apple:** no `app-mac.yml`, um passo que monta o app para iPhone de verdade (`-sdk iphoneos`, configuração Personal) com `CODE_SIGNING_ALLOWED=NO`. Ele pega erro que só aparece fora do simulador. Se esse passo passar de 5 minutos, rode-o só quando a mensagem do commit tiver `[aparelho]`.

### Item 28 · Respostas às duas dúvidas da rodada 4c

Siga o esboço aprovado `docs/esbocos/Tela9MetasPrimeiro.png` nas duas.
1. **"Suas metas":** junte o foco do mês ao título, como no esboço, e tire o cartão com foto.
2. **Ações de hoje:** deixe só o apelido na linha de baixo, como no esboço.

### Fotos e prova da rodada 4d

- Fotos de Metas (topo e fim), nos dois iPhones, PT-BR e EN; comparação com o esboço em `docs/esbocos/comparacao/`.
- O passo "montar para iPhone de verdade" verde na mesma execução.
- `swift test` do Core no Windows, com o resumo colado, e o link da execução verde.
- No relato, cole o guia do item 27 inteiro e diga o que você não conseguiu provar sem a conta da Apple.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada4d.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X".

## Teto desta rodada

Itens 27 e 28, **no máximo 1 execução de Mac** (uma 2ª só se a 1ª cair por falha do próprio GitHub), e parar. Sobra pouco minuto de Mac no mês. Confira no Windows tudo o que der antes de enviar: a sintaxe do `project.yml` e dos `.xcconfig`, o `git check-ignore` e o script com `bash -n`.

## Próxima rodada (não fazer agora)

- **Correções do Auditor (decisão 39):** o relato dele chega em `.relatos/auditor-1.md`. O Gerente manda o que corrigir.
- **Rodada 5, com a conta da Apple do namorado:**
  - registro do app no App Store Connect;
  - Archive e envio ao TestFlight pelo Xcode do Mac dele, sem gastar o Mac do GitHub;
  - iCloud;
  - endereço real da privacidade;
  - 2ª passagem do Auditor antes do envio à Apple.
- **Depois:** som do Ouvir (voz escolhida) e o pacote de imagens.

## Não mexer

- `server/`: o servidor da IA está parado (decisão 36). Não mexa.
- `conteudo/biblioteca/`: o conteúdo é do Redator. Você só converte o conteúdo inicial do item 21 e pode corrigir a forma do JSON quando o validador acusar; o texto não.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente. A exceção é `docs/esbocos/comparacao/`, que é sua.
- O ramo `main` remoto: só o Gerente sobe.
- `core-tests.yml`: mantenha no Linux.

## Esperando o dono

1. O namorado da Vanessa com o Mac dele e a conta paga, para a 1ª instalação no iPhone dela (item 27), e depois o App Store Connect e o TestFlight (rodada 5).
2. Voz das visualizações (Kokoro × ElevenLabs): o som do Ouvir espera essa escolha.
3. Pacote de imagens: até lá, os gradientes de demonstração continuam.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
