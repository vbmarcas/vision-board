# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 12/12/2026 (rodada 4e). **Correções do Auditor (decisão 39) antes da 1ª instalação no iPhone da Vanessa (decisão 40).** Valem a 38 (Metas primeiro) e a 36 (a 1.0 não chama IA).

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
- **Rodada 4e (itens 29 a 31): revisada pelo Gerente em 12/12/2026** (1 execução de Mac, verde 48937274177; 187 testes; commit `0ebc708`). Relato: `.relatos/programador-rodada4e.md`.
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

## Rodada 4e · Correções do Auditor (decisão 39)

O Auditor fez a 1ª passagem: `C:\apps\vision-board\.relatos\auditor-1.md`. Leia o relato inteiro antes de começar. Não houve segredo nem achado alto; o que segue é o que o Gerente escolheu corrigir agora. Tudo entra antes da 1ª instalação no iPhone da Vanessa, para ela já testar a versão certa.

### Item 29 · Os achados médios

1. **Manifestos de privacidade** (achado 1): `PrivacyInfo.xcprivacy` no app (UserDefaults, motivo `CA92.1`) e no widget, como o Auditor descreve, nos `sources` do `project.yml`.
2. **Frase de privacidade da aba Você** (achado 2): a versão A de `docs/copy/FRASE_PRIVACIDADE.md`, em PT-BR e EN. Atualize o comentário de `You.swift`.
3. **"Dia 5 · Lembramos que o teste acaba"** (achado 3). A tela foi aprovada com essa promessa, então ela fica e passa a ser cumprida:
   - quando o teste grátis começar, agende uma notificação local para o dia 5, só se a pessoa permitiu lembretes;
   - cancele-a quando a renovação estiver desligada ou a assinatura acabar;
   - a linha da tela só promete o aviso quando ele vai acontecer de fato. Sem permissão de lembretes, troque-a por "Dia 5 · Cancele quando quiser, nos Ajustes do iPhone" (EN na mesma linha de tom);
   - texto do aviso em PT-BR e EN, sem pressão;
   - um teste que falhe se a tela prometer aviso sem agendamento.
4. **Botões que não fazem nada** (achado 4):
   - "Já uso o Lumea: restaurar" chama a mesma restauração da tela de assinatura;
   - "Prefiro o atalho automático (avançado)" abre o passo a passo de `docs/TROCAR_PAPEL_DE_PAREDE.md`, numa folha dentro do app;
   - "Abrir a tela de bloqueio": se não houver jeito permitido pela Apple de levar até lá, troque por uma instrução curta ("Toque e segure a tela de bloqueio para trocar o fundo") e não por um botão. Nada de contornar regra da Apple.
   - Uma busca por ações de botão vazias no `app-mac.yml` ou nos testes, para não voltar.

### Item 30 · Os achados baixos que valem agora

- Achado 7: proteção de arquivo explícita (`.completeFileProtectionUntilFirstUserAuthentication`), com o comentário do porquê.
- Achado 10: notificações só com `[.alert, .sound]`.
- Achado 11: tire o `AIRuntime.swift` e a chave `LumeaIABase` do app (guarde em `App/ForaDoApp/`); no Core, só `https`.
- Achado 13: "Termina em [data]" quando a renovação estiver desligada.
- Achado 14: fixe as ações dos workflows pelo SHA, com a versão em comentário.
- Achado 16: `.claude/worktrees/` e `.claude/settings.local.json` no `.gitignore`.
- Ficam para depois: 8 (o widget com menos dados, rodada 5), 9 (decisão da Vanessa), 12 (aceitável), 15 (ajuste dela no GitHub).

### Item 31 · Textos do Redator

- Aplique a tabela de `docs/copy/TEXTOS_REVISAO_SEMANA.md` na tela da revisão da semana, em PT-BR e EN.
- O Redator já trocou as sugestões do `revisao.json` que terminavam em pergunta (`798fb44`), e o Gerente já gerou de novo a `BibliotecaGerada.swift` (181 testes, 0 falhas). Só confira as fotos da revisão.

### Fotos e prova da rodada 4e

- Fotos: a revisão da semana, a assinatura (com e sem lembretes), Você e o onboarding no ponto do "restaurar", nos dois iPhones, PT-BR e EN.
- O passo "montar para iPhone de verdade" verde na mesma execução.
- `swift test` do Core no Windows, com o resumo colado, e o link da execução verde.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada4e.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X".

## Teto desta rodada

Itens 29 a 31, **no máximo 1 execução de Mac** (uma 2ª só se a 1ª cair por falha do próprio GitHub). Restam cerca de 60 minutos de Mac no mês. Confira no Windows tudo o que der antes de enviar.

## Próxima rodada (não fazer agora)

- **Respostas ao relato da 4e** (Gerente, 12/12/2026): fim da revisão vira "Voltar às metas" / "Back to goals"; os 2 avisos de foto (tela baixa no SE e a frase de privacidade em EN no SE) entram na próxima execução de Mac; o editor de mural fica anotado em `PROXIMAS_VERSOES.md`; os textos provisórios da 4e vão ao Redator.
- **Widget discreto na tela bloqueada** (decisão 41, aprovada pela Vanessa em 12/12/2026): com o iPhone bloqueado, o widget não mostra o texto das metas, só o nome do app e um enfeite. Use `.privacySensitive()` nos textos de metas e frases de todos os tamanhos do widget, e confira na foto em modo bloqueado (`.redacted(reason: .privacy)` na prévia). Desbloqueado, o widget segue igual.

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
