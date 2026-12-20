# Fluxo de referência: onboarding de um app já publicado

Feito no Mac em 20/12/2026, a pedido da Vanessa. O app de referência é de uma pessoa próxima dela, que concordou com o estudo.

**O que este documento é:** um resumo da **estrutura** do fluxo de entrada desse app, escrito com palavras próprias.

**O que ele não traz:** código, textos de tela, imagens, nomes ou marca do outro app. As perguntas dele são sobre outro assunto; aqui aparecem só pelo **tipo** (escolha única, várias escolhas, número, foto). Este repositório é público, por isso o app não é nomeado.

Base do estudo:
- a ordem das telas do arquivo de conteúdo padrão;
- as regras de avançar, voltar, progresso e retomada;
- o coordenador do fluxo (permissões, oferta e configuração).

## Em números

- **25 telas no caminho padrão**, mais 2 que só aparecem conforme a resposta.
- Depois delas vêm **2 fases fora da sequência**:
  - o pedido de notificações;
  - a configuração do recurso principal, que tem a sua própria permissão.
- Quase todas as telas são **um toque só**. Digitar só aparece em campos opcionais ("outro", nomes), sempre com "depois".
- O conteúdo das telas (ordem, perguntas e textos) vem de um **arquivo**. Ele pode ser trocado de fora sem versão nova do app, e há uma cópia embutida de reserva.

## A ordem, em blocos

| # | Bloco | O que a tela pede ou mostra | Tipo de resposta |
|---|---|---|---|
| 1 | Abertura | Uma pergunta pessoal simples, sobre fotos de pessoas. Tem a opção "prefiro não dizer". | Escolha única, avança no toque |
| 2 | Abertura | Faixa de idade | Escolha única |
| 3 | O que quer | O que a pessoa quer ter mais na vida | Várias escolhas |
| (3b) | O que quer | Nomes das pessoas ligadas ao objetivo. **Só aparece** se ela escolheu uma opção específica na tela 3. | Campos opcionais, com "depois" |
| 4–5 | Como é hoje | Hábitos atuais e o que mais atrapalha | Várias escolhas, com campo "outro" |
| 6 | Você não está só | Um número do mundo real, igual para todos | Só leitura, um botão |
| 7–8 | Como é hoje | Quanto tempo perde por dia e em que momentos | Número (faixa) e várias escolhas |
| 9 | O que já tentou | Soluções que ela já usou | Várias escolhas |
| 10 | Quem motiva | Se existe alguém especial que a motiva | Escolha única |
| 11 | Respiro | Mensagem curta de agradecimento que entra e some sozinha | Sem botão |
| 12 | Por que não deu | Explica por que o que ela tentou falhou e o que o app faz diferente. **Só aparece** para certas respostas da tela 9, com texto conforme a resposta. | Só leitura |
| 13 | Põe a mão | Escolher fotos pessoais pelo seletor do sistema, que **não pede permissão** | Fotos, com "escolho depois" |
| 14 | Prepara a prática | Som, as fotos dela se juntando, duas mensagens que somem sozinhas | Sem botão |
| 15 | Demonstração | Uma tela inicial de iPhone desenhada; ela toca num app de mentira e vive o momento principal do produto em modo de ensaio, com as fotos dela. Depois, uma seta por vez (1 de 3, 2 de 3, 3 de 3 e um P.S.) explica cada parte. Para seguir, ela toca no botão principal da própria tela. | Toques guiados |
| 16 | Recompensa | O que ela vê depois de usar certo: uma barra de hábito crescendo | Só leitura |
| 17 | Recompensa | Um slide do caminho de progresso ao longo do tempo | Só leitura |
| 18 | Mais sonhos | Pouco antes do plano, a chance de somar outros objetivos, com uma opção para não somar nenhum | Várias escolhas |
| 19 | Compromisso | Sim ou não. O sim é um botão de **segurar**, com vibração que cresce. As duas respostas seguem em frente. | Segurar ou tocar |
| 20 | Montando | Um anel vai a 100% em cerca de 4,5 segundos enquanto quatro etapas se marcam, com som e vibração no fim. Não tem voltar. | Sem botão |
| 21 | Resultado | Lista do que ela respondeu, sem julgamento | Só leitura |
| 22 | Dois futuros | Gráfico de 12 meses: uma linha sobe (com o app) e outra desce (se nada mudar). Os números saem da resposta de tempo da tela 7, e os marcos aparecem conforme a linha passa por eles. | Só leitura |
| 23 | Oferta | O plano dela apresentado como pronto, com as fotos dela e **três planos**. Sem X e sem voltar; só "restaurar". | Escolher plano e assinar |
| 24 | Parabéns | Comemoração com confete. **Só depois de uma compra.** | Um botão |
| 25 | O que vem a seguir | Um caminho com os passos que faltam (lembretes, configurar o recurso principal). Cada passo concluído ganha uma comemoração curta. | Um botão por passo |

Depois da tela 25:
- **Fase de notificações:** só se o iPhone ainda não perguntou.
- **Fase de configuração:** a permissão do recurso principal e a escolha do que configurar, até a tela de "pronto".

## Quando pede cada permissão

- **Fotos:** nunca pede acesso à galeria no quiz. A escolha de fotos usa o seletor do sistema, que dispensa permissão.
- **Rastreio de anúncios:** existe porque o app mede anúncios. Vem com uma tela própria de uma linha antes do aviso do iPhone, logo **antes da oferta**. Uma chave remota pode passar esse momento para **depois do início do teste grátis**. Aparece uma vez só, e o app funciona igual para quem recusa.
- **Notificações:** **depois do pagamento**, quando a pessoa toca para começar a configuração.
  - Se recusar, segue em frente. O app oferece religar depois, onde os lembretes estiverem desligados.
  - Se aceitar, ganha uma comemoração curta.
- **Permissão do recurso principal**, sem a qual o app não funciona: dentro da configuração, também depois do pagamento.
  - Se recusar, a tela fica com "Tentar de novo".
  - Se o sistema der erro (e não for um "não" da pessoa), a mesma tela explica o que fazer, com "Abrir Ajustes" e um contato.

Toda tela de permissão tem três coisas:
1. **o desenho do aviso do iPhone**, numa moldura, para a pessoa reconhecer;
2. **uma linha** dizendo o que ela ganha;
3. **um botão "Continuar"**.

Depois de uma recusa da Apple pela regra 5.1.1(iv), o app tirou duas coisas: frases dizendo em que tocar e qualquer destaque no "Permitir" do desenho.

## Como mostra o progresso

- **A barra de progresso aparece da tela 2 até o gráfico (tela 22)** e só cresce para frente.
- Ela some nas telas que ocupam a tela toda: a demonstração, o "montando" e uma citação de tela cheia.
- Nas mensagens que somem sozinhas ela continua visível, para não parecer que piscou.
- **O voltar** existe em quase todas as telas. Fica fora em quatro lugares:
  - a abertura;
  - a oferta;
  - as telas depois da oferta;
  - as telas que saem sozinhas.

  Ao voltar, ele **pula** as telas que somem sozinhas e as condicionais que não apareceram.
- **Cada resposta é salva na hora**, junto com a última tela concluída. Se o app fechar, ele reabre na tela certa.
  - Quem já fez o quiz antes, ou já tem assinatura nessa conta da Apple, é reconhecido e pula direto para o que falta.
- Na configuração depois da oferta, o progresso vira um **caminho de passos**, com o passo atual marcado.

## Onde entra a assinatura

- A oferta é a **tela 23**. Antes dela vêm:
  - o compromisso;
  - o "montando";
  - o resultado;
  - o gráfico.
- Essa ordem faz a pessoa chegar à oferta depois de ter dito "sim" e de ter visto o plano dela.
- A tela não tem saída além de assinar ou restaurar. Depois de uma compra vem o "Parabéns".
- O lembrete do fim do teste grátis é agendado na compra e reagendado assim que o iPhone responde sobre as notificações.

## O que torna o fluxo fácil

1. **Um toque por tela.** Quase nada para digitar, e o que é digitável tem "depois".
2. **Toda resposta volta mais tarde.** Por exemplo:
   - o tempo vira os números do gráfico;
   - o que ela já tentou escolhe o texto da tela "por que não deu";
   - as fotos entram na demonstração e na oferta;
   - a lista do resultado repete tudo.
3. **Telas que só aparecem quando fazem sentido.** As condicionais somem para quem não precisa delas.
4. **A pessoa vive o produto antes de pagar.** A demonstração usa as fotos dela, e as explicações aparecem uma de cada vez, sobre o que ela acabou de fazer.
5. **Respiros sem botão** entre os blocos, para dar sensação de conversa.
6. **Permissões só depois do "sim" e do pagamento**, uma por tela, com o desenho do aviso. Recusar uma opcional não trava nada.
7. **Clima que muda por bloco.** O fundo animado e o som mudam conforme o capítulo (sobre você, esperança, demonstração, oferta, configuração).
   - Há um botão para desligar o som.
   - O movimento se reduz quando o iPhone pede.
   - Com letra muito grande, as setas viram um cartão embaixo.
8. **Medição de cada tela e de cada resposta**, para ver onde as pessoas desistem.
9. **Texto trocável sem nova versão**, pelo arquivo de conteúdo remoto.

## O que pode servir ao Lumea (sem copiar)

- **Botão de segurar no compromisso**, com vibração que cresce. É um gesto forte e não exige texto novo.
- **"O que vem a seguir" como caminho de passos.** Encaixa nos dois passos do Lumea: lembrete e tela de bloqueio. Cada passo concluído ganha a sua comemoração.
- **Voltar que pula as telas que somem sozinhas**, e **retomar na tela certa** depois de fechar o app. A proposta do Lumea já prevê isso; vale garantir nos testes.
- **Reconhecer quem já assina** e pular a oferta, em vez de só o link "restaurar".
- **Tela de "por que não deu" só para certas respostas.** Na proposta do Lumea ela aparece para todos, com quatro textos; dá para manter assim ou condicionar.
- O Lumea **não precisa** de aviso de rastreio de anúncios (o app não mede anúncios). A permissão de fotos dele continua depois da oferta, no passo da tela de bloqueio.
