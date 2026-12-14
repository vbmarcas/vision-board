# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 14/12/2026 (rodada 5a). **Fotos de verdade nos murais, as fotos da própria pessoa e o guia da pasta Vision Board (decisões 43 e 44).** Valem a 38 (Metas primeiro), a 36 (a 1.0 não chama IA) e a 44.

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 44 (a 36 manda na IA; a 38, nas abas; a 41, no widget; a 43 e a 44, nas imagens) (as mais novas mandam);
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

## Rodada 5a · Fotos de verdade nos murais e as fotos da própria pessoa (decisões 43 e 44)

O app já está no iPhone da Vanessa (pelo perfil dela no Mac do namorado). Os murais aparecem com os gradientes porque não existe imagem real no app. Ela aprovou as primeiras fotos e pediu: "já pegue essas ideias e já comece a programar tudo aquilo que está faltando".

### Item 34 · Pacote de imagens embutido

- O Pesquisador está baixando as 84 fotos aprovadas (3 áreas: `health_body`, `spirituality`, `finances`) para `App/Lumea/Resources/Imagens/`, com `manifest.json`:
  - formato de cada item: `id`, `area`, `subtema`, `arquivo`, `fonte`, `autor`, `pagina`, `licenca`, `numeroNoPiloto`;
  - as fotos são JPEG de 1600 px, sem metadados.
  - Comece pelo código. Se a pasta ainda estiver incompleta, use o que houver. **Não faça commit das imagens nem do manifest**: o Gerente confere e sobe.
- **Ligar as fotos aos murais.**
  - O motor que escolhe as fotos por subtema e peso passa a usar as fotos do pacote.
  - Subtema sem foto no pacote (as outras 7 áreas, até chegarem) continua com o gradiente de hoje, sem erro e sem tela vazia.
  - O manifest é a única lista: área nova é só acrescentar fotos e itens, sem mexer no código.
  - A regra que lê o manifest e escolhe as fotos fica no `LumeaCore`, com teste.
- **Desempenho:**
  - mural e lista de murais carregam miniaturas do tamanho da tela, nunca a foto de 1600 px inteira em cada célula;
  - o widget recebe imagem pequena (o limite de memória do widget é baixo);
  - o álbum da tela de bloqueio usa o mural montado, como hoje.
- **Fé (`spirituality.faith`):** a regra atual continua (só quando a meta fala de fé).
- **Créditos:**
  - em Você, uma linha "Créditos das imagens" / "Image credits" abre a lista (autor, fonte e link) a partir do manifest;
  - texto provisório até o Redator (R11);
  - as pinturas mostram "Domínio público" / "Public domain".
- **A foto nunca sai sozinha do app:** o Baixar e o Compartilhar continuam entregando o **mural montado**, nunca uma foto do pacote solta. Isso segue a licença do Pexels.

### Item 35 · Fotos da própria pessoa

- **Entrada:** na aba Murais, uma ação "Adicionar suas fotos" / "Add your photos". Em Você, uma linha "Suas fotos" / "Your photos" para ver e tirar fotos.
- **Seletor:** o do próprio iPhone (`PhotosPicker`), com várias fotos de uma vez.
  - **Sem pedir permissão da galeria** (a pessoa escolhe e o app só recebe essas).
  - A pessoa chega no álbum dela pelo próprio seletor (aba Álbuns).
- **Cópia guardada no aparelho:**
  - o app guarda uma cópia redimensionada (1600 px), **sem metadados de localização**;
  - a cópia vai junto com o resto dos dados do app (o iCloud entra na rodada 5);
  - apagar a foto no app não mexe na galeria.
- **Sugestão de área no aparelho:**
  - use o reconhecimento de imagem do próprio iPhone (framework Vision, classificação de imagem, sem internet e sem custo; decisão 36);
  - a tabela que liga os rótulos do Vision às 10 áreas e aos subtemas fica no `LumeaCore`, com teste. O que não casar fica "Sem área" e a pessoa escolhe.
- **Tela de conferência** depois da escolha:
  - as fotos em grade, cada uma com a área sugerida num rótulo;
  - um toque troca a área (lista das 10 áreas e "Sem área");
  - um botão "Usar nos murais" / "Use in my boards".
  - Sem texto de instrução fixo além de uma linha curta (feedback da Vanessa: telas enxutas).
- **Nos murais:**
  - as fotos da pessoa têm **prioridade** nos murais da área dela, misturadas com as do pacote quando faltarem;
  - "Gerar novos" passa a usar as fotos dela;
  - foto "Sem área" não entra em mural automático.
- **Privacidade:**
  - nada sai do aparelho;
  - confira se o `PrivacyInfo.xcprivacy` e o rótulo da loja (`docs/copy/PRIVACIDADE_LOJA.md`, só leitura) continuam verdadeiros e diga no relato;
  - a permissão de galeria que já existe continua só para o álbum dos murais.

### Item 36 · Guia "Como montar sua pasta Vision Board"

- Link na tela do item 35 ("Como escolher suas imagens" / "How to choose your images") e em Você.
- Uma tela simples de passos, rolável. Texto provisório agora; o definitivo vem do Redator (R11), em `docs/copy/GUIA_FOTOS.md`. Use o arquivo se ele já existir quando você chegar neste item.
- Ideia dos passos (decisão 44):
  1. quanto mais pessoal e acolhedora a imagem, melhor;
  2. salvar as imagens num painel "Vision Board" no Pinterest;
  3. baixar cada imagem para o iPhone (o "Baixar imagem" do Pinterest);
  4. criar no app Fotos um álbum "Vision Board" e juntar ali também fotos suas, da família e de viagens;
  5. no Lumea, "Adicionar suas fotos", aba Álbuns, escolher o álbum.
- **Não cite nem coloque link de site que baixa painel inteiro do Pinterest** (decisão 44).

### Fotos e prova da rodada 5a

- Fotos, nos dois iPhones, em PT-BR e EN:
  - mural do dia e lista de murais com as fotos do pacote;
  - tela de conferência das fotos da pessoa, com fotos de exemplo do próprio pacote no modo de demonstração;
  - guia;
  - créditos;
  - Você.
- O passo "montar para iPhone de verdade" verde na mesma execução.
- `swift test` do Core no Windows, com o resumo colado, e o link da execução verde.
- **Grave o relato em `C:\apps\vision-board\.relatos\programador-rodada5a.md`** e diga o caminho completo.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X".

## Teto desta rodada

Itens 34 a 36, **no máximo 2 execuções de Mac** (uma 3ª só se uma cair por falha do próprio GitHub). Restam cerca de 40 minutos de Mac no mês, e cada execução leva uns 12. Confira no Windows tudo o que der antes de enviar.

## Próxima rodada (não fazer agora)

- **Rodada 5b:** os textos da 4e (R13), o rótulo "Saúde e corpo" cortado no iPhone SE e o que a Vanessa pedir ao ver as telas da 5a. Uma só execução de Mac.
- **Textos do Redator para a 4e:** quando chegarem, aplicar em PT-BR e EN.
- **O que a Vanessa achar no 1º teste no iPhone.**

- **Rodada 5, com a conta da Apple do namorado:**
  - registro do app no App Store Connect;
  - Archive e envio ao TestFlight pelo Xcode do Mac dele, sem gastar o Mac do GitHub;
  - iCloud;
  - endereço real da privacidade;
  - 2ª passagem do Auditor antes do envio à Apple;
  - achado 8 do Auditor: o widget lê só o `WidgetDay`.
- **Depois:** som do Ouvir (voz escolhida, decisão 44) e as fotos das outras 7 áreas.

## Não mexer

- `server/`: o servidor da IA está parado (decisão 36). Não mexa.
- `conteudo/biblioteca/`: o conteúdo é do Redator. Você só converte o conteúdo inicial do item 21 e pode corrigir a forma do JSON quando o validador acusar; o texto não.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente. A exceção é `docs/esbocos/comparacao/`, que é sua.
- O ramo `main` remoto: só o Gerente sobe.
- `core-tests.yml`: mantenha no Linux.

## Esperando o dono

1. O namorado da Vanessa com o Mac dele e a conta paga, para a 1ª instalação no iPhone dela (item 27), e depois o App Store Connect e o TestFlight (rodada 5).
2. Voz das visualizações (Kokoro × ElevenLabs): o som do Ouvir espera essa escolha.
3. As fotos das outras 7 áreas: o Pesquisador está pré-selecionando e a Vanessa aprova (decisão 44). Até lá, essas áreas seguem com os gradientes.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
