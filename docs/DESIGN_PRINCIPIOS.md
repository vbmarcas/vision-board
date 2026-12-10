# Princípios de design: premium, limpo, sem "cara de IA"

Origem: Vanessa, em 10/12/2026: "tá com o maior carão de aplicativo feito por Vibe Code [...] quero [...] mais premium, intuitivo e clean, de alto padrão."

## O que fazia parecer amador (não repetir)

- Blocos pastel coloridos, cada um com ícone + rótulo.
- Rótulos em MAIÚSCULAS espaçadas por toda parte.
- Tudo dentro de cartões com borda.
- Fonte Inter em tudo.
- Painel de "especificação" com amostras de cor ao lado da tela.

Esses são sinais apontados por designers como típicos de interface gerada por IA. Fontes:
- [Fountain Institute](https://www.thefountaininstitute.com/blog/signs-vibe-coded-ui)
- [Refero: anti AI slop](https://raw.githubusercontent.com/referodesign/refero_skill/f78b4eccf112d7a179b92afeafdd7e8684560ac2/references/anti-ai-slop.md)
- [Expo](https://expo.dev/blog/how-to-apply-professional-design-principles-in-ai-app-development)

## Regras

1. **A foto manda.** Um vision board é imagem: fotos grandes, sangradas ou em mosaico, e pouca moldura ao redor.
2. **Espaço vazio é luxo.** Uma prioridade por tela, nada apertado. Fontes: [Glance](https://thisisglance.com/blog/the-psychology-of-luxury-app-design-and-why-it-matters), [Affective](https://weareaffective.com/learning-centre/what-makes-a-mobile-app-feel-premium-and-exclusive).
3. **Duas fontes no máximo.** Uma de título com personalidade e uma de texto. No iPhone, o texto corrido é a fonte do sistema (SF Pro).
4. **Uma cor de destaque só**, usada com parcimônia. O resto são tons neutros.
5. **Menos cartões.** Separar por espaço e linha fina, e não por caixas.
6. **Ícones finos e consistentes** (SF Symbols no app real), nunca emoji.
7. **Afirmação é tipografia.** Ela vai em serifa, itálico e grande, sobre a foto.
8. **Padrões nativos do iOS:** título grande, barra de abas e telas em folha (sheets). Intuitivo é parecer com o que a pessoa já usa.
9. **Movimento discreto** (transições suaves, toque com vibração leve). Desempenho também é premium: app que trava parece barato.

## Referências da Vanessa (10/12/2026): 2 apps que ela usa, de espiritualidade e de astrologia

Os dois parecem feitos na mesma plataforma, com estrutura e barra de abas idênticas. **O que vale levar (sem copiar):**
- **Topo com foto que se dissolve no fundo**, com título centralizado, subtítulo e **botão largo**.
- **Fonte sem serifa geométrica e arredondada** (parece Poppins/Montserrat) em toda a interface. A serifa e as letras condensadas ficam **dentro das imagens**: capas e títulos de cartões.
- Títulos de seção em MAIÚSCULAS com uma linha de apoio mais leve embaixo.
- **Cartões verticais em carrossel**, com o texto sobre a foto: uma linha pequena minúscula e uma linha em maiúsculas.
- **Barra de abas flutuante, de vidro**, e botões redondos de vidro no topo. É o padrão do iOS 26 (Liquid Glass), por isso parece nativo.
- **Fotos suaves**, pouco saturadas e com névoa. A fotografia é o que dá o luxo.
- Uma cor de destaque só: dourado/champanhe nos apps dela, **verde-floresta no nosso**.

**Versão aplicada:** OpcaoBClaro, na página de visuais. O botão "Ajustes" (Tweaks) da página troca entre 3 pares de fonte:
- Jost + Instrument Serif;
- Poppins + Cormorant;
- Montserrat + Playfair.

No app de verdade, a alternativa nativa e gratuita é SF Pro + New York, as fontes da própria Apple.
