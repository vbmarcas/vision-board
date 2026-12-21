# Banco de imagens: de onde vêm as fotos dos concorrentes e que licença precisamos

Documento interno. Cita concorrentes pelo nome; nada daqui vai para app, loja, site ou anúncio.

Data: 10/12/2026. As licenças foram lidas nas páginas oficiais nesse dia. Esta é uma leitura dos termos, não um parecer.

## Em uma linha

As fotos "reais" dos concorrentes vêm de bancos gratuitos, e o caso visto é o **Unsplash**. Esses bancos permitem uso comercial grátis num app pago. Mas as regras da **API** deles proíbem "app de papel de parede" e exigem crédito ao fotógrafo e foto servida pelo servidor deles. O nosso recurso de exportar o mural como papel de parede é exatamente o ponto sensível. **Antes de construir, peça confirmação por escrito ao Unsplash.**

## 1. De onde vêm as imagens dos concorrentes

| App | Origem das fotos | Selo |
|---|---|---|
| Vision Board++ | Menu "Adicionar" com rolo da câmera, **"Biblioteca Unsplash"**, Google, frases. Busca por tema (Saúde, Casa, Viagem...), com o **nome do fotógrafo em cada foto** | Visto no iPhone, 10/12 (telas vb_009, vb_020) |
| Vision Board & Goal Tracker | O modelo "2026" já vem com fotos de estilo Pinterest. **Não dá para saber a origem pelas telas**: elas não mostram crédito | Visto; origem não confirmada |
| Myla | Só fotos do rolo da câmera (até 20) | Visto no iPhone |

O crédito do fotógrafo em cada foto é a assinatura da API do Unsplash, que exige esse crédito.

## 2. Bancos gratuitos

### Unsplash ([licença](https://unsplash.com/license), [termos da API](https://unsplash.com/api-terms), [diretrizes](https://help.unsplash.com/en/articles/2511245-unsplash-api-guidelines))

**Pode:**
- uso comercial, grátis;
- não precisa de autorização.

**Não pode, pela licença:**
- vender a foto sem modificação significativa;
- "compilar imagens do Unsplash para replicar um serviço parecido ou concorrente".

**Regras da API**, que é como o concorrente faz:
- **A foto é servida pelo endereço do Unsplash** ("hotlinking"). Baixar e guardar no nosso app ou servidor descumpre o termo. **Logo, não dá para embutir no app um pacote de fotos offline vindo da API.**
- **Crédito em toda exibição:** "Foto de [fotógrafo] no Unsplash", com link para o perfil e parâmetros de origem no link.
- **Avisar o Unsplash quando a pessoa escolhe a foto.** A chamada de "download" é obrigatória, e o próprio exemplo deles é "quando a pessoa usa a foto como fundo do quadro".
- **Proibido replicar a experiência central do Unsplash.** O texto cita "clientes não oficiais, **aplicativos de papel de parede**". O exemplo permitido é um quadro estilo Trello que escolhe fundo do Unsplash. O proibido é "um app de papel de parede que devolve fotos do Unsplash para baixar". A recomendação deles é integrar o Unsplash "dentro de um app que oferece mais valor que só a integração" e **mandar e-mail antes, se houver dúvida**.
- **Limites de uso:**
  - 50 pedidos por hora no modo de teste e 1.000 por hora depois da aprovação de produção;
  - a imagem em si não conta no limite;
  - a chave fica no nosso servidor, e o usuário não cria conta.
- **Taxa:** podem cobrar uma "taxa de tecnologia" de algumas empresas, mas só depois de avisar por escrito.
- **Responsabilidade:** nós indenizamos o Unsplash por reclamação de terceiros, inclusive **direito de imagem**. Não há garantia de autorização de modelo para pessoas nas fotos.

### Pexels ([licença](https://www.pexels.com/license/), [termos](https://www.pexels.com/terms-of-service/), [API](https://www.pexels.com/api/documentation/))

**Pode:**
- uso comercial, grátis;
- sem crédito obrigatório na licença.

**Não pode:**
- vender ou distribuir a foto "isolada", e a definição cita expressamente **papel de parede**;
- redistribuir em plataformas de foto ou de papel de parede.

**Regras da API:**
- mostrar link visível para o Pexels;
- é proibido **"disponibilizar o conteúdo do Pexels como app de papel de parede"**.

**Pior encaixe para nós.**

### Pixabay ([licença](https://pixabay.com/service/license-summary/), [termos](https://pixabay.com/service/terms/), [API](https://pixabay.com/api/docs/))

Mesmas regras de "isolada", com papel de parede citado, e de "serviço concorrente".

**Regras da API:**
- **é proibido usar o endereço deles de forma permanente**: é preciso baixar para o nosso servidor;
- crédito onde os resultados aparecem;
- cópia em massa só com permissão.

**Qualidade:** a resolução padrão é de 1280 px, curta para papel de parede de iPhone, e a maior exige aprovação.

## 3. Bancos pagos (Adobe Stock, iStock, Shutterstock)

**Adobe Stock e iStock** proíbem, na licença padrão, o seguinte:
- distribuir a foto como arquivo isolado;
- usar em **"modelos" (templates) ou produtos em que a imagem é o valor principal**;
- usar de forma que **outros possam baixar ou extrair** a foto.

O iStock também proíbe, sem licença estendida, guardar a foto num servidor acessado por vários usuários. A licença estendida do iStock parece cobrir "apps móveis e modelos eletrônicos". Isso é **não conferido**: li só um resumo da página.

**Shutterstock e Envato:** as páginas bloquearam a leitura automática, então estão **não conferidas**.

**Conclusão:** banco pago, para um app que deixa a pessoa exportar a foto, quase sempre exige **licença estendida por foto**, o que fica caro para centenas de fotos. Não compensa no v1.

## 4. A regra que pesa em todos: "foto isolada" × "obra nova"

Os termos separam duas coisas:
- **Foto isolada:** a foto como está, só recortada ou com filtro. Distribuir como papel de parede é proibido.
- **Obra nova:** a foto combinada com outros elementos. É permitida.

O nosso mural, com várias fotos, frases e moldura, é **obra nova**. O risco está em dois casos:
- **mural de uma foto só**, exportado como papel de parede;
- o **Photo Shuffle** com cada foto separada no álbum, que entrega fotos isoladas.

Regras de produto que diminuem o risco (proposta):
1. O papel de parede exportado é sempre **o mural composto**, com layout, frase e moldura, nunca a foto de banco sozinha.
2. No Photo Shuffle, foto de banco entra **sempre composta** com a frase ou a meta da pessoa. Foto da própria pessoa pode ir pura.
3. **Crédito do fotógrafo** na hora de escolher a foto e numa tela "Créditos das fotos" do mural.
4. **Nenhuma foto de banco em loja, site ou anúncio.** Nas capturas da loja, só fotos nossas ou com autorização de modelo.

## 5. Recomendação

**Para a busca de fotos dentro do app:** **Unsplash pela API**, como o concorrente faz, com as regras da seção 4. Mas só depois de **um e-mail ao api@unsplash.com** descrevendo o app e perguntando expressamente sobre a exportação do mural como papel de parede e o Photo Shuffle. Rascunho abaixo. Sem um "ok" por escrito, a aprovação de produção pode ser recusada e o app perde a busca depois de pronto.

**Para o que precisa funcionar sem internet:** um **pacote inicial nosso, de 60 a 120 imagens**. Ele serve para:
- o onboarding;
- o widget no primeiro minuto;
- os modelos de mural.

As fotos do Unsplash não podem ir embutidas. Três jeitos de ter esse pacote, em ordem de segurança jurídica:
- A) **Fotos encomendadas a um fotógrafo**, com cessão de direitos e autorização de modelo. É o mais seguro e serve também para loja e anúncios.
- B) **Imagens geradas por IA uma vez e curadas**, sem rosto, com licença comercial do provedor.
- C) Fotos de banco pago com licença estendida, conferindo a licença de cada uma.

## Rascunho do e-mail ao Unsplash (você envia, se aprovar)

**Enviado em 12/12/2026** para api@unsplash.com, da conta da Vanessa, assinado "Vanessa Batista". Aguardando resposta. Decisão 42: na 1.0 a fonte principal é o pacote próprio; o Unsplash fica para depois, se aprovarem.

```
To: api@unsplash.com
Subject: API use case check before integration – vision board app (iOS)

Hi Unsplash team,

We are building a paid iOS app for vision boards and goal planning. Users create
personal boards that combine their own photos, text (goals, affirmations) and a
layout, linked to goals and daily actions. We would like to let users search
Unsplash inside the board editor, the same way a board background picker works.

How we plan to comply: hotlinked photo.urls with ixid kept; photographer and
Unsplash credited with UTM links when browsing and in a "Photo credits" screen
on each board; download endpoint triggered when a user adds a photo to a board;
API key kept on our server; no Unsplash photos bundled in the app, sold, or used
in our store listing or ads.

Two questions before we build:
1. Users can save their finished board (a composed image with several photos,
   text and layout) as a phone wallpaper. Is that acceptable, given that we never
   export a single unaltered Unsplash photo?
2. iOS "Photo Shuffle" wallpapers need an album of images. We would add composed
   images (an Unsplash photo combined with the user's goal text and frame), never
   the original file. Is that acceptable?

Thank you,
<nome>
```

## Custo do pacote inicial próprio (60 a 120 imagens, para usar sem internet)

| Caminho | Custo estimado | Observação |
|---|---|---|
| Gerado por IA uma vez e curado | **US$ 5 a 20 no total.** Conta: 120 imagens × ~3 tentativas × US$ 0,015–0,05 por imagem (preços da pesquisa de 09/12) | Mais barato. Sem rosto reconhecível. Conferir a licença comercial do provedor |
| Fotógrafo encomendado (1 ou 2 diárias, com modelos e autorização de imagem) | **Estimativa minha, não pesquisada:** alguns milhares de reais | Mais seguro; também serve para a loja e os anúncios. Pedir orçamento |
| Banco pago com licença estendida | Preço **não conferido** | Para centenas de fotos, tende a ser o mais caro |

## Modelo de separação de fotos

O app separa as fotos da pessoa por área com o **SigLIP 2** da Google (decisão 48). Ele roda dentro do iPhone, sem internet e sem custo.

| O quê | Detalhe |
|---|---|
| Modelo | `google/siglip2-base-patch16-256`, do Hugging Face ([página](https://huggingface.co/google/siglip2-base-patch16-256)) |
| Autor | Google (artigo "SigLIP 2", 2025; código em [big_vision](https://github.com/google-research/big_vision)) |
| Licença | **Apache 2.0** ([texto](https://www.apache.org/licenses/LICENSE-2.0)): uso comercial livre, grátis, sem royalty |
| O que vai no app | Só o codificador de imagem, convertido para Core ML (`SigLIPImagem.mlpackage`), talvez com pesos em 8 bits, e os vetores das nossas frases (`areas_siglip.json`) |

**O que a Apache 2.0 pede de nós:**
- uma cópia da licença junto com o app: a tela de créditos mostra o texto curto abaixo, com o link para a licença;
- avisar que o modelo foi modificado: convertido para Core ML e, se for o caso, reduzido para 8 bits;
- não usar a marca Google para promover o app. O nome só aparece no crédito.

A licença não pede crédito em cada uso, nem dá garantia.

**Texto curto para a tela de créditos do app:**

PT-BR:
> Separação de fotos por área: SigLIP 2, da Google (google/siglip2-base-patch16-256), sob a Licença Apache 2.0. Modelo convertido para Core ML pela Lumea. Licença: apache.org/licenses/LICENSE-2.0

EN:
> Photo sorting by area: SigLIP 2 by Google (google/siglip2-base-patch16-256), under the Apache License 2.0. Model converted to Core ML by Lumea. License: apache.org/licenses/LICENSE-2.0
