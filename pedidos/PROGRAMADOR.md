# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 15/12/2026 (rodada 5b). **Pacote de fotos das 10 áreas, textos da 4e e ajustes do iPhone SE (decisão 45).** Valem a 38 (Metas primeiro), a 36 (a 1.0 não chama IA), a 44 e a 45.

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

## Rodada 5b · Pacote completo das 10 áreas, textos da 4e e ajustes do iPhone SE (decisão 45)

Dono (15/12/2026): "Pode seguir com essas imagens mesmo [...] dividindo por áreas e desenvolvendo tudo aquilo que está pendente."

### Item 37 · Pacote com as 10 áreas

- O Pesquisador está pondo em `App/Lumea/Resources/Imagens/` mais 168 fotos das 7 áreas: carreira, amor, família, casa, viagens, desenvolvimento pessoal e lazer.
  - Os nomes seguem o mesmo padrão, `<area>.<subtema>-NN.jpg`, e as fotos entram no mesmo `manifest.json`.
  - Fica com 252 fotos, cerca de 45 MB.
  - Ele troca também 5 fotos antigas (as que mostravam rosto) e a E31.
  - **O manifesto e as fotos são dele: não edite.**
- **Antes de enviar ao Mac, confira se o pacote chegou.** O `manifest.json` precisa ter 252 itens. Se tiver menos, faça o resto, teste no Windows e relate "pronto, esperando o pacote", sem gastar Mac.
- **Teste novo no Core:** ler o `manifest.json` de verdade pelo caminho do repositório (`#filePath`) e conferir:
  - todo subtema da lista de `ImageSubthemes` das 10 áreas tem pelo menos 6 fotos;
  - nenhum id se repete;
  - todo `arquivo` existe na pasta;
  - `area` e `subtema` batem com a lista.
- **Murais:** com foto em todas as áreas, o gradiente vira só reserva para o caso de faltar arquivo.
  - Confira que nenhum mural do modo de demonstração cai no gradiente.
  - Confira que as fotos da pessoa continuam na frente das do pacote, que a regra da Fé continua e que a mesma foto não se repete no mesmo mural.
- **Créditos:** listar todos os autores do pacote por área, lidos do manifesto. Nada de lista escrita à mão.
- **Tamanho:** diga no relato quanto o app ficou maior. Se passar de 60 MB só de imagens, relate antes de comprimir mais.

### Item 38 · Textos da 4e (R13)

- Aplicar `docs/copy/TEXTOS_4E.md` em PT-BR e EN, como o Redator propôs. O Gerente aprovou pela decisão 45.
- Itens marcados **[conferir]** são nomes de botão do próprio iPhone. Use o nome que o iPhone mostra no simulador, em PT-BR e em EN, e diga no relato qual ficou.

### Item 39 · iPhone SE

- O rótulo "Saúde e corpo" aparece cortado. Ele precisa caber inteiro no SE, sem diminuir a letra abaixo do mínimo do Dynamic Type do app.
- Em Você, "Privacidade" precisa aparecer sem rolar no SE.
  - Pode agrupar as linhas novas da 5a (Suas fotos, Guia e Créditos) numa seção mais compacta ou mover Créditos para dentro de Privacidade.
  - O desenho continua o aprovado.

### Fotos e prova da rodada 5b

- Fotos no SE e no iPhone grande, em PT-BR, e o mural do dia de cada uma das 10 áreas em EN:
  - mural do dia de cada uma das 10 áreas, só no iPhone grande;
  - lista de murais;
  - Você no SE, mostrando Privacidade;
  - o rótulo "Saúde e corpo" no SE;
  - créditos;
  - as telas da 4e com texto novo.
- O passo "montar para iPhone de verdade" precisa ficar verde na mesma execução.
- Cole o resumo do `swift test` do Core no Windows e o link da execução verde.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada5b.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito", "travado em X" ou "parei em N%: falta X".

## Teto desta rodada

Itens 37 a 39, **1 execução de Mac** (uma 2ª só se a 1ª cair por falha do próprio GitHub). Restam cerca de 28 minutos de Mac no mês.

## Próxima rodada (não fazer agora)

- **Pequenos da 5b, junto com a 5c:** "Executar Imediatamente" com maiúsculas no guia dos Atalhos; `core-tests.yml` rodando também quando muda `App/Lumea/Resources/Imagens/**`.
- **Rodada 5c · som do Ouvir:**
  - o player de blocos do roteiro-piloto (B1 a B8 e as variantes por área), conforme `docs/copy/ROTEIRO_PILOTO_7MIN.md` e `docs/VISUALIZACOES_AUDIO_PLANO.md`;
  - a voz sai do Kokoro, depois que a Vanessa ouvir a amostra;
  - a música de fundo é tocada pelo próprio iPhone.
  - Começa quando os arquivos de áudio estiverem no repositório.
- **O que a Vanessa achar no iPhone.**
- **Rodada 5, com a conta da Apple do namorado:**
  - App Store Connect;
  - TestFlight pelo Xcode do Mac dele;
  - iCloud;
  - endereço real da privacidade;
  - 2ª passagem do Auditor;
  - achado 8 do Auditor.

## Não mexer

- `server/`: o servidor da IA está parado (decisão 36). Não mexa.
- `conteudo/biblioteca/`: o conteúdo é do Redator. Você só converte o conteúdo inicial do item 21 e pode corrigir a forma do JSON quando o validador acusar; o texto não.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente. A exceção é `docs/esbocos/comparacao/`, que é sua.
- O ramo `main` remoto: só o Gerente sobe.
- `core-tests.yml`: mantenha no Linux.

## Esperando o dono

1. O namorado da Vanessa com o Mac dele e a conta paga, para a 1ª instalação no iPhone dela (item 27), e depois o App Store Connect e o TestFlight (rodada 5).
2. A amostra de voz do Kokoro: a Vanessa ouve e escolhe (decisão 45). O som do Ouvir espera essa escolha.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
