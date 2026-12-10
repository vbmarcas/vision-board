# O papel de parede pode mudar sozinho? (10/12/2026)

Pergunta da Vanessa: "ficar mudando, então, o wallpaper da pessoa. Sozinho. É o objetivo. [...] precisa de algum tipo de autorização?"

## Resposta curta

- **Nenhum app pode trocar o papel de parede por conta própria.** A Apple não oferece esse recurso aos apps. Usar recurso escondido do sistema leva à recusa na loja (diretriz 2.5.1) e fere a regra do projeto de não contornar a Apple.
- **Existem dois caminhos oficiais.** Nos dois, a pessoa liga a função **uma vez** e, depois disso, a troca acontece sozinha todo dia.

## Caminho 1: Photo Shuffle por álbum (tela de bloqueio). Principal.

- O app mantém um álbum nas Fotos com os murais ativos. Ele precisa de acesso às Fotos, pedido na hora (docs/PERMISSOES_IOS.md).
- A pessoa cria **uma vez** uma tela de bloqueio "Embaralhar fotos", escolhe esse álbum e a frequência: diária, de hora em hora, a cada bloqueio ou a cada toque.
- O iPhone troca a imagem sozinho, e o app só renova o álbum. Disponível desde o iOS 17.1.
- **Limite:** o iPhone sorteia a imagem do álbum. Não escolhe "o mural do dia" exato.
- **A provar no aparelho:** se fotos novas do álbum entram sozinhas no sorteio. Os relatos dizem que sim.
- Fontes: [MacRumors](https://www.macrumors.com/how-to/iphone-lock-screen-shuffle-between-photos-album/), [9to5Mac](https://9to5mac.com/2023/10/02/ios-17-1-photo-shuffle-album-feature/).

## Caminho 2: automação do app Atalhos (tela de bloqueio e tela inicial)

- O app oferece uma ação ao Atalhos chamada "Mural do dia" (recurso oficial, App Intents).
- A pessoa instala **uma vez** um atalho pronto nosso: "todo dia às 6h, pegar o mural do dia e definir como papel de parede".
- Escolhe exatamente o mural do dia e pode trocar a tela inicial também.
- **Limites:**
  - a pessoa precisa desligar "Perguntar antes de executar" na automação ([guia Apple](https://support.apple.com/en-ca/guide/shortcuts/apd690170742/9.0/ios/26));
  - há relatos de a ação "Definir papel de parede" falhar no iOS 18 ([Apple Discussions](https://discussions.apple.com/thread/255761645)).
- Por isso fica como **opção avançada**, e não como caminho principal. Testar no aparelho com o iOS atual.

## Autorizações

| Caminho | O que a pessoa autoriza | Autorização da Apple |
|---|---|---|
| Photo Shuffle | Acesso às Fotos (álbum do app) | Nenhuma especial |
| Atalhos | Nenhum acesso do app. Só instalar o atalho e desligar "perguntar antes" | Nenhuma especial |

## No app

- No onboarding e na aba Murais, um passo guiado "Coloque seus murais na tela de bloqueio" (cerca de 1 minuto, com imagens do passo a passo).
- A tela inicial do iPhone tem ainda o **widget** com o mural do dia, que muda sozinho e não pede nada.
