# Pedido atual ao Pesquisador (Lumea)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.
- Não faça perguntas na tela: a dona não acompanha esta conversa. Dúvida vai para o relato, com a sua escolha provisória.

Atualizado: 21/12/2026, noite. **Novo agora: P4, pesquisa dos passos práticos por área (decisão 51).** P1 a P3 (fotos) estão entregues.

## Contexto

- **App:** Lumea, nome de trabalho. É um app iOS de vision board, metas e visualizações em áudio. A dona, Vanessa, é advogada (marcas) e não programa. O Gerente fala com ela; você fala só com o Gerente, pelo relato.
- **O problema:** hoje os murais do app mostram só fundos coloridos que guardam o lugar das fotos. Não existe nenhuma imagem de verdade no app.
- **O que ela quer:** imagens prontas por área da vida, "o mais próximo de ficar algo real e não realmente de IA", no estilo de um material de uma aula que ela fez. Os prints desse material, só como referência de estilo, ficam em:
  - `C:\Users\vanes\.claude\uploads\40cdab62-5cda-4f28-a6d3-5e93b1e3fd9e\2c7f3f42-image.png`
  - `C:\Users\vanes\.claude\uploads\40cdab62-5cda-4f28-a6d3-5e93b1e3fd9e\ed05ca0e-image.png`
  - `C:\Users\vanes\.claude\uploads\40cdab62-5cda-4f28-a6d3-5e93b1e3fd9e\63cd5aeb-image.png`
  - `C:\Users\vanes\.claude\uploads\40cdab62-5cda-4f28-a6d3-5e93b1e3fd9e\e41bb661-image.png`
  - `C:\Users\vanes\.claude\uploads\40cdab62-5cda-4f28-a6d3-5e93b1e3fd9e\065bdb3b-image.png`
- **Nenhuma imagem desse material entra no app nem na sua seleção.** É um produto pago. Use só o estilo e as categorias. Não procure essas mesmas fotos e não reproduza composições específicas delas.
- **Ler antes:**
  - `DECISOES.md`, sobretudo as 11, 26, 42 e 43;
  - `docs/IA_CONTRATO.md`, seção "Subtemas de imagem": a lista de áreas e subtemas que você segue;
  - `docs/IMAGENS_LICENCAS.md`.

## O estilo (tirado dos prints)

- Luz quente e suave: dourado, contraluz, pôr do sol, brilho na água, bokeh.
- Tons neutros e terrosos (bege, creme, areia, oliva) e, na espiritualidade, lilás e azul do céu ao entardecer.
- Pessoas sem rosto reconhecível: mãos, costas, silhuetas, gente de longe ou desfocada, movimento.
- Objetos e cenas com cara de foto de revista: comida em louça clara vista de cima, tapete de ioga, xícara entre as mãos, natureza.
- **Fora:** cara de banco de imagem de propaganda (sorriso posado, escritório corporativo azul, fundo branco de estúdio), rosto nítido de frente, marca ou logo visível, texto escrito na foto, imagem feita por IA ou com cara de IA, nudez.
- Prefira foto vertical (retrato). Horizontal só se for muito boa.

## Fontes permitidas

1. **Pexels** (pexels.com) e **Unsplash** (unsplash.com), pela licença gratuita de cada um.
   - No Unsplash, **nunca** foto "Unsplash+" (é paga e tem outra licença) nem resultado patrocinado (iStock).
   - Licenças lidas pelo Gerente em 14/12/2026: uso comercial e em app permitidos; proibido vender a foto sem alteração, repassar em plataforma de papel de parede e, no Unsplash, montar serviço parecido. O app usa cada foto só dentro de um mural montado.
2. **Fé cristã (`spirituality.faith`):** pinturas clássicas em domínio público de acervo aberto de museu (The Met Open Access, National Gallery of Art Open Access, Rijksmuseum). Só obras com a marcação de domínio público ou CC0 na página da obra.
3. **Nenhuma outra fonte**: nada de Pinterest, Instagram, Google Imagens, Freepik, Pixabay ou site sem licença clara.

## Item P1: piloto de 3 áreas

**Áreas do piloto** (a Vanessa valida o estilo antes das outras 7):
- `health_body` (saúde e corpo): `food`, `movement`, `rest`, `energy`;
- `spirituality` (espiritualidade): `meditation`, `nature`, `gratitude`, `yoga`, `faith`;
- `finances` (finanças, com o clima de "prosperidade" do material): `savings`, `investing`, `freedom`, `business`.

**O que fazer:**
1. Para cada um dos 13 subtemas, escolha **6 candidatas** (78 no total). Varie dentro do subtema: perto e longe, objeto e paisagem, claro e escuro.
2. Baixe uma **miniatura** de cada candidata (lado maior de 600 px, JPEG) para `C:\apps\vision-board\.tmp\imagens-piloto\`, com o nome `<area>.<subtema>-<n>.jpg` (exemplo: `health_body.food-1.jpg`).
   - Baixe só das páginas oficiais de Pexels, Unsplash ou do museu.
   - A pasta `.tmp` fica fora do git. **Não ponha nenhuma imagem dentro do repositório** e não baixe a foto em tamanho cheio: isso só depois da aprovação dela.
3. Monte a página de escolha `C:\apps\vision-board\.tmp\imagens-piloto\index.html`:
   - um único arquivo HTML que abre no celular, com as miniaturas da mesma pasta (caminho relativo, sem nada carregado da internet);
   - agrupada por área e subtema, com título em português ("Saúde e corpo · Alimentação");
   - cada foto com um **número curto e único** (S1, S2… para saúde; E1… espiritualidade; F1… finanças), visível embaixo da foto, para ela responder "aprovo S1, S4, E7";
   - embaixo do número, em letra pequena: a fonte (Pexels, Unsplash ou o museu) e o nome do autor;
   - fundo claro, fotos grandes, sem texto de instrução além de uma linha no topo: "Responda com os números das fotos que você aprova."
4. Escreva a lista `C:\apps\vision-board\docs\imagens\PILOTO_CANDIDATAS.md` com uma linha por foto:
   - número, área, subtema;
   - fonte, autor, link da página da foto, licença (como está escrita na página);
   - uma frase curta dizendo por que ela combina com o estilo.

**Pronto quando:**
- as 78 miniaturas estão na pasta, a página abre e mostra todas, e a lista tem 78 linhas;
- toda foto tem link de página oficial e licença conferida na própria página;
- nenhuma é "Unsplash+", patrocinada, feita por IA, com rosto nítido, marca ou texto.

## Regras

- Nunca inclua senhas, tokens, chaves, certificados ou dados pessoais no repositório. Não crie conta em nenhum site e não use chave de API: só as páginas públicas.
- Não altere código do app, `DECISOES.md`, `DIARIO.md` nem os outros pedidos.
- Não faça commit nem envie nada ao GitHub. O Gerente revisa e envia.
- Se um subtema não tiver 6 fotos boas nas fontes permitidas, entregue as que tiver e diga no relato o que faltou e por quê. Não complete com foto fraca.
- Se achar que algum subtema só se resolve com IA (por exemplo, aura e energia), não gere nada: diga no relato.

## Item P2: trocar Reserva e Fé (14/12/2026)

P1 entregue e revisado. A Vanessa olhou a página e pediu duas trocas, com estas palavras:
- Finanças: "essas moedas eu acho que não fez muito sentido ali, essas fotos que é só as moedas, veja algo que faça mais sentido."
- Espiritualidade: "só tem arte, não tem como colocar algo mais de Jesus, assim, de anjos, algo nesse sentido."

**P2a · `finances.savings` (Reserva e organização): 6 fotos novas no lugar de F1 a F6.**
- Fica **fora**: moeda, pilha de moedas, cofrinho, nota de dinheiro e pote de moedas.
- A ideia é a sensação de ter reserva e a vida em ordem, no clima de "prosperidade" dos prints: luz dourada e brilho. Exemplos (escolha o que ficar bonito):
  - mãos escrevendo num caderno ou planner com café, em luz quente;
  - casa arrumada e calma;
  - pessoa tranquila na varanda ou na janela;
  - chave na mão, porta se abrindo;
  - mãos em concha recebendo luz;
  - mesa organizada com flores.
- Números novos: **F25 a F30**. Arquivos `finances.savings-7.jpg` a `-12.jpg`.

**P2b · `spirituality.faith` (Fé): 12 candidatas novas no lugar de E25 a E30**, mais claras que as pinturas holandesas:
1. **6 pinturas clássicas claras de Jesus e de anjos**, em domínio público.
   - Exemplos de estilo: Carl Bloch, William-Adolphe Bouguereau, Bartolomé Murillo nas obras claras, Rafael.
   - Fontes: os museus da lista de cima e, só para pinturas com mais de 100 anos, o **Wikimedia Commons**, quando a página do arquivo marcar "Public domain" ou "PD-Art". Anote a marcação exata.
2. **6 fotos reais** do Pexels, no estilo dos prints:
   - estátua de anjo ou de Jesus em luz suave;
   - cruz no pôr do sol;
   - Bíblia aberta com luz;
   - mãos em oração com terço;
   - pomba na luz;
   - vitral ou interior de igreja iluminado.
- Fica **fora**:
  - o **Cristo Redentor** do Rio (a imagem tem direitos reivindicados pela Arquidiocese do Rio);
  - pinturas e ilustrações modernas, de artista vivo ou morto há menos de 70 anos;
  - imagem feita por IA;
  - rosto nítido em foto. Em pintura clássica, rosto pode.
- Números novos: **E31 a E42**. Arquivos `spirituality.faith-7.jpg` a `-18.jpg`.

**Depois:**
- Tire da página `index.html` as fotos antigas F1 a F6 e E25 a E30, e entre com as novas nos mesmos grupos.
- Na lista `docs/imagens/PILOTO_CANDIDATAS.md`, marque as antigas como "trocada (P2)", sem apagar, e acrescente as novas.
- Não apague as miniaturas antigas da pasta.
- Valem todas as regras de cima.

**Relato:** acrescente uma seção "P2" ao mesmo relato.

## Item P3: pacote das fotos aprovadas e as outras 7 áreas (14/12/2026)

A Vanessa aprovou todas as 84 fotos da página do piloto ("pode usar essas fotos mesmo"; decisão 44). As fotos marcadas "trocada (P2)" **não** entram.

**P3a · Baixar as 84 aprovadas para o app** (faça primeiro: o Programador espera por elas).
1. Baixe cada foto aprovada **da página oficial** (Pexels, Wikimedia Commons). Para as pinturas da Wikimedia, prefira a cópia do próprio museu, se você conseguir conferir a marcação de domínio público. Se não conseguir, use a cópia do Commons.
2. Salve em `C:\apps\vision-board\App\Lumea\Resources\Imagens\` com o nome `<area>.<subtema>-NN.jpg`, numerado de 01 em diante dentro de cada subtema (exemplo: `health_body.food-01.jpg`).
   - JPEG, sRGB, lado maior com **1600 px**, qualidade perto de 80.
   - **Sem metadados** (EXIF, GPS e o que mais houver): tire tudo.
   - Corte nenhum: a foto inteira.
3. Escreva `C:\apps\vision-board\App\Lumea\Resources\Imagens\manifest.json`, com um objeto por foto: `{"id": "health_body.food-01", "area": "health_body", "subtema": "food", "arquivo": "health_body.food-01.jpg", "fonte": "Pexels", "autor": "...", "pagina": "https://...", "licenca": "...", "numeroNoPiloto": "S1"}`.
   - O `area` e o `subtema` usam exatamente os ids de `docs/IA_CONTRATO.md`.
   - O JSON tem de ser válido.
4. Confira:
   - 84 arquivos e 84 itens no manifest;
   - cada arquivo abre;
   - nenhum tem metadado;
   - o tamanho total. Escreva o número no relato.

**P3b · As outras 7 áreas: página de escolha** (depois da P3a).
- São as áreas `career`, `love`, `family`, `home`, `travel`, `personal_growth` e `leisure`, com os subtemas de `docs/IA_CONTRATO.md`. Escolha **6 candidatas por subtema**.
- Mesmo estilo, fontes e regras do P1. Os prints da aula mostram categorias como "viagem", "relacionamentos conscientes", "natureza" e "fundos inspiradores", que servem de referência para viagens, amor, família e lazer.
- Miniaturas em `C:\apps\vision-board\.tmp\imagens-areas\`, com a página `index.html` no mesmo formato do piloto.
  - Números com letra por área: C carreira, A amor, L família (lar), K casa, V viagens, D desenvolvimento pessoal, Z lazer. Exemplo: C1, A7.
- Lista em `docs/imagens/AREAS_CANDIDATAS.md`, no mesmo formato da lista do piloto.
- **Amor e família:** casal, filhos e família de costas, de longe ou só mãos (sem rosto nítido). Nada que sugira um tipo só de família: misture.
- **Casamento:** alianças, flores, mãos, véu, sem rosto.

**Relato:** acrescente uma seção "P3" ao mesmo relato.

## Item P4: passos práticos que funcionam, por área (21/12/2026)

- **Pedido da Vanessa** (palavras dela): "Verifique em aplicativos de hábitos, faça uma pesquisa de livros focados nessa questão de desenvolver hábitos de aprendizado, de idiomas, por exemplo, ou de leitura. Quais são as atividades práticas ali essenciais para colocar nessas metas... porque eu acho que está muito aleatório ali."
- **Por quê:** o app sugere passos para cada meta (todo dia, toda semana, todo mês, uma vez), e hoje eles são genéricos ("Praticar 20 minutos", "Revisar o que aprendi"). O Redator vai reescrever as sugestões com base no que você achar.
- **O que pesquisar:**
  - livros de hábito e de aprendizagem. Pontos de partida: Hábitos Atômicos (James Clear), Micro-hábitos/Tiny Habits (BJ Fogg), O Poder do Hábito (Charles Duhigg), Make It Stick (Brown, Roediger e McDaniel), Ultralearning (Scott Young), Fluent Forever (Gabriel Wyner), Peak (Ericsson e Pool) e How to Read a Book (Adler e Van Doren). Acrescente o que for melhor;
  - apps de hábito e de estudo: como sugerem hábitos por objetivo, a quantidade e a frequência. Pontos de partida: Duolingo, Anki, Habitica, Streaks, Fabulous e Goodreads (desafio de leitura);
  - em especial **Estudos** (idiomas, leitura, curso ou faculdade, provas e concursos). Depois, as outras 10 áreas: Saúde e corpo, Finanças, Carreira, Amor, Família, Espiritualidade, Casa, Viagens, Desenvolvimento pessoal e Lazer.
- **Entrega:** `docs/pesquisa/ATIVIDADES_PRATICAS.md`, com:
  - os princípios que valem para todos os passos (começar pequeno, horário e lugar fixos, juntar a um hábito que já existe, revisão espaçada, prática ativa e outros que a pesquisa trouxer), cada um com a fonte;
  - para cada área e cada tema principal, de 8 a 15 passos concretos: o que fazer, quanto e quando, já separados em todo dia, toda semana, todo mês e uma vez, cada um com a fonte ou o princípio;
  - exemplos de uma vez: "Tirar ou renovar o passaporte", "Fazer o teste de nível do idioma";
  - o que os apps fazem bem na hora de sugerir hábitos e o que dá para trazer para o Lumea sem copiar.
- **Regras desta pesquisa:**
  - escreva com as suas palavras; não copie trecho de livro, site ou app;
  - nenhum número sem fonte;
  - nada de conselho que precise de profissional (dieta, remédio, investimento específico);
  - não baixe nem instale nada. Só leitura na web.
- **Relato:** avise o Gerente quando o arquivo estiver pronto. Commit só desse arquivo, sem push.

## Relato

Ao terminar, escreva `C:\apps\vision-board\.relatos\pesquisador-piloto-imagens.md`:
- o que foi feito e onde está;
- quantas fotos por subtema e de qual fonte;
- os subtemas fracos e por quê;
- dúvidas, cada uma com a sua escolha provisória.

A sua última mensagem na conversa deve ser só: "Relato pronto em .relatos/pesquisador-piloto-imagens.md".
