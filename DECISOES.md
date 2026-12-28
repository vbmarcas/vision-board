# Registro de decisões

A numeração nunca reinicia. Decisão que muda é riscada e aponta para a nova. Formato: modelo 12 da skill app-do-zero.

1. **Plataforma nativa** (Vanessa, 09/12/2026). O app é Swift/SwiftUI nativo, e não Expo. Motivos: widgets, iCloud sem cadastro, fotos e Mac no roteiro. Base: PESQUISA_MERCADO.md §9.
2. **Mac do namorado** (Vanessa, 09/12/2026). Vanessa: "Usar o do namorado". Ele é a máquina de build e de teste.
3. **Só iOS por enquanto** (Vanessa, 09/12/2026). Vanessa: "iOS por enquanto". Android fica para v2, se os números justificarem.
4. **Repositório** (Vanessa, 09/12/2026). GitHub privado. Nada de senha, chave, certificado ou dado pessoal no repositório.
5. **Pasta do projeto** (Vanessa, 09/12/2026). `C:\apps\vision-board`, fora do OneDrive. Nunca usar a pasta `carrossel`.
6. **Onde se desenvolve** (Vanessa, 10/12/2026). Vanessa: "desenvolver aqui pelo Windows e depois validar o que for necessário e indispensável pelo Mac."
   - As regras do app ficam num pacote Swift que compila e é testado no Windows.
   - Telas, widgets, assinatura, fotos, build, iPhone e loja exigem o Mac.
   - Uma checagem curta de compilação roda no GitHub (Mac na nuvem).
   - As idas ao Mac são agrupadas numa lista por rodada.
   - Substitui a recomendação "Programador no Mac" da análise da skill.
7. **Gerente na pasta do app** (Vanessa, 10/12/2026). Vanessa: "Pode criar uma nova pasta do aplicativo." Leitura minha: resposta 1A. A coordenação passa para uma conversa nova aberta em `C:\apps\vision-board`, com o texto de PASSAGEM_GERENTE.md.
8. **Widgets no 1º envio** (Vanessa, 10/12/2026). Vanessa: "Já vamos criar ali o da tela de início e da tela de bloqueio, a resposta 2." Os dois widgets entram.
   - Regra da loja (4.4): todo estado do widget tem conteúdo que muda desde o 1º minuto, inclusive antes de existir mural.
   - [verificar] no aparelho: widget vazio logo após instalar.
9. **Visualizações em áudio no 1º envio** (Vanessa, 10/12/2026). Vanessa: "Eu quero já as visualizações em áudio nessa primeira versão."
   - Substitui o item "biblioteca com voz e música → fora" de PESQUISA_MERCADO.md §6.
   - Estilo em docs/GUIA_ESTILO_VISUALIZACOES.md.
   - Formato de produção: **o dono decide** (ver DIARIO.md).
10. **Conta Apple Developer** (Vanessa, 10/12/2026). Vanessa: "a conta já tem, não vai ser necessário abrir." Não se abre conta nova.
11. **Biblioteca de imagens** (Vanessa, 10/12/2026). Vanessa: "achei essa ideia de ter o banco de dados ali melhor do que [...] gerar com a IA. E aí, para gerar com a IA, seria só as visualizações, as meditações".
    - As fotos de mural vêm de banco de imagens, e não de IA. A IA fica para os textos das visualizações e meditações.
    - **Condicionada à licença:** ver docs/IMAGENS_LICENCAS.md (e-mail ao Unsplash e pacote inicial próprio).
    - Substitui o item "biblioteca própria gerada por IA" de PESQUISA_MERCADO.md §6.

12. **Quatro abas** (Vanessa, 10/12/2026). As abas são Perfil/Ajustes, Metas (planejamento), Vision Board e Visualizações. Detalhe em docs/ESTRUTURA_DO_APP.md. A ordem das abas é **o dono decide**.
13. **Metas alimentam o mural** (Vanessa, 10/12/2026). Vanessa: "já ter de base essas metas e objetivos. Então já a IA meio que montar ali grupos."
    - Cada meta gera um grupo de imagens por subtema. A espiritualidade segue a fé da pessoa.
    - A IA também monta murais prontos a partir do onboarding, e a pessoa pode criar murais novos.
    - A IA escolhe as imagens; não as desenha (coerente com a 11).
14. **Imagens e afirmações trocando na tela** (Vanessa, 10/12/2026; é o objetivo original). Na tela de bloqueio, é o Photo Shuffle num álbum do app, com imagens já compostas com a afirmação. Na tela inicial, é o widget com imagens trocando.
    - Limite da Apple: o app não troca o papel de parede sozinho.
    - [verificar] no aparelho: se fotos novas do álbum entram no shuffle.
15. **Notificação leva à visualização** (Vanessa, 10/12/2026). A imagem nova do mural vem com o convite para a visualização daquela área.
16. **Planejamento faz parte do onboarding, com revisão das metas** (Vanessa, 10/12/2026). A pessoa já define os objetivos no onboarding e depois ajusta e revisa. Os níveis e o ritmo das revisões estão em ESTRUTURA_DO_APP.md; **o dono decide**.
17. **Visualizações por montagem de blocos** (Vanessa, 10/12/2026). Vanessa: "Eu quero seguir inicialmente só com essa opção de montagem por blocos mesmo e sem esse personalizado. Talvez no futuro, se tiver, aí a gente avalia para incluir no pago."
    - Na 1.0: blocos gravados uma vez, montados pelo app conforme área, fé, duração e momento do dia; a música toca no iPhone; a pessoa pode gravar as próprias afirmações na própria voz (leitura minha: o item da voz da pessoa estava na proposta e não foi recusado; confirmar com ela).
    - Sem custo de voz por usuário e sem tela de consentimento de IA para o áudio.
    - A visualização personalizada por IA vai para o banco de ideias (possível premium futuro).
    - Fecha o formato da decisão 9.
18. **Voz e música só por IA ou banco livre** (Vanessa, 10/12/2026). Vanessa: "eu quero tudo de IA ou de banco de dados que a gente possa usar no aplicativo [...] Eu não quero ter que contratar alguém para compor [...] principalmente sem custo."
    - Sem compositor e sem locutora.
    - Opções e recomendação em VISUALIZACOES_AUDIO_PLANO.md: música gerada pelo próprio app + texturas por IA aberta; voz Kokoro (grátis) × ElevenLabs Starter, decidida por amostra.
19. **Áudio todo por IA: voz e fundo** (Vanessa, 10/12/2026). Vanessa: "pode ser o áudio de IA mesmo, para as visualizações em si, o áudio de fundo, se possível", escolhendo o melhor com o menor custo.
    - **Fundo:** gerado pelo próprio app (custo zero e sem licença de terceiros), mais texturas feitas por IA aberta (Stable Audio, grátis abaixo de US$ 1 mi/ano; conferir o arquivo de licença).
    - **Voz:** piloto com Kokoro (grátis) × ElevenLabs Starter (US$ 6 a 24 no total). Fica a mais barata que passar no teste de ouvido.

20. **Objetivo e diferencial** (Vanessa e o namorado, áudios de 10/12/2026).
    - Resultado: "atingir seus objetivos e seus sonhos". Palavra: **Manifestação**.
    - Três pilares: planejamento, vision board que muda todo dia e visualizações.
    - O planejamento gera os murais. Várias metas por mural, com ranking de prioridade e **foco do mês** dando peso às imagens.
21. **Abas** (Vanessa, 10/12/2026; substitui a 12). Proposta Claude: **Hoje · Metas · Murais · Ouvir (Visualizações) · Você**.
    - A primeira tela é visual: mural do dia.
    - Visualizações gerais (ansiedade, poder pessoal) e as das metas.
22. **Meta nova oferece gerar murais novos com ela** (Vanessa, 10/12/2026). Mais o botão "Gerar novos" sempre disponível na aba Murais. Mecânica em docs/PRODUTO_OBJETIVO_E_MECANICA.md.

23. **Visual escolhido: B claro · Verde** (Vanessa e o namorado, 10/12/2026). O que define o visual:
    - fundo névoa claro, com verde-floresta de base e azul-lago de apoio;
    - topo com foto que se dissolve no fundo;
    - botão largo;
    - cartões com o texto sobre a foto;
    - barra de abas de vidro flutuante.

    Página: https://claude.ai/artifact/6oiDf6dQNYwAqZQTtLxaH8#artboard-OpcaoBClaro. O par de fontes ainda está em aberto.

24. **Fontes: Montserrat + Playfair Display** (Vanessa, 10/12/2026).
    - Montserrat na interface (textos, botões, títulos de seção em maiúsculas).
    - Playfair Display nos títulos dos murais e nas afirmações (itálico).
    - As duas são do Google Fonts, com licença livre (OFL), e podem ser embutidas no app sem custo.

25. **Este chat é o Gerente** (Vanessa, 10/12/2026; revê a 7, leitura minha). Ela fala e pede mudanças aqui. Cada funcionário é uma sessão separada na pasta C:\apps\vision-board.

26. **Linguagem neutra e espiritualista, sem religião** (Vanessa, 10/12/2026). Vanessa: "quero que seja uma linguagem neutra, nem cristã, nem nada [...] não também 100% científico [...] mais espiritualista, assim, que abrace tudo." Substitui os três níveis de fé.
    - Leitura minha: vale para todos os textos, afirmações e áudios do app.
    - Imagens de fé (oração, igreja, Jesus) continuam no banco e aparecem só quando a meta da própria pessoa fala disso. Confirmar com a Vanessa.
27. **Papel de parede que muda sozinho:** caminho principal é o Photo Shuffle por álbum. Opção avançada: automação do Atalhos com a ação "Mural do dia". Nenhum app pode trocar o papel de parede sozinho (docs/TROCAR_PAPEL_DE_PAREDE.md).

28. **Nome de trabalho: Lumea** (Vanessa, 10/12/2026). Vanessa: "Vamos começar com o Lumea mesmo, porque eu fiz a pesquisa aqui no Brasil e tem uma boa viabilidade aqui [...] depois eu vejo se a gente vai mudar ou se vai manter".
    - O nome fica num só lugar do código, para trocar fácil.
    - Na loja, o nome sozinho já está ocupado ("Lumea: Focus Timer"), então ele precisa de um complemento, ex.: "Lumea: Vision Board e Metas".
    - Alternativas guardadas em docs/pesquisa/NOMES_CANDIDATOS.md.

29. **"ok em tudo"** (Vanessa, 10/12/2026). Aprovadas as recomendações de docs/PERGUNTAS_ETAPA2.md e as da mensagem anterior, com estes ajustes de leitura minha, porque decisões mais novas mandam:
    - **Público:** adultos de 25 a 45 anos, maioria mulheres, com visual que serve também para homens.
    - **Idiomas:** português e inglês no lançamento (Brasil e EUA). O espanhol vem logo depois.
    - **Fé:** a 26 manda: linguagem neutra e espiritualista. Os três níveis de fé caem.
    - **Áreas da vida:** Saúde e corpo · Finanças · Carreira · Amor · Família · Espiritualidade · Casa · Viagens · Desenvolvimento pessoal · Lazer.
    - **Afirmações:** na 1ª pessoa e no presente, sem promessa mágica e em linguagem neutra (sem citar Deus, pela 26). A IA escreve a partir da meta, e há uma biblioteca fixa de cerca de 30 por área, aprovada pela Vanessa.
    - **Notificações:** 1 por dia, de manhã; a pessoa ajusta de 0 a 3.
    - **Visualizações:** versões de 3, 7 e 12 minutos.
    - **Preços:** EUA US$ 39,99/ano com 7 dias grátis ou US$ 7,99/mês; Brasil R$ 129,90/ano ou R$ 24,90/mês. Sem plano semanal.
    - **Grátis:** 1 mural, 3 metas, widgets, Photo Shuffle e 2 visualizações por área.
    - **Pago:** murais e metas ilimitados, todas as visualizações, murais prontos pela IA e revisões guiadas.
    - **Privacidade:** "Seus sonhos, metas e fotos ficam no seu iPhone e no seu iCloud. Só o texto das metas vai para a nossa IA, quando você autoriza, para montar seu plano e seu mural."
    - **Login:** sem login; os dados ficam no iCloud da pessoa.
    - **Pacote próprio de imagens:** gerado por IA uma vez, sem rostos.
    - **E-mail ao Unsplash:** enviar já. A Vanessa envia o rascunho de docs/IMAGENS_LICENCAS.md.
    - **Prazo:** desenvolvimento de janeiro a abril; lançamento em maio/2027.
    - **Abas:** a 21 manda: Hoje · Metas · Murais · Ouvir · Você. Níveis: Sonho → Meta → Plano de ação.
    - **Tela inicial:** opção A (mural do dia, foco do mês e ações de hoje), com "Ritual da manhã" como botão.
    - **Frase central:** opção A do Redator, PROVISÓRIA. "Atinja seus objetivos e seus sonhos: seu plano cria um vision board novo todo dia." / "Reach your goals and dreams: your plan creates a new vision board every day."
30. **Programar a base: aprovado** (Vanessa, 10/12/2026).
    - Pergunta: "Posso instalar o Swift agora e, depois do seu login no GitHub, abrir o Programador para começar a base?"
    - Resposta da Vanessa: "Sim, pode".
    - A base são as regras do app num pacote Swift testado no Windows (decisão 6). As telas esperam os esboços aprovados (etapa 3).

31. **Prazo: terminar ainda em dezembro/2026** (Vanessa, 11/12/2026). Substitui o prazo da 29 (janeiro a abril, lançamento em maio), que veio na lista aprovada em bloco sem ser conversado. Palavras dela: "Eu quero o mais rápido possível, ainda esse mês finalizar."
    - As telas passam a ser escritas no Windows e conferidas no Mac do GitHub (montagem + iPhone simulado + fotos das telas). O Mac do namorado deixa de ser condição para começar.
    - O que cabe na 1.0 de dezembro e o que vai para a 1.1 está em aberto.

32. **Esboços das telas aprovados** (Vanessa, 11/12/2026). Palavras dela: "eu já aprovei, já verifiquei aqui e aprovo as telas."
    - Vale para os 7 quadros: Onboarding 1 e 2, Hoje, Metas, Murais, Ouvir e Você (docs/esbocos/*.png e a página https://claude.ai/artifact/6oiDf6dQNYwAqZQTtLxaH8).
    - As telas passam a ser programadas (rodada 3 do Programador).
33. **IA na 1.0, mesmo que demore mais** (Vanessa, 11/12/2026). Palavras dela: "quero fazer com a IA, mesmo que demore mais para desenvolver."
    - Ela recusou o corte proposto pelo Gerente (IA só na versão de janeiro).
    - Na 1.0 entram três ferramentas: transformar a meta em plano, murais prontos e revisão guiada. Contrato em docs/IA_CONTRATO.md.
    - Os textos das visualizações continuam montados por blocos (decisão 17), e as imagens continuam escolhidas e nunca desenhadas (decisão 11).
    - Servidor próprio, com a chave da IA guardada nele (regra dela: "As chaves de API deverão ficar protegidas no backend"). Um segundo programador cuida dele (pedidos/SERVIDOR.md).
    - Leitura do Gerente: o prazo de dezembro (31) continua sendo a meta, e a IA pode empurrar o envio para o começo de janeiro.

34. **Rodada 3 das telas revisada; duas dúvidas resolvidas pelo Gerente** (11/12/2026). As 21 telas abriram no Mac do GitHub em PT-BR e EN, no iPhone 16 e no SE; o Core passa nos 123 testes.
    - **Nome curto da meta:** segue o esboço aprovado (32). Em Hoje aparece "Japão", "Corpo", e não o nome da área. A meta ganha um `apelido` de 1 ou 2 palavras: a IA sugere no plano, o plano B usa o nome curto da área, e a pessoa edita.
    - **Formulário de meta nova (o "+" de Metas):** entra já, na rodada 4. Reaproveita os passos do onboarding (sonho, área, prazo, plano, revisar e salvar), porque não tem esboço próprio.
    - Data dos esboços: o esboço diz "quinta, 11 de dezembro"; o certo é sexta, e o app mostra o certo.

35. **Venda pela conta de desenvolvedor da Apple do namorado da Vanessa** (Vanessa, 11/12/2026). Palavras dela: "vamos vender pela conta da apple do meu namorado, não preciso criar uma nova".
    - Quem assina o acordo de apps pagos, cadastra banco e impostos e cria as chaves da App Store Connect é o titular da conta (ele), no site da Apple. Nada disso passa pelo chat nem entra no repositório.
    - Na loja, o vendedor que aparece é o titular da conta: o nome dele, se a conta for pessoal, ou o da empresa dele. A política de privacidade e os termos citam esse vendedor.
    - O identificador provisório `com.vbmarcas.lumea` pode ser registrado na conta dele.

36. **Sem IA na hora: a personalização vai pronta dentro do app** (Vanessa, 11/12/2026). Substitui a 33 na parte da IA no servidor. Palavras dela: "não quero que tenha IA no app em si que gere custo inicialmente, pode seguir sem, achei que não teria um custo especifico para isso" e "crie as personalizações sem uso de IA na hora, e sim na criação da inteligencia por tras do app".
    - O app não chama IA nenhuma e não tem custo por uso. Nada do que a pessoa escreve sai do iPhone.
    - A "inteligência" é uma biblioteca escrita agora, na construção (Redator, com IA durante a escrita), mais regras no Core que escolhem e preenchem o conteúdo a partir do que a pessoa escreve. Formato em docs/PERSONALIZACAO.md.
    - As três ferramentas da 33 continuam (transformar em plano, murais prontos, revisão guiada), feitas pelo motor do app, com a mesma divisão entre grátis e pago.
    - O servidor da IA fica pronto e parado no repositório, sem deploy e sem contas da Anthropic e da Cloudflare. Pode voltar numa versão futura, se ela quiser.
    - Saem da 1.0: a linha de consentimento da IA (tela 4), o interruptor de IA em Você e o App Attest.

37. **4 abas: Hoje e Murais viram uma aba só, chamada Murais** (Vanessa, 11/12/2026). Palavras dela: "o ideal é ter apenas 4 abas ali embaixo e tá com 5" e "O nome deve ser Murais, e aí no topo, assim, quando a pessoa clica, deve ter o diário, né? Que é o mais importante, depois o restante para ela editar e tal."
    - Abas: **Murais · Metas · Ouvir · Você**. O app abre em Murais.
    - Ordem da aba Murais, de cima para baixo: o mural do dia (data, afirmação e ritual da manhã); as ações de hoje; "Esta semana" (Revisar a semana e Planejar algo novo); "Seus murais" (os outros murais, Gerar novos e a tela de bloqueio).
    - Leitura do Gerente: "o diário" é o mural do dia. Volta à ideia original dela em docs/ESTRUTURA_DO_APP.md (4 abas, abrir no mural).
    - A revisão semanal guiada ganha tela nesta mudança (o motor já estava pronto no Core).

38. **Metas vem primeiro, com as ações do dia; Murais fica só com a inspiração** (Vanessa, 11/12/2026; ajusta a 37). Palavras dela: "Essas metas diárias não faz mais sentido ficar em metas, essa parte ali do diário, e não em murais? E metas vir antes ali no aplicativo da aba de murais?" Ela aprovou o esboço com "Sim".
    - Abas: **Metas · Murais · Ouvir · Você**. O app abre em Metas.
    - Metas, de cima para baixo: as ações de hoje (com a data); "Esta semana" (Revisar a semana e Planejar algo novo); suas metas com o foco do mês, as prioridades e o "+".
    - Murais: o mural do dia (afirmação e ritual da manhã) e "Seus murais" (Gerar novos e a tela de bloqueio).
    - O Gerente avisou do custo: quem abre o app vê primeiro a lista do dia, e não o mural. O mural segue a um toque, na tela de bloqueio e nos widgets. Ela manteve.
    - Esboço: docs/esbocos/Tela9MetasPrimeiro.png.

39. **Revisão de segurança e privacidade por um Auditor** (Vanessa, 12/12/2026). Ela perguntou "Em que momento a gente tem que se preocupar com questão de segurança?" e respondeu "sim" à proposta do Gerente.
    - Duas passagens. A 1ª é agora, sobre o código que existe, para corrigir cedo o que for barato. A 2ª é antes do envio à Apple, com a assinatura, o iCloud e a política de privacidade prontos.
    - O Auditor só lê e relata. Quem corrige é o Programador, pelo pedido do Gerente.
    - Pontos fixos: nada de segredo no repositório nem no histórico; cada frase de privacidade literalmente verdadeira; dados guardados com proteção do iPhone; permissões mínimas; rótulo da loja coerente com o código.

40. **Primeiro teste no iPhone da Vanessa pelo Mac do namorado, com cabo** (Gerente, 12/12/2026, quando ela pediu "para testar no iphone"). Esse caminho não gasta os minutos de Mac do GitHub e não põe nenhuma chave no GitHub. Com a conta paga dele (decisão 35), o app instalado dura um ano no aparelho. O TestFlight, que atualiza o app sem cabo, entra na rodada 5.

41. **Widget discreto, GitHub e política de privacidade** (Vanessa, 12/12/2026, "vai de recomendação"; "sobre essa questão de privacidade, não tem como fazer depois"; "do GitHub pode fazer esses ajustes").
    - Com o iPhone bloqueado, o widget esconde o texto das metas (`.privacySensitive()`). Entra na próxima rodada do Programador.
    - GitHub: proteger a `main` e desligar as cópias (forks) não existem no plano gratuito de conta pessoal com repositório privado (o GitHub respondeu "Upgrade to GitHub Pro" e "só em repositório de organização"). Nada foi mudado. Hoje só a própria conta da Vanessa tem acesso, então ninguém mais consegue copiar o repositório; a cópia local em `C:\apps\vision-board` serve de reserva. O GitHub Pro (pago) fica como opção, sem necessidade agora.
    - Verificação em duas etapas: a Vanessa preferiu não ligar agora ("Não quero fazer verificação de duas etapas agora"). Fica em aberto.
    - Política de privacidade (responsável, e-mail de contato, parágrafo da LGPD) fica para a rodada 5. Não é preciso para instalar no iPhone; é preciso antes de enviar à Apple.

42. **Imagens da 1.0: pacote próprio; Unsplash consultado e adiado** (Vanessa, 12/12/2026; ajusta a 11). Ela perguntou "Esse é o melhor caminho?" e respondeu "Sim, enviar" à recomendação do Gerente.
    - Fonte principal das imagens da 1.0: o pacote próprio (gerado uma vez, escolhido a dedo, sem rostos), junto com as fotos da própria pessoa. Funciona sem internet e sem servidor, e libera o papel de parede e o Photo Shuffle.
    - Motivo: o Unsplash exige servidor para guardar a chave (e a 36 deixou o app sem servidor), só funciona com internet e as regras dele proíbem "aplicativos de papel de parede".
    - E-mail ao Unsplash enviado em 12/12/2026, da conta da Vanessa para api@unsplash.com, com o rascunho de docs/IMAGENS_LICENCAS.md. Se responderem que sim, a busca no Unsplash entra numa versão seguinte, como extra.
    - Tamanho e custo do pacote maior (por subtema): a definir. A estimativa do Gerente, não pesquisada, é de algumas centenas de dólares para cerca de 1.500 imagens.

43. **Imagens prontas: fotos reais de bancos grátis, no estilo da aula dela** (Vanessa, 14/12/2026; ajusta a 42). Ela mandou prints de um material pago de uma aula (painel de visualização separado por áreas) e pediu "algo já pré-pronto, similar a isso [...] o mais próximo de ficar algo real e não realmente de IA". Respondeu "Pode sim" à proposta do Gerente.
    - As imagens do material da aula não entram: é produto pago, para imprimir, e várias imagens dele parecem vir do Pinterest ou de IA. Aproveita-se só o estilo e as categorias.
    - Fonte principal: fotos reais do Pexels e do Unsplash (licenças lidas em 14/12/2026: uso comercial e em app permitidos; proibido vender a foto sem alteração, repassar em plataforma de papel de parede e, no Unsplash, montar serviço parecido). O app só usa a foto dentro de um mural montado (várias fotos + frase), nunca a foto solta.
    - Fé cristã: pinturas clássicas de museu em domínio público. IA só onde não existe foto real (aura, energia), e só se ela aprovar.
    - Sem rosto reconhecível, sem marca, sem texto. Em 14/12/2026 Vanessa reforçou: nenhum rosto visível, nem de perfil nem ao fundo, principalmente de criança; só pessoas de costas, em silhueta, contra a luz ou só mãos. Criança sempre vestida. Cerca de 8 a 10 fotos por subtema (lista em docs/IA_CONTRATO.md).
    - Caminho: o Pesquisador pré-seleciona e monta uma página de opções; a Vanessa aprova foto por foto antes de qualquer imagem entrar no app. Começa por um piloto de 3 áreas para ela validar o estilo.
    - Continua de pé: a pessoa pode pôr as fotos dela no mural, pelo seletor do iPhone (sem permissão ampla da galeria), com o iPhone sugerindo a área. Tela a esboçar e aprovar antes.

44. **Fotos do piloto aprovadas; fotos da galeria; guia do Pinterest; vozes** (Vanessa, 14/12/2026). Palavras dela: "pode usar essas fotos mesmo" e "já pegue essas ideias e já comece a programar tudo aquilo que está faltando".
    - As 84 fotos da página do piloto (versão P2) entram no app: 72 do Pexels, 6 pinturas de Fé e 6 fotos de Fé (lista em docs/imagens/PILOTO_CANDIDATAS.md, situação "nova" ou sem troca). As outras 7 áreas seguem o mesmo caminho: o Pesquisador pré-seleciona e ela aprova pela página.
    - Fotos da própria pessoa: o seletor do iPhone, sem permissão ampla da galeria; o iPhone sugere a área de cada foto (no aparelho, sem internet) e a pessoa confirma. As fotos dela têm prioridade nos murais da área.
    - Guia dentro do app de como montar a pasta "Vision Board": quanto mais pessoal e acolhedora a imagem, melhor; salvar no Pinterest, baixar para o iPhone, juntar num álbum com fotos dela, da família e de viagens, e escolher no Lumea.
    - O texto do app **não indica sites que baixam um painel inteiro do Pinterest** (leitura do Gerente): esses sites copiam em massa, o que as regras do Pinterest proíbem, e a Apple barra app que incentiva baixar conteúdo de terceiros sem autorização. O guia ensina o "Baixar imagem" do próprio Pinterest. Uso pessoal dela, fora do app, é escolha dela.
    - Telas novas: o Programador segue o desenho aprovado das telas atuais e mostra as fotos do simulador; a Vanessa vê antes da próxima instalação no iPhone e pode pedir ajuste.
    - Vozes: antes da voz vem o roteiro (ordem da VISUALIZACOES_AUDIO_PLANO.md). O Redator escreve o roteiro-piloto de 7 minutos em blocos; a amostra de voz sai com o Kokoro, grátis, no computador, depois do sim dela para instalar.

45. **Fotos das 7 áreas aprovadas; o Gerente decide o resto** (Vanessa, 15/12/2026). Palavras dela: "Pode seguir com essas imagens mesmo [...] Só me peça aqui o que realmente for essencial e você não puder decidir."
    - Entram no app as 168 fotos da página das 7 áreas, na versão com as trocas sem rosto (P3c) e com música e ar livre variados (P3d). Entram também as 5 trocas das fotos já aprovadas (S20, S11, S12, E3 e E21). Com isso, todo subtema tem pelo menos 6 fotos e os murais não usam mais gradiente.
    - Leituras do Gerente, que valem até ela pedir outra coisa:
      - E31 passa para a versão de 1881 da Ressurreição de Bloch, que é mais nítida.
      - As pinturas clássicas com o Menino Jesus e anjinhos (E32, E34 e E35) ficam.
      - Os textos da 4e (R13) entram como o Redator propôs.
      - O roteiro-piloto fica no tom atual, acolhedor e sem religião, que segue a decisão 26. O B3 ("futuro eu") fica, com uma saída gentil para quem não estiver bem no dia. Bastam 5 afirmações curtas por variante.
      - Voz: o pedido "siga com o que está pendente" vale como o sim para instalar o Kokoro (grátis, no computador) e gerar a amostra do roteiro-piloto. Fica a voz que passar no teste de ouvido. ElevenLabs só entra se nenhuma voz do Kokoro em PT-BR passar, e aí com o custo mostrado a ela antes.
    - Ela só é chamada para o que for essencial: o que custa dinheiro, conta e senha, envio à Apple e escolha final de voz pelo ouvido.

46. **A 1.0 sai sem visualizações: metas, vision board e fotos dela trocando na tela** (Vanessa, 19/12/2026). Palavras dela: "Eu decidi lançar o aplicativo sem essa função de visualizações inicialmente, na primeira versão [...] O objetivo é que a pessoa faça ali as metas, crie o Vision Board, que ela importe as imagens, que essas imagens fiquem trocando ali no início [...] do celular".
    - **Sai da 1.0, escondido e não apagado:**
      - a aba Ouvir, o "Ritual da manhã" e "Minha voz", com a permissão de microfone;
      - o "Visualizar · 3 min" do widget da tela de bloqueio;
      - toda menção a visualização ou áudio no app, no aviso de lembrete, na assinatura e nos textos da loja.
      - O código e os roteiros ficam guardados para a 1.1. O trabalho de voz para: Kokoro, Qwen3-TTS e Chatterbox foram testados, e nenhum passou no ouvido dela até agora.
    - **Entra na 1.0: importar o álbum inteiro.**
      - A pessoa escolhe um álbum do iPhone (por exemplo, "Vision Board") e o app traz todas as fotos dele de uma vez.
      - O app sugere a área de cada foto no aparelho. Ela confere e corrige em lote.
      - O álbum fica ligado: fotos novas postas nele depois entram sozinhas quando o app abre.
      - Para listar os álbuns, o app pede acesso às fotos. O texto do pedido passa a dizer isso. Nada sai do aparelho.
      - O seletor de fotos avulsas continua.
    - **Entra na 1.0: passo a passo visual, dentro do app**, com uma imagem simples por passo:
      1. criar a pasta no Pinterest;
      2. baixar as imagens para o iPhone;
      3. juntar tudo num álbum do Fotos;
      4. importar o álbum no Lumea e conferir as áreas;
      5. pôr os murais trocando na tela de bloqueio.
    - **Leitura do Gerente sobre os sites que baixam uma pasta inteira do Pinterest:**
      - Vanessa usou um desses sites para baixar a pasta dela num .zip.
      - O app continua sem citar nem pôr link para esses sites (decisão 44): eles copiam o Pinterest em massa, o que as regras do Pinterest proíbem, e a Apple pode recusar um app que leve a isso.
      - O guia ensina o "Baixar imagem" do próprio Pinterest. Para quem já tem um .zip, mostra como abrir no app Arquivos e salvar todas as imagens no Fotos, sem dizer de onde o .zip veio.
    - **iCloud:** a linha "Em breve" sai da 1.0. O backup do próprio iPhone já guarda os dados do app.

47. **Achados da Vanessa no iPhone viram a rodada 6b; três escolhas do Gerente** (19/12/2026, pela delegação da decisão 45).
    - **Os achados dela:**
      - fotos sem relação com a meta nos murais, com as 228 fotos do álbum "Sem área";
      - "Só as minhas fotos";
      - os murais criados aparecem logo depois de gerar;
      - aba Murais com um mural por vez;
      - aba Metas com seções que abrem e fecham;
      - tela de bloqueio em passo a passo visual;
      - assinatura que dá para testar, sem "—" nos preços.
    - **Regra dos murais:** cada mural usa uma área só, preferindo o subtema da meta. Foto "Sem área" nunca entra. No modo "Só as minhas", área sem foto não gera mural.
    - **Metas concluídas não contam no limite de 3 do plano grátis.** O limite vale para as metas ativas, para não castigar quem chega lá.
    - **Murais fixados com fotos de outra área:** são consertados uma vez, porque o erro foi do app. Continuam fixados e mantêm a frase.
    - **Passos sem data:** ficam só dentro da própria meta, em "Suas metas". Hoje e Esta semana mostram só passos com data e hábitos. Não entra seção nova.
    - **Tela de bloqueio:** o caminho principal é "Embaralhar fotos" com o álbum "Lumea". O atalho é opcional. O iOS não deixa app criar automação nem trocar o papel de parede sozinho.

48. **Murais de verdade: biblioteca, áreas misturadas e separação inteligente de fotos** (Vanessa e Gerente, 21/12/2026).
    - **Palavras dela:** "precisa ter algum lugar para ver os outros murais gerados, os murais por áreas também, ou os murais gerais ali, porque tem que ter a opção de gerar mural de diferentes áreas juntos" e "Encontre alguma forma mais inteligente ali de categorizar as imagens para que funcione realmente".
    - **Causas encontradas no código:**
      - quase nenhuma foto dela foi para Carreira (tabela pequena; café ia para Saúde, frase para Desenvolvimento);
      - cada toque gera só 3 murais (até 19 fotos);
      - o resultado era uma fileira fixa de miniaturas;
      - os murais novos iam para o fim da lista, e a aba abria no de hoje;
      - no plano grátis, os outros murais sumiam sem aviso.
    - **Volta o mural misturado, revendo a decisão 47:** de 1 a 3 áreas escolhidas, ou "Meu ano" com todas as áreas que têm meta ativa. Continua proibido: foto de área que ela não escolheu, e foto "Sem área".
    - **Aba Murais vira biblioteca:**
      - filtros Todos, Favoritos, Misturados e uma ficha por área;
      - carrossel ou grade;
      - coração de favorito;
      - os novos primeiro;
      - os bloqueados do grátis aparecem com cadeado.
    - **Gerar:** uma folha com áreas, quantidade ("Usar todas as minhas fotos", até 12) e formato.
    - **Separação inteligente das fotos**, em camadas, tudo no iPhone e sem custo:
      1. texto na imagem com palavras-chave;
      2. SigLIP 2 (Google, Apache 2.0), que entende a imagem;
      3. aprende com as correções dela;
      4. etiquetas da Vision como reserva.
      - Meta: 85% certas. O que sobrar vai para "Organizar fotos", uma por uma, com as 3 áreas mais prováveis em botões.
      - O modelo aumenta o app em cerca de 90 MB, aceito.
      - MobileCLIP, da Apple, foi descartado: a licença dos pesos proíbe uso comercial.
    - **Também entram:**
      - editor com formato 4, 6 ou 9, ordem das fotos, título e frase;
      - pré-visualização da tela de bloqueio;
      - "Murais desta meta";
      - modo de teste "Plano completo (teste)", só em build de desenvolvimento.
    - **Fica fora da 1.0:** mural livre de arrastar e redimensionar, IA paga, e imagem gerada por IA.
    - **Onboarding novo:** na rodada 7b, no molde de `docs/onboarding/REFERENCIA_FLUXO.md` (só estrutura).

49. **Onboarding novo, no molde da estrutura do app de referência** (Vanessa e Gerente, 21/12/2026).
    - **Fluxo:**
      - um toque por tela;
      - telas condicionais (Fé, "por que não deu");
      - fotos pelo seletor do sistema, sem pedir permissão;
      - demonstração na tela de bloqueio desenhada, com o mural dela;
      - "mais sonhos" antes do plano;
      - compromisso de segurar;
      - resultado;
      - oferta **com saída**;
      - "o que vem a seguir" com lembrete e tela de bloqueio, uma permissão por tela.
    - **Fica fora:** rastreio de anúncios, som, gráfico de "dois futuros", oferta sem saída, conteúdo remoto, e estatística sem fonte.
    - **Respostas do Gerente ao Programador (7a):**
      - a chave de teste vale com `DEBUG` ou `PERSONAL`, e o Archive usa Release, sem a chave;
      - "Trocar só entre os favoritos" fica no guia da tela de bloqueio;
      - o SigLIP 2 não tem NOTICE, só a licença e a atribuição;
      - o `SigLIPImagem.mlpackage` (~93 MB, 8 bits) entra no repositório pelo Mac, num ramo próprio.

## Decisão 50 · Achados do 1º teste do onboarding novo (21/12/2026)

- **Versão de teste toda liberada:** a chave "Tudo liberado (teste)" começa ligada. Desligar serve só para ver o grátis. Não existe no Release.
- **Teclado:** em todo campo de várias linhas, o Enter fecha o teclado. Há um "OK" acima do teclado, e arrastar a tela também fecha.
- **Ideias do sonho:** seleção múltipla.
- **Fotos no onboarding:** um álbum inteiro como 1º caminho; uma a uma (até 9) como 2º. A tela diz para que servem as fotos.
- **"O que você já usou":** sai o Pinterest; entram agenda ou planner, caderno ou diário e alarmes e lembretes.
- **Primeiro passo → "Seu plano":** onde está hoje, foco principal (vários) e sugestões para marcar, agrupadas por todo dia, semana, mês e uma vez, editáveis, mais um passo próprio, até 6. O mesmo no "+" de Metas. Revisa a tela 10 da decisão 49.
- **Áreas sem teto de 3:** no onboarding e em "Gerar murais". Cada mural continua com até 3 áreas, repartidas entre os murais. O grátis continua com 3 metas.
- **Pergunta aberta à Vanessa:** se o grátis pode gerar um mural novo no lugar do que tem.

## Decisão 51 · Álbum de verdade, só as minhas fotos, área Estudos e passos para escolher (21/12/2026)

- **Álbum "Lumea":** o app cria o álbum por um botão claro, no guia da tela de bloqueio e no fim do onboarding. O álbum espelha os murais da troca do dia: tira as imagens velhas do álbum, sem apagar do Fotos. A aba Murais nunca diz "ativa". No iOS 27 a opção chama "Fotos Aleatórias".
- **"Só as minhas fotos":** a pergunta aparece na hora de trazer fotos. Vem marcada quando a pessoa traz 9 fotos ou mais.
- **Murais:** nunca repetem a mesma foto; com fotos de menos, usam um formato menor.
- **Área nova, Estudos:** idiomas, leitura, cursos, faculdade, provas. Desenvolvimento pessoal fica com disciplina, hábitos e mente. Fotos novas de Estudos para o pacote dependem do OK da Vanessa para baixar; até lá, usa as do pacote que mostram livro e estudo.
- **Passos:** sugestões para marcar, nada pré-marcado, "+ Escrever o meu" em cada frequência; "uma vez" é tarefa, não hábito. As sugestões vêm de pesquisa em livros e apps de hábito (P4, `docs/pesquisa/ATIVIDADES_PRATICAS.md`).
- **Guia das fotos:** ensina o "Baixar imagem" do próprio Pinterest e a criar o álbum no Fotos. Não cita site que baixa a pasta em zip: esses sites copiam o conteúdo de forma automática, o que os termos do Pinterest não permitem, e a Apple pode recusar o app (regra 5.2.3).

## Decisão 52 · Pesquisa antes do desenho novo (21/12/2026)

- **Pedido dela:** "faça uma pesquisa prévia antes ali de definir para que fique algo intuitivo... os pontos científicos... deixe mais clean, mais limpo o aplicativo".
- **Agora seguem só os bugs claros da 7c:** 62, 63, 64, 65, 66, 68, 69, 70 e 71. Os itens 67, 72 e 73 (o plano com sugestões, a área Estudos no código e os passos para marcar) esperam a rodada 8, revistos pela pesquisa.
- **Pesquisa:**
  - **Pesquisador:** P4, a ciência das metas e dos murais; P5, os apps de referência e o app mais limpo; P6, as áreas e as fotos;
  - **Redator:** os passos práticos (R22.2), com livros de hábito e aprendizagem e apps de hábito.
- **Regra das fotos (dela):** paisagem (rio, cachoeira, montanha, praia, cidade) é de Viagens.
- **Depois da pesquisa:** o Gerente decide o desenho da rodada 8 (app mais limpo, plano, áreas) e mostra a ela um resumo visual antes de programar.
- **Fotos do pacote (classificador, rodada 2):** a "mulher de chapéu olhando o mar" de Finanças · liberdade passa para Viagens (regra dela). Finanças · liberdade ganha fotos novas no mesmo lote das de Estudos, que depende do OK dela. As 14 fotos de livro, estudo e formatura passam para Estudos, e as 13 paisagens passam para Viagens.
- **Subtemas de Estudos (os nomes do Redator valem para todos):** `studies.languages`, `studies.reading`, `studies.course` (curso ou faculdade, com capelo e diploma) e `studies.exams` (provas e concursos).
- **Revisão no mesmo dia:** a área Estudos entra já, no código (item 72a), porque o conteúdo do Redator depende dela e ela pediu essa área com todas as letras. Esperam a rodada 8 o plano com sugestões, os passos para marcar, as fotos novas do pacote e os vetores do SigLIP.

## Decisão 53 · Começar do zero, e "Seu plano" sai na frente (22/12/2026)

- **Pedido dela:** "não consigo ver, por exemplo, a sugestão de novas metas e tal, porque eu acho que eu já preenchi [...] as informações nesse aplicativo. Tem como dar um reset para eu começar do zero?"
- **"Começar do zero (teste)"**, em Você, só nas versões de teste. Apaga o que o app guarda (metas, murais, cópias das fotos, álbum ligado, lembretes) e abre como recém-instalado. Não mexe nas fotos do iPhone nem no álbum Lumea. A chave "Tudo liberado (teste)" fica como ela deixou.
- **As sugestões de passos (itens 67 e 73) saem da espera da decisão 52**, como rodada 8a. São pedido dela, a pesquisa e o conteúdo das 11 áreas estão prontos, e ela está procurando por elas no app.
- **Continuam esperando ela olhar o desenho:** as 4 abas novas, o Hoje, a grade de Murais, Você e as 12 áreas. As cerca de 70 fotos novas só são baixadas com o OK dela.

## Decisão 54 · As fotos num pedido só, e o mural segue o assunto da meta (23/12/2026)

- **Pedidos dela:**
  - "não faz sentido a pessoa ter que adicionar 2 vezes [...] no final de preencher ali o quiz, ter essa questão ensinando sobre como anexar as próprias imagens ou usar a do sistema";
  - "uma meta sobre idioma, e nos murais tá vindo fotos ali, nada a ver, tipo fotos de pinturas [...] pegue novas imagens no banco que a gente tem para fazer mais sentido ali para essas metas que são comuns, né, de idioma, de concurso, e veja o que mais que está faltando".
- **Fotos no início (revisa as decisões 49 e 50):**
  - as perguntas, o plano e o compromisso vêm primeiro; as fotos vêm no fim, logo antes de montar os murais;
  - uma tela pergunta "Usar as minhas fotos" ou "Usar as fotos do Lumea"; com as dela, a tela seguinte ensina em 3 passos com desenho e traz o álbum inteiro;
  - "uma a uma" não tem mais o limite de 9 (nem o de 30 em Suas fotos);
  - o guia que abria sozinho depois do início saiu: era o segundo pedido;
  - "Some outras áreas ao seu ano" saiu: repetia a tela das áreas, que já não tem teto.
- **Mural pelo assunto da meta (`FotosDaMeta.swift`):**
  - o assunto sai das palavras da meta, mesmo que ela esteja guardada em outra área;
  - 13 assuntos novos com fotos próprias: academia, beleza, carro, escritório, tecnologia, bebê, cachorro, gato, reforma, passaporte e mala, cozinha, dança e fotografia. Idiomas e provas, que não tinham nenhuma, ganharam 12 cada;
  - destino: quem escreve Japão vê Japão. Foto de um lugar nunca entra na meta de outro. Meta de idioma ganha fotos de onde ele é falado;
  - os murais que já existem se consertam uma vez, ao abrir a versão nova. Favorito não muda.
- **Fotos novas:** 257, do Pexels, com o pedido dela acima. O pacote foi de 252 para 509 (76 MB). Sem rosto reconhecível, sem marca e sem passaporte de outro país.
- **Continuam esperando ela olhar o desenho:** as 4 abas, o Hoje, a grade de Murais, Você e as 12 áreas.

## Decisão 55 · Conta opcional com a Apple, assinatura completa e o app pronto para a loja (28/12/2026)

- **Pedido dela (23/12):** "Comece a programar tudo que está faltando em relação à criação de conta, de acordo com os requisitos da Apple, o que ainda falta no próprio aplicativo para funcionar [...] de pagamento, tudo o que está faltando, porque aí depois eu só vou fazer os testes". E: "quando aparece usar as minhas fotos ou da Lumea, eu não vi a opção de incluir as fotos".
- **Conta (revê a 29, "sem login"):**
  - entra-se com **Iniciar Sessão com a Apple**; não há senha nossa, e o app não pede nome nem e-mail;
  - o que ela fez fica no **iCloud dela** (banco privado do CloudKit), sem servidor nosso e sem custo. A 36 continua valendo;
  - é **opcional**: a Apple não deixa exigir conta de um app que funciona sem ela (5.1.1(v)). Aparece em Você, no fim do início e em "Já tenho conta";
  - dois aparelhos se juntam sem perder nada: as regras estão no Core (`Conta.swift`), com testes. Conta apagada, iCloud de outra pessoa ou versão mais nova nunca apagam o que está no iPhone;
  - **Apagar conta** fica dentro do app, apaga o iCloud e, se ela quiser, o iPhone. Avisa que a assinatura é cobrada pela Apple e mostra o último passo nos Ajustes (nota técnica TN3194, para quem não tem servidor).
- **Assinatura:**
  - tela "Sua assinatura" em Você: estado, gerenciar e cancelar, restaurar, usar um código, pedir reembolso, termos e privacidade;
  - a oferta diz o que entra, quanto custa e que renova sozinha. As datas do teste só aparecem para quem vai começar o teste (antes apareciam também no mensal);
  - pagamento recusado pela Apple tem aviso e caminho.
- **O que mais faltava para funcionar:**
  - **Lembretes:** a linha em Você não fazia nada para quem já tinha lembretes. Agora liga, desliga e escolhe até 3 horários. Horário antes das 7h era aceito e nunca chegava: corrigido;
  - **Tela de bloqueio** em Você dizia "Ativa" sem saber. Agora diz quantos murais o álbum tem, ou "Configurar";
  - **Privacidade e Ajuda** abrem dentro do app, sem depender de site;
  - **ícone** (provisório, opção D de `docs/icone/`) e tela de abertura.
- **Fotos no início:** os botões "Escolher um álbum" e "Escolher fotos uma a uma" ficam na própria tela das fotos, com "Como juntar suas fotos no Pinterest" embaixo. O modo ensaio passou a mostrar as fotos dela de verdade, sem gravar.
- **Só nas versões de teste:** Você > Ferramentas de teste, com a chave de tudo liberado, a assinatura de mentira, rever o início, começar do zero e o que veio na instalação.
- **Separação das fotos dela:** ela autorizou baixar o modelo ("pode baixar o modelo"). O modelo aprendeu os 13 assuntos novos.
- **Continuam esperando ela olhar o desenho da rodada 8:** as 4 abas, o Hoje, a grade de Murais e as 12 áreas.

## Decisão 56 · O desenho novo no app, e as 12 áreas (28/12/2026)
Vanessa: "Pode finalizar de programação o que está faltando". Era o "sim" que faltava para o desenho da rodada 8 (https://claude.ai/artifact/8tw8p94BvrQ6CBwPjn1HoM) e para as fotos das áreas novas. É a **rodada 10**.

**As 4 abas**
- **Hoje** é a primeira tela: o mural do dia, os passos de hoje e, no máximo, um convite por vez (foco do mês, depois revisão da semana, depois tela de bloqueio). Tocar no círculo marca; tocar no texto abre a meta. Passo de outro dia diz "desde 20/12", nunca "atrasado".
- **Metas**: um "+" só, cartões com o progresso da semana, e um "…" em cada meta (deixar em foco, editar, pausar, concluir, apagar). Antes havia 3 botões para criar meta.
- **Murais**: grade com Todos, Favoritos e Área. Tocar abre em tela cheia, e arrastar passa para o próximo. Gerar tem um caminho só: áreas (quantas quiser juntas), fotos e, em "Mais opções", quantidade e formato. O mural da meta nova sai sozinho e já aparece aqui.
- **Você** em grupos: tela de bloqueio, lembretes, fotos, plano e conta, ajuda. Cada linha diz o estado de verdade. "Fotos dos murais" e as imagens de fé ficam aqui.

**12 áreas** (antes 11)
- Entra **Autocuidado e beleza** (pele, cabelo, estilo, ritual, amor-próprio).
- Mudam de nome e de tamanho: **Finanças e conquistas** (ganha compras), **Família e amigos** (ganha amigos, que saiu de Lazer) e **Lazer e hobbies** (ganha shows e festas). Espiritualidade ganha paz e propósito.
- Quem já usa não perde nada: as metas e os murais continuam na área em que estavam.

**Regras das fotos, na ordem:** quem aparece; o que a pessoa faz; o objeto principal; horizonte (mar, rio, cachoeira, montanha, cidade) é Viagens; empate vai para a área de uma meta dela; sem nada disso, "Organizar fotos". Pessoa meditando na praia fica em Espiritualidade (escolha minha; ela pode trocar).

**Tela de bloqueio:** os nomes dos botões do iPhone foram conferidos no site da Apple em 28/12/2026. O print que eu tinha pedido não é mais preciso.

**O que a revisão independente mudou:**
- Em "Gerar murais", "Só as minhas" vale para os murais daquela vez e não mexe nos outros. A escolha geral continua em Você.
- "Só as minhas" só liga com 4 fotos dela, com área. Antes disso, a tela diz quantas faltam ou leva a "Organizar fotos".
- O lembrete do dia traz um passo da meta. Sem passo naquele dia, fala do mural.
- Passo sem data aparece um por dia em Hoje, na ordem.
- "Um vision board novo todo dia" saiu dos textos: o app troca entre os murais que a pessoa tem.

**O mural segue o assunto exato da meta** (o que faltava no pedido dela de "algo mais inteligente", decisão 54)
- Antes, a meta puxava as fotos do tema: "correr uma maratona" trazia também piscina e quadra de tênis. Agora cada foto do pacote pode ter um assunto exato (`assuntos` no manifest: corrida, natação, cabelo, unhas, moto), e a meta que cita o assunto usa primeiro as dele e nenhuma de outro.
- Todo mural da meta ganha a sua parte do assunto principal, mesmo quando são poucas fotos. Quando faltam, completam as de temas vizinhos. As de outro assunto só entram se não sobrar mais nenhuma, e aparecem em "Trocar foto".
- Entraram **76 fotos** do Pexels para o que faltava: corrida, natação, bicicleta, bola, luta, água, maquiagem, dentes, moto, celular, contas, cozinha, plantas, costura, crochê, xadrez, barraca, palco, cinema, dança, medicina e cruzeiro. Todas olhadas uma a uma; sem rosto reconhecível e sem marca.
- Conferi a olho os murais de 197 metas comuns, e o que vi virou teste (`FotosDaMetaTests`).
- Os murais que ela já tem se corrigem uma vez, ao abrir a versão nova. Os favoritos não mudam.

**Separação das fotos dela, com as 12 áreas:** 90,1% das 657 fotos do pacote caem na área certa pela tabela de cenas (`docs/pesquisa/AREAS_E_FOTOS.md`, seção 5), e 84,5% das que ficaram de fora da calibração. Com o arquivo da rodada 9 seriam 76,3% e 73,3%. Detalhes em `ferramentas/siglip/README.md`.

**Escolhas minhas, para ela mudar se quiser:** "usar todas as minhas fotos" fica em "Mais opções"; depois de gerar, os murais novos abrem em tela cheia; meta pausada continua podendo aparecer no mural do dia, mas não cobra passo nem lembrete; o dia da revisão da semana fica em Lembretes.

## Em aberto
- **Para mandar à Apple, só ela ou o namorado podem resolver** (`docs/loja/PASSO_A_PASSO.md`; `App/scripts/pronto_para_loja.py` diz o que falta):
  - nome de quem responde pelo app (o titular da conta) e e-mail de contato;
  - onde publicar as páginas de privacidade e suporte;
  - contrato de apps pagos, impostos e banco;
  - ícone definitivo e nome definitivo.
- Verificação em duas etapas no GitHub da Vanessa e na conta da Apple do namorado (ela adiou em 12/12/2026).
- Voz e visualizações: ficam para a 1.1 (decisão 46).
- Imagens de fé só quando a meta pede (leitura da 26; confirmar).
- Nome definitivo (Lumea é de trabalho; busca no USPTO e em Singapura com a Vanessa).
- Pacote de imagens: 657 fotos nas 12 áreas (decisões 45, 54 e 56).
- Onboarding novo no molde do Do It For: falta a análise, que só roda no Mac (ramo `mac-onboarding`). Depois, Redator e Programador fazem o do Lumea.
- Confirmação por escrito do Pexels e do Unsplash para o uso em murais (opcional; a oferecer à Vanessa).
