# Pedido atual ao Programador (app)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 19/12/2026 (rodada 6b, depois da 6). **A 1.0 sem visualizações, o álbum inteiro e o passo a passo visual (decisão 46).** Valem a 38 (Metas primeiro), a 36 (a 1.0 não chama IA), a 44, a 45 e a 46.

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
- **Rodada 7, com a conta da Apple do namorado:**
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
