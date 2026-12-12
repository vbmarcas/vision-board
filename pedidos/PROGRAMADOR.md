# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 12/12/2026 (rodada 4f). **Acabamento antes da 1ª instalação no iPhone da Vanessa (decisão 40): respostas ao relato da 4e e o widget discreto (decisão 41).** Valem a 38 (Metas primeiro), a 36 (a 1.0 não chama IA) e a 42 (imagens da 1.0 vêm do pacote próprio; até ele chegar, os gradientes continuam).

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 42 (a 36 manda na IA; a 38, nas abas; a 40, no aparelho; a 41, no widget) (as mais novas mandam);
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

## Rodada 4f · Acabamento antes do iPhone da Vanessa

Rodada pequena. O app vai para o iPhone da Vanessa pelo Mac do namorado (decisão 40), e ela vai testar com `docs/TESTE_NO_IPHONE.md`. Esta rodada fecha o que sobrou do relato da 4e (`.relatos/programador-rodada4e.md`) e liga o widget discreto.

### Item 32 · Respostas ao relato da 4e

1. **Fim da revisão da semana:** o botão vira "Voltar às metas" / "Back to goals" e leva à aba Metas (a revisão abre em Metas desde a decisão 38).
2. **Aviso de foto 1:** na tela de assinatura, no iPhone SE em EN, os links "Restore purchases · Terms · Privacy" saem cortados na borda de baixo. Eles precisam aparecer inteiros, com a tela parada, nos dois iPhones e nos dois idiomas. Pode apertar espaços ou deixar a linha quebrar; não corte nem esconda nenhum dos três links, e não diminua o texto do preço nem a linha do dia 5.
3. **Aviso de foto 2:** na aba Você, no iPhone SE em EN, a frase de privacidade encosta na barra de abas. Dê folga embaixo (margem segura acima da barra), para ela ficar inteira e sem encostar com a tela parada.
4. Os textos provisórios da 4e (aviso do teste, linha sem lembretes, "Termina em", "Salvo" / "Sem acesso", a instrução da tela de bloqueio, o passo a passo do atalho e a ação "Mural do dia") **não mudam nesta rodada**: vão para o Redator depois.

### Item 33 · Widget discreto na tela bloqueada (decisão 41; achado 9 do Auditor)

- Com o iPhone bloqueado, nenhum widget mostra o apelido, o texto de meta, a afirmação ou a frase do dia. Aparece só o que não identifica a pessoa (o nome do app, o enfeite, a contagem de ações, se houver).
- Use `.privacySensitive()` nesses textos em todos os tamanhos: tela de bloqueio (`LockViews.swift`) e tela inicial (`WidgetViews.swift`). Desbloqueado, tudo segue igual.
- Prova em foto: cada widget também em modo escondido (`.redacted(reason: .privacy)`), nos dois idiomas. Se o simulador não deixar fotografar assim, monte as fotos pela prévia com o `redacted` e explique no relato.
- O achado 8 do Auditor (o widget ler só o `WidgetDay`) **continua na rodada 5**: não mexa no formato do App Group agora.

### Fotos e prova da rodada 4f

- Fotos: o fim da revisão da semana, a assinatura (com e sem lembretes), Você, e os widgets normais e escondidos, nos dois iPhones, PT-BR e EN.
- O passo "montar para iPhone de verdade" verde na mesma execução.
- `swift test` do Core no Windows, com o resumo colado, e o link da execução verde.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada4f.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X".

## Teto desta rodada

Itens 32 e 33, **no máximo 1 execução de Mac** (uma 2ª só se a 1ª cair por falha do próprio GitHub). Restam cerca de 50 minutos de Mac no mês, e cada execução leva uns 12. Confira no Windows tudo o que der antes de enviar.

## Próxima rodada (não fazer agora)

- **Textos do Redator para a 4e:** quando chegarem, aplicar em PT-BR e EN.
- **O que a Vanessa achar no 1º teste no iPhone.**

- **Rodada 5, com a conta da Apple do namorado:**
  - registro do app no App Store Connect;
  - Archive e envio ao TestFlight pelo Xcode do Mac dele, sem gastar o Mac do GitHub;
  - iCloud;
  - endereço real da privacidade;
  - 2ª passagem do Auditor antes do envio à Apple;
  - achado 8 do Auditor: o widget lê só o `WidgetDay`.
- **Depois:** som do Ouvir (voz escolhida) e o pacote próprio de imagens (decisão 42).

## Não mexer

- `server/`: o servidor da IA está parado (decisão 36). Não mexa.
- `conteudo/biblioteca/`: o conteúdo é do Redator. Você só converte o conteúdo inicial do item 21 e pode corrigir a forma do JSON quando o validador acusar; o texto não.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente. A exceção é `docs/esbocos/comparacao/`, que é sua.
- O ramo `main` remoto: só o Gerente sobe.
- `core-tests.yml`: mantenha no Linux.

## Esperando o dono

1. O namorado da Vanessa com o Mac dele e a conta paga, para a 1ª instalação no iPhone dela (item 27), e depois o App Store Connect e o TestFlight (rodada 5).
2. Voz das visualizações (Kokoro × ElevenLabs): o som do Ouvir espera essa escolha.
3. Pacote próprio de imagens (decisão 42): até lá, os gradientes de demonstração continuam.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
