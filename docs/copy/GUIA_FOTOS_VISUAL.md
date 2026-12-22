# Passo a passo visual das fotos (R18, reescrito na R22.3)

Redator, 21/12/2026. **PROVISÓRIO até a Vanessa aprovar.** Base: decisões 44, 46 e 51 e `pedidos/REDATOR.md` (R22.3). Complementa `docs/copy/GUIA_FOTOS.md`. Agora são **4 telas curtas** que a pessoa passa com o dedo, cada uma com uma ilustração, um título de até 5 palavras e uma linha de até 120 caracteres. A Vanessa achou o trecho do Pinterest confuso e sentiu falta de saber como trazer as fotos: por isso o guia começa em "como juntar" e termina em "como escolher para os murais".

> **No app desde 23/12/2026 (rodada 8b, decisão 54), com 3 telas.** A tela 4 saiu: a pergunta "Nos seus murais" já vem logo depois da escolha do álbum. O guia não abre mais sozinho depois do início; as mesmas 3 páginas ficam dentro da tela "Traga o seu álbum".
>
> **Nomes conferidos em 22/12/2026**, sem [conferir]:
> - Pinterest no iPhone: abrir o Pin, tocar em ••• no canto superior direito e em "Baixar imagem" ("Download image"). Nem todo Pin deixa baixar. Fonte: help.pinterest.com/pt-br/article/download-an-image.
> - Fotos no iOS 27: Coleções > Álbuns > + > "Novo Álbum" > dar nome e adicionar fotos > "Criar". Fonte: manual do iPhone, support.apple.com/pt-br/guide/iphone/iphc0fc668ab/27/ios/27.

Regras seguidas:
- Ensina só o **"Baixar imagem" do próprio Pinterest**, uma imagem por vez, ou um print, ou fotos que a pessoa já tem. **Não cita nem sugere site, app ou serviço que baixe a pasta inteira, nem diz de onde veio um .zip.** Motivo: esses serviços copiam o conteúdo do Pinterest de forma automática, o que os termos do Pinterest não permitem, e a Apple pode recusar um app que leve a pessoa a baixar conteúdo de outro serviço sem autorização dele (regra 5.2.3). O "Baixar imagem" é do próprio Pinterest.
- Sem pergunta na tela. Sem culpa. Ilustrações genéricas, **sem marca, sem logotipo do Pinterest e sem rostos**: o Programador desenha telas simples, não cópias dos apps.
- **[conferir]** marca nome de botão do iPhone ou do Pinterest que eu não pude ver daqui.
- Nenhum texto diz em que tocar no aviso de acesso do iPhone.

## Tela 1

| | Título | Linha |
|---|---|---|
| PT-BR | Junte suas inspirações | No Pinterest, abra a imagem, toque em ••• e em “Baixar imagem”. [conferir] |
| EN | Gather your inspiration | On Pinterest, open the image, tap ••• and “Download image”. [conferir] |

**Ilustração:** Imagem aberta num app genérico, com três pontinhos no canto e uma seta para baixo que leva a um ícone de celular.

**Linha extra, em letra menor, na mesma tela:**
- PT-BR: Também vale um print ou uma foto que você já tem.
- EN: A screenshot or a photo you already have works too.
- Ilustração da linha extra: Um celular com um print e uma foto de paisagem lado a lado.

## Tela 2

| | Título | Linha |
|---|---|---|
| PT-BR | Crie um álbum no Fotos | Em “Álbuns”, toque em “+” e em “Novo Álbum”. [conferir] |
| EN | Create an album in Photos | Under “Albums”, tap “+” and “New Album”. [conferir] |

**Ilustração:** Tela genérica do app Fotos com o botão “+” no topo e um álbum novo chamado “Vision Board” vazio.

**Linha extra, em letra menor, na mesma tela:**
- PT-BR: Para escolher várias de uma vez, arraste o dedo sobre elas. [conferir]
- EN: To pick many at once, drag your finger across them. [conferir]
- Ilustração da linha extra: Grade de miniaturas com um dedo deslizando e as miniaturas ficando marcadas.

## Tela 3

| | Título | Linha |
|---|---|---|
| PT-BR | No Lumea, escolha o álbum | Toque em “Escolher um álbum” e selecione o Vision Board. |
| EN | In Lumea, pick the album | Tap “Choose an album” and select Vision Board. |

**Ilustração:** Lista de álbuns com “Vision Board” marcado e, embaixo, miniaturas com um rótulo de área em cada uma.

**Linha extra, em letra menor, na mesma tela:**
- PT-BR: Fotos que você puser no álbum depois entram sozinhas quando o app abre.
- EN: Photos you add to the album later join on their own when the app opens.
- Ilustração da linha extra: Uma foto nova caindo no álbum, com uma seta curva até o mural.

## Tela 4

| | Título | Linha |
|---|---|---|
| PT-BR | Escolha quais fotos usar | Em “Nos seus murais”, escolha “Só as minhas fotos” ou “As minhas e as do Lumea”. |
| EN | Choose which photos to use | Under “In your boards”, pick “Only my photos” or “Mine and Lumea's”. |

**Ilustração:** Duas opções lado a lado: um mural só com fotos variadas (marcado) e outro com algumas fotos marcadas como “Lumea”.

## Fim do passo a passo

| | Frase final (embaixo da tela 4) | Botão |
|---|---|---|
| PT-BR | Seu mural é pessoal: use imagens suas ou que você tem o direito de guardar para você. | Escolher um álbum |
| EN | Your board is personal: use your own images, or ones you're allowed to keep for yourself. | Choose an album |

O botão leva a “Escolher um álbum” (importação). No fim da tela 4 há também o link para o guia da tela de bloqueio: “Ver a tela de bloqueio” / “See the Lock Screen steps”.

## Para o Programador

- 4 telas, deslizando para o lado, com a barra de pontinhos. A **linha extra** das telas 1, 2 e 3 é opcional para o desenho: se não couber, fica só a linha principal.
- O botão final e a tela 3 usam o mesmo nome da tela 7 do onboarding: “Escolher um álbum”.
- Títulos e linhas: título de até 5 palavras; linha de até 120 caracteres (conferi a contagem por script).
- Os rótulos entre aspas (“Baixar imagem”, “Novo Álbum”, “Escolher um álbum”, “Nos seus murais”) são os botões reais; os do iPhone e do Pinterest ainda precisam de conferência **[conferir]**, em PT-BR e EN.
- Mudanças em relação à versão de 5 telas: saiu a tela “Pasta no Pinterest” (virou parte da tela 1), saiu a linha do .zip, e entrou a escolha “Só as minhas fotos / As minhas e as do Lumea” (item 71).
