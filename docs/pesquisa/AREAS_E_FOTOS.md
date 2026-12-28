# Áreas da vida e separação das fotos (P6, 21/12/2026)

Documento interno. Pesquisa preliminar do Pesquisador para a rodada 8 (decisão 52). **A decisão é da Vanessa e do Gerente.**

**Pergunta:** quais áreas o Lumea deve ter, com que nome e com o que dentro, e em que área vai cada foto ambígua?
**Selos:**
- **visto**: na fonte hoje;
- **relatado**: terceiro;
- **leitura minha**: interpretação.

## Resposta curta

- **12 áreas, nenhuma a mais.** As 10 de hoje, mais **Estudos** (decisão 51) e mais **Autocuidado e beleza**.
- **Viram subtema, e não área:**
  - Amizades, dentro de **Família e amigos**;
  - Mente e emoções, dentro de Espiritualidade e de Desenvolvimento pessoal;
  - Conquistas materiais, dentro de **Finanças e conquistas**;
  - Propósito, dentro de Espiritualidade;
  - Filhos e maternidade, dentro de Família;
  - Hobbies, dentro de **Lazer e hobbies**.
- **Regra-mãe das fotos:**
  1. Pessoas e a relação entre elas decidem primeiro: casal vai para Amor, criança para Família.
  2. Depois vem o que a pessoa está **fazendo**.
  3. Depois, o objeto em primeiro plano.
  4. Por último, o lugar.
  5. **Se aparece o horizonte e ninguém está fazendo nada, é Viagens** (a regra da Vanessa).

Confiança: **média.** As listas de áreas vêm de ferramentas de coaching e de blogs, e não de pesquisa controlada. A recomendação é leitura minha.

## 1. O que as fontes usam

| Fonte | Áreas | Selo |
|---|---|---|
| Roda da Vida (Paul J. Meyer, anos 1960; hoje com 6 a 10 fatias) | As mais comuns: saúde, carreira, finanças, relacionamentos, família e amigos, crescimento pessoal, lazer e diversão. Às vezes: espiritualidade, saúde mental, ambiente/casa, contribuição | relatado (PositivePsychology, MindTools e outros) |
| Blogs e modelos de vision board 2026 | O "núcleo de 4": saúde, relacionamentos, dinheiro e carreira. Os acréscimos mais comuns são **viagem e autocuidado**. Aparecem também: amor-próprio, identidade, estilo de vida, educação, talentos e "só por diversão" | relatado (coaches, sites de modelos e posts no Lemon8) |
| Material da aula que a Vanessa enviou (só as categorias) | Viagem, relacionamentos conscientes, natureza, fundos inspiradores e outras do painel por áreas | pedido do Gerente |
| Apps de vision board (P5) | Um usa as 9 áreas do Bagua (Feng Shui). Os outros deixam a pessoa criar a categoria | visto (App Store) |
| **Lumea hoje** | 10 áreas: Saúde e corpo, Finanças, Carreira, Amor, Família, Espiritualidade, Casa, Viagens, Desenvolvimento pessoal, Lazer. Estudos já foi decidida (decisão 51), mas ainda não está no código | visto (`LifeArea.swift`) |

**Não li quadros públicos do Pinterest:** o Pinterest pede login para rolar os resultados. Fica como pendência; os blogs acima resumem o mesmo assunto.

## 2. Quantas áreas: o que pesa

- **Muitas opções, por si só, quase não atrapalham.** Numa meta-análise de 50 experimentos (5.036 pessoas), o efeito médio de "escolha demais" foi praticamente zero, mas variou muito entre os estudos. Atrapalha mais quando a pessoa **não sabe o que prefere**. **[visto, resumo]**
  - Fonte: Scheibehenne, B., Greifeneder, R., e Todd, P. M. (2010). *Can there ever be too many options? A meta-analytic review of choice overload.* Journal of Consumer Research, 37(3), 409–425.
  - O famoso estudo das geleias, de 2000 (6 contra 24 sabores), não se repetiu em réplicas. **[relatado]**
- **Leitura minha para o Lumea:**
  - No onboarding a pessoa já sabe o que quer (o sonho). Então 12 chips com ícone, em 3 colunas, cabem numa tela e não travam a escolha.
  - O que pesa mais é **cada área ter fotos boas** e **a separação automática acertar**. Cada área nova pede um pacote de fotos e frases para o SigLIP.
  - Por isso, **12 é o teto**.

## 3. As 7 candidatas, uma a uma

| Candidata | Recomendação | Por quê |
|---|---|---|
| Amizades | **Subtema de Família**, que passa a se chamar "Família e amigos" (`family`, sem trocar o id) | A Roda da Vida junta "família e amigos". Hoje `leisure.friends` puxa as fotos de amigas para Lazer, e as metas de amizade ficam sem casa. |
| Autocuidado e beleza | **Área nova** (`self_care`) | É o acréscimo mais comum nos vision boards de mulheres, e é o mesmo público do Lumea. As fotos de skincare, cabelo, unha, roupa, banho e joia não têm lugar hoje e se espalham entre Saúde e Amor (`love.selflove`). |
| Mente e emoções | **Não é área.** Calma, ansiedade e terapia vão para Espiritualidade (subtema novo `calm`, "paz e emoções"). Confiança fica em Desenvolvimento pessoal | Separar mente de espírito pede fotos diferentes que não existem: as fotos de calma são as mesmas de meditação. Na linguagem neutra (decisão 26), "Espiritualidade" já abraça as duas coisas. |
| Conquistas materiais (carro, objetos) | **Subtema de Finanças** (`purchases`, "conquistas"), com o nome da área mudando para "Finanças e conquistas" | É muito comum em vision board (carro, bolsa, relógio). Ligar a Finanças leva ao plano de reserva, e não a uma lista de compras solta. A casa continua em Casa. |
| Propósito e contribuição | **Subtema de Espiritualidade** (`purpose`, "propósito e ajudar") | Aparece pouco nos quadros e às vezes na Roda da Vida. As fotos (mãos ajudando, voluntariado) combinam com a luz e a calma de Espiritualidade. |
| Filhos e maternidade | **Dentro de Família**: o subtema `children` passa a "filhos e maternidade", com gravidez, bebê e sapatinho | Já existe o subtema. Basta ampliar o que entra nele, sem rosto nítido. |
| Hobbies | **Dentro de Lazer**, que passa a se chamar "Lazer e hobbies" | `creativity`, `music` e `outdoors` já são hobbies. O nome diz isso. |

## 4. A lista final recomendada (12)

Os ids existentes não mudam (regra do `LifeArea.swift`). Só os nomes que a pessoa lê mudam.

| # | Id | Nome PT | Nome EN | O que entra | Subtemas (propostos) |
|---|---|---|---|---|---|
| 1 | `health_body` | Saúde e corpo | Health & body | Alimentação, treino, sono, energia, peso, exames | food · movement · rest · energy |
| 2 | `self_care` **novo** | Autocuidado e beleza | Self-care & beauty | Skincare, cabelo, unhas, banho, estilo e roupa, perfume, joia, "me cuidar" | skincare · style · ritual (banho, spa) · selflove (vem de `love`) |
| 3 | `finances` | Finanças e conquistas | Money & milestones | Reserva, dívidas, investimento, renda, negócio próprio, **carro e objetos desejados** | savings · investing · freedom · business · purchases **novo** |
| 4 | `career` | Carreira | Career | Emprego, promoção, liderança, palco, rotina de trabalho | workspace · stage · team |
| 5 | `studies` **novo** | Estudos | Studies | Idiomas, leitura, cursos, faculdade, provas e concursos (decisão 51) | reading (vem de `personal_growth`) · study (vem de `career`) · languages · exams |
| 6 | `love` | Amor | Love | Casal, encontros, casamento | couple · romance · wedding |
| 7 | `family` | Família e amigos | Family & friends | Filhos e maternidade, família reunida, cuidar de quem ama, **amigas**, bichos de estimação | children · gathering · care · friends (vem de `leisure`) · pets **novo** |
| 8 | `home` | Casa | Home | Casa própria, decoração, jardim, organização | own_home · decor · garden · order |
| 9 | `travel` | Viagens | Travel | Praia, montanha, cidades, aventura e **toda paisagem** | beach · mountains · cities · adventure |
| 10 | `spirituality` | Espiritualidade | Spirituality | Meditação, gratidão, yoga, **paz e emoções**, propósito, natureza de perto; fé só quando a meta pede | meditation · gratitude · yoga · nature · calm **novo** · purpose **novo** · faith |
| 11 | `personal_growth` | Desenvolvimento pessoal | Personal growth | Rotina e disciplina, novas habilidades, confiança, hábitos | discipline · skills · confidence |
| 12 | `leisure` | Lazer e hobbies | Leisure & hobbies | Arte, música, ar livre, esporte por prazer, festa | creativity · music · outdoors |

**Ordem na tela de escolha (leitura minha):** as mais escolhidas primeiro, pelo "núcleo de 4" dos blogs mais Viagens e Autocuidado:
1. Saúde
2. Finanças
3. Carreira
4. Amor
5. Viagens
6. Autocuidado
7. Família
8. Casa
9. Estudos
10. Espiritualidade
11. Desenvolvimento
12. Lazer

**O que muda no código e no pacote:** isto é trabalho do Programador e do Redator, e eu não mexo.
- 2 áreas novas no `LifeArea`.
- Subtemas movidos:
  - `love.selflove` para `self_care`;
  - `personal_growth.reading` e `career.study` para `studies`;
  - `leisure.friends` para `family`.
- Frases do SigLIP para as novas áreas.
- **Fotos novas** para Autocuidado (4 subtemas), Estudos (idiomas e provas), `purchases`, `pets`, `calm` e `purpose`. Tudo isso depende do OK da Vanessa para baixar.
- **Migração:** as fotos e metas já salvas nos subtemas movidos precisam ser levadas para a área nova uma vez, sem a pessoa perceber.

## 5. Regras para fotos ambíguas

**Ordem de decisão** (a primeira que se aplicar vence):
1. **Pessoas e relação:**
   - casal ou alianças: Amor;
   - criança, bebê ou família: Família;
   - grupo de amigas: Família e amigos.
2. **O que a pessoa faz:**
   - treina: Saúde;
   - medita ou faz yoga: Espiritualidade;
   - estuda ou lê: Estudos;
   - trabalha no notebook: Carreira;
   - pinta ou toca: Lazer.
3. **O objeto em primeiro plano:** comida, dinheiro, livro, carro, joia, roupa.
4. **O lugar ao fundo.** Se dá para ver o horizonte (mar, montanha, cidade de longe), é Viagens.
5. **Empate de verdade:** a área de uma meta ativa da pessoa. Se nenhuma servir, "Organizar fotos" com as 3 mais prováveis (como já é hoje). **Nunca "Sem área" num mural.**

| Foto típica | Área | Por quê |
|---|---|---|
| Rio, cachoeira, montanha, praia, cidade vista de cima | **Viagens** | Regra da Vanessa (decisão 52) |
| Pôr do sol sobre o mar, a cidade ou a montanha | Viagens | Tem horizonte e lugar: é paisagem |
| Pôr do sol só no céu, ou silhueta parada contemplando | Espiritualidade (gratidão) | O assunto é a sensação, não o lugar |
| Pessoa de braços abertos ao sol ou no campo | Saúde e corpo (energia) | É o assunto "Energia e disposição" do pacote (rodada 10) |
| Mãos com luz, mãos em concha, mãos no peito | Espiritualidade (gratidão) | Gesto de gratidão; não mostra lugar |
| Natureza de perto: folha, flor, gota, pés na grama, mão na água | Espiritualidade (natureza) | Natureza sem horizonte é calma, não viagem |
| Floresta ou trilha com pessoa caminhando de longe | Viagens (aventura) | Lugar + deslocamento |
| Barraca de acampar na paisagem | Viagens (aventura) | Lugar + horizonte. Só a fogueira com amigos fica em Lazer (ar livre) |
| Jardim de casa, horta, plantas em vaso | Casa (jardim) | É o espaço dela |
| Mesa de trabalho com notebook, mesmo com vista | Carreira | O notebook é o assunto; a vista é fundo |
| Planner ou caderno com números, contas ou calculadora | Finanças (reserva) | Organizar dinheiro (como no piloto: F25 a F30) |
| Planner ou agenda sem números, lista de hábitos, mão escrevendo num caderno | Desenvolvimento pessoal (rotina) | Organizar a vida, não o dinheiro |
| Livros, livro aberto com café, biblioteca | Estudos (leitura) | Decisão 51. Exceção: Bíblia ou livro sagrado vai para Espiritualidade (fé) |
| Comida saudável, prato visto de cima, frutas, salada | Saúde e corpo (alimentação) | A comida é o assunto |
| Mesa posta com várias pessoas | Família (reunida) | Pessoas vencem a comida (regra 1) |
| Jantar a dois, taças, restaurante à luz de vela | Amor (encontros) | Casal vence a comida |
| Café da manhã em varanda de hotel com vista | Viagens | Lugar de viagem é o assunto |
| Academia, pesos, tênis de corrida, garrafa de água | Saúde e corpo (atividade) | Treino |
| Tapete de yoga, alongamento calmo, meditação | Espiritualidade (yoga) | Já é o subtema de hoje |
| Carro parado, chave de carro, carro novo com laço | Finanças e conquistas (conquistas) | Bem desejado |
| Carro na estrada com paisagem | Viagens (aventura) | Estrada + horizonte |
| Roupa, closet, look, bolsa, sapato | Autocuidado e beleza (estilo) | Cuidar da própria imagem. Roupa de treino vai para Saúde; vestido de noiva vai para Amor |
| Joia, relógio, perfume | Autocuidado e beleza | Mesma lógica. Aliança ou anel de noivado vai para Amor (casamento) |
| Skincare, banheira, máscara facial, unhas | Autocuidado e beleza (ritual) | Área nova |
| Cama arrumada vazia, sala decorada, cozinha bonita | Casa (decoração) | O espaço é o assunto |
| Pessoa dormindo, cama com bandeja e chá | Saúde e corpo (descanso) | Ação: descansar |
| Fachada de casa, chave na porta ou molho de chaves na mão, "vende-se" | Casa (casa própria) | Conquista da casa. Chave de carro vai para Finanças |
| Casa de praia ou piscina de resort | Viagens | Lugar de férias, não a casa dela. **Dúvida:** se a meta dela for "casa de praia", vira Casa pela regra 5 |
| Dinheiro, notas, cartão, gráfico subindo | Finanças | Óbvio. No pacote, o estilo evita moeda solta (P2) |
| Bebê, barriga de grávida, sapatinho | Família (filhos e maternidade) | Subtema ampliado |
| Cachorro ou gato | Família e amigos (pets) | Subtema novo. Bicho em trilha de viagem vai para Viagens |
| Palco, microfone, plateia, crachá | Carreira (palco) | Reconhecimento |
| Jaleco, estetoscópio | Carreira | A profissão é o assunto |
| Diploma, beca, prova | Estudos | Decisão 51 |
| Instrumento, pintura, câmera, artesanato | Lazer e hobbies | Hobby |
| Amigas brindando, festa | Família e amigos | Pessoas (regra 1) |
| Frase escrita sem outra imagem | Pela palavra-chave da frase (camada 1); sem palavra-chave, Desenvolvimento pessoal | Já é assim hoje |
| Avião, mala, passaporte, mapa | Viagens | Objeto de viagem |

**Dúvidas, cada uma com a minha escolha provisória:**
1. **Pôr do sol com uma pessoa meditando na praia:** Espiritualidade (a regra 2 vence a 4). Contraria a leitura literal de "paisagem é Viagens", mas a pessoa está fazendo algo. *Escolha provisória: Espiritualidade. Confirmar com a Vanessa.*
2. **O subtema `spirituality.nature` (natureza e silêncio)** fica só com natureza **de perto**, sem horizonte. As fotos do pacote em que aparece horizonte devem ser conferidas e talvez passadas para Viagens. *Escolha provisória: conferir o pacote na rodada 8.* **Feito:** as que têm horizonte foram para Viagens (`gabarito_ajustes.json`).
3. **Autocuidado como área nova pede fotos novas** (4 subtemas × 6). Sem elas, a área fica só com as fotos da pessoa. *Escolha provisória: entra na 1.0 só se as fotos forem aprovadas; senão, "Autocuidado" vira subtema de Saúde e corpo, e ficam 11 áreas.* **Feito na rodada 10:** a área entrou com fotos próprias; são 12 áreas.

**Rodada 10:** esta tabela virou o gabarito de `ferramentas/siglip/gabarito_cena.json`, que mede se uma foto subida pela pessoa cai na área certa.

## Fontes

- Roda da Vida:
  - [PositivePsychology](https://positivepsychology.com/wheel-of-life/)
  - [MindTools](https://www.mindtools.com/ak6jd6w/the-wheel-of-life/)
  - [BetterUp](https://www.betterup.com/blog/wheel-of-life)
- Categorias de vision board:
  - [Kristen Sutton, 10 categorias](https://kristensutton.squarespace.com/blog/10-popular-vision-board-categories-with-examples)
  - [Develop Good Habits, modelos 2026](https://www.developgoodhabits.com/vision-board-templates/)
  - [Freedom, guia 2026](https://freedom.to/blog/vision-board-guide-2026/)
  - [Lemon8, quadros 2026](https://www.lemon8-app.com/discover/vision%20board?region=us)
- Escolha demais:
  - [Scheibehenne e colegas, 2010 (PDF)](https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf)
  - [BPS Research Digest, réplicas](https://www.bps.org.uk/research-digest/less-always-more-testing-limits-choice-paradox)
- [Vision Board 2027, áreas do Bagua (App Store)](https://apps.apple.com/us/app/vision-board-2027/id1155742410)
- Código do Lumea: `Core/Sources/LumeaCore/LifeArea.swift` e `docs/IA_CONTRATO.md` ("Subtemas de imagem"), lidos em 21/12/2026.
