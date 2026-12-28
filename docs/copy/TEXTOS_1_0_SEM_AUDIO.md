> **28/12/2026, rodada 9:** a última frase do aviso das Fotos mudou no app para "Nós não recebemos as suas fotos." / "We don't receive your photos." (`InfoPlist.xcstrings`), porque a conta opcional guarda uma cópia no iCloud da pessoa.

# A 1.0 sem áudio e a importação de álbum (R19)

Redator, 19/12/2026. **Tudo PROVISÓRIO até a Vanessa aprovar.** Base: decisão 46. A 1.0 sai **sem visualizações**: ficam metas, vision board, fotos dela trocando na tela, lembretes e widget. Busquei no `Localizable.xcstrings`, no código das telas (`Screens/`, `Shared/`), no Core (`Notifications.swift`) e nos documentos de `docs/copy/`.
"sai" = o elemento é escondido (decisão 46: o código fica guardado para a 1.1). Quem troca no app é o Programador.
**Sem pergunta na tela:** o texto atual do lembrete diário termina em pergunta e muda.

## 1. Troca de textos, onde fica

| # | Onde fica | Texto atual (PT-BR / EN) | Texto novo (PT-BR / EN) |
|---|---|---|---|
| 1 | Barra de abas (`TabBar.swift`) | Ouvir / Listen | **sai** (a aba some; ficam Metas, Murais e Você) |
| 2 | Aba Murais: botão do topo (`Murais.swift`) | Ritual da manhã · 5 min / Morning ritual · 5 min | **sai** |
| 3 | Aba Metas: botão ao lado de "Gerar murais" (`Goals.swift`) | Ouvir 7 min / Listen 7 min | **sai** (fica só "Gerar murais", em largura inteira) |
| 4 | Tela do 1º mural no fim do onboarding (`Onboarding.swift`) | Ouvir visualização · 3 min / Play visualization · 3 min, e o link Ouvir depois / Listen later | **Continuar / Continue** (um botão só, sem o link) |
| 5 | Pedido de lembretes (`Permissions.swift`) | Um lembrete por dia com o mural, o seu passo de hoje e a visualização. / One reminder a day with your board, today's step and your visualization. | **Um lembrete por dia com o seu mural e o seu passo de hoje.** / **One reminder a day with your board and today's step.** |
| 6 | Linha dos horários (`Permissions.swift`) | Mural novo + visualização / New board + visualization | **Mural novo e passo do dia** / **New board and today's step** |
| 7 | Aviso diário, título (`Notifications.swift`) | Seu mural de hoje / Today's board | = |
| 8 | Aviso diário, corpo (`Notifications.swift`) | Uma imagem nova do seu mural de {área} está na sua tela. Quer viver isso numa visualização? / A new image from your {area} board is on your screen. Want to live it in a visualization? | **Seu mural de {área} tem uma imagem nova. Veja e escolha o seu passo de hoje.** / **Your {area} board has a new image. Take a look and pick today's step.** |
| 9 | Aviso geral, título (`Notifications.swift`) | Seu momento de visualização / Your visualization moment | **Um minuto para o seu mural** / **A minute for your board** |
| 10 | Aviso geral, corpo (`Notifications.swift`) | Reserve alguns minutos para imaginar a vida que você está criando. / Take a few minutes to picture the life you are creating. | **Veja o seu mural e escolha um passo pequeno para hoje.** / **Look at your board and pick one small step for today.** |
| 11 | Widget da tela de bloqueio (`WidgetViews.swift`) | Visualizar 3 min / Visualize 3 min | **Passo de hoje** / **Today's step**, com o próximo passo da meta de foco (decidido pelo Gerente) |
| 12 | Tela de bloqueio de exemplo, em Você e no guia (`You.swift`) | Visualizar · 3 min / Visualize · 3 min | **sai** (fica só a pílula da meta) |
| 13 | Você: linha da voz (`You.swift`) | Minha voz · 3 gravações / My voice · 3 recordings | **sai** |
| 14 | Você: linha do iCloud (`You.swift`) | iCloud · Em breve / Coming soon | **sai** (decisão 46) |
| 15 | Texto do 'plano provisório' do player | Áudio provisório / Temporary audio | **sai** (só existe no player) |
| 16 | Frase de exemplo do onboarding (`Onboarding.swift`) | Meditar todo dia / Meditate every day | = (é uma meta de exemplo, não é o recurso) |
| 17 | Textos dos acessos (`TEXTOS_ACESSOS.md`) | Seção 3, Microfone | **fica guardada para a 1.1**; o Info.plist não pede microfone |
| 18 | Política de privacidade (`POLITICA_PRIVACIDADE.md`) | "Não usa o microfone [CONFIRMAR]" e a nota 2 | **sai** (feito neste item) |
| 19 | Rótulo da loja (`PRIVACIDADE_LOJA.md`) | Item 4: microfone | **atualizado** (feito neste item) |

Não achei texto de visualização ou áudio na biblioteca de personalização (`conteudo/biblioteca/`). Os "rituais" e "ouvir" que existem lá são hábitos de vida ("ouvir com paciência", "pequenos rituais da casa"), não o recurso de áudio.
`FRASE_ESSENCIA.md`, `FRASE_PRIVACIDADE.md`, `TEXTOS_REVISAO_SEMANA.md` e `TEXTOS_4E.md` não citam áudio.

## 2. Pedido de acesso às fotos (Info.plist)

Vale para `NSPhotoLibraryUsageDescription` **e** `NSPhotoLibraryAddUsageDescription`. Dizem: lê o álbum que a pessoa escolher, cria o álbum "Lumea" e o app não envia nada para fora.

| | Texto |
|---|---|
| PT-BR | O Lumea lê o álbum que você escolher, para usar essas fotos nos seus murais, e cria o álbum “Lumea” com os murais para a tela de bloqueio. O app não envia nada para fora do iPhone. |
| EN | Lumea reads the album you choose, to use those photos in your boards, and creates a “Lumea” album with your boards for your Lock Screen. The app doesn't send anything off your iPhone. |

**Tela própria antes do aviso (substitui a da seção 1 de `TEXTOS_ACESSOS.md`):**

| | Título | Frase | Botão |
|---|---|---|---|
| PT-BR | Suas fotos nos murais | Para usar o seu álbum e trocar a tela de bloqueio, o Lumea precisa de acesso às suas fotos. | Continuar |
| EN | Your photos in your boards | To use your album and rotate your Lock Screen, Lumea needs access to your photos. | Continue |

**Se recusar** (é o mesmo estado "acesso negado" da seção 3 abaixo).

## 3. Textos da importação de álbum

| Onde | PT-BR | EN |
|---|---|---|
| Botão / linha | Importar um álbum | Import an album |
| Progresso | Importando {N} de {M} | Importing {N} of {M} |
| Álbum ligado | Álbum ligado: {nome} | Album linked: {nome} |
| Linha de apoio do álbum ligado | Fotos novas no álbum entram sozinhas quando você abre o app. | New photos in the album join on their own when you open the app. |
| Botão para soltar | Desligar | Turn off |
| Linha de apoio do "Desligar" | As fotos já importadas continuam no app. Tire cada uma em Suas fotos. | Photos already imported stay in the app. Remove each one in Your photos. |
| Teto de 300 fotos | O limite é de 300 fotos por álbum. Entraram as 300 mais recentes. | The limit is 300 photos per album. The 300 most recent were imported. |
| Acesso limitado | Você permitiu só algumas fotos. Para importar o álbum inteiro, permita todas em Ajustes. | You've allowed only some photos. To import the whole album, allow all photos in Settings. |
| Botão do acesso limitado ou negado | Abrir Ajustes | Open Settings |
| Acesso negado | Sem acesso às fotos, não dá para importar um álbum. Você ainda pode escolher fotos avulsas. | Without photo access, an album can't be imported. You can still pick single photos. |
| Ação em lote na conferência | Mudar área | Change area |
| Terminou | {N} fotos importadas | {N} photos imported |

Observações:
- "Turn off" e não "Unlink": igual ao PT, curto, e o botão do iOS tem o mesmo padrão.
- O teto de 300 diz quais entram: as 300 mais recentes (decisão do Gerente, 19/12/2026).
- Nenhuma frase é pergunta.
- "Mudar área" serve para as duas telas: foto avulsa e lote.

## 4. Política e rótulo da loja

Feito nos arquivos, neste mesmo commit:
- `POLITICA_PRIVACIDADE.md` (PT e EN): a seção "Fotos" agora diz que o app lê o álbum escolhido; a linha do microfone e a nota 2 saíram; entrou o parágrafo do álbum ligado.
- `PRIVACIDADE_LOJA.md`: a linha de fotos inclui a leitura do álbum escolhido; a de áudio fala em "sem gravação"; o item 4 (microfone) saiu da lista de pontos. **O rótulo continua "Dados não coletados".**

## Dúvidas para o Gerente

Respondidas pelo Gerente em 19/12/2026 (teto: as 300 mais recentes; widget: "Passo de hoje"). Resta:

1. Na tela de bloqueio de exemplo, tire o "Visualizar · 3 min" de todas as fotos de demonstração.
