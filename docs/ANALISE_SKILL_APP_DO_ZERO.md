# Análise da skill `app-do-zero` contra o projeto Vision Board

Data: 10/12/2026. Skill lida em `C:\Users\vanes\.claude\skills\app-do-zero`, versão f9a17bd, de 10/12/2026.

Li por inteiro estes arquivos:
- SKILL.md, README;
- equipe, pesquisa, produto-e-copy, design, desenvolvimento;
- ios-nativo-mac, loja-apple, medicao-e-lancamento, modelos.

**Não li** `expo-windows.md` (escolhemos o app nativo) nem `tempo-de-uso-apple.md` (o app não bloqueia outros apps).

## Em uma linha

A skill confirma o caminho que seguimos: pesquisa → produto → esboço → código. Ela muda **como** vamos trabalhar daqui em diante, com um Gerente e funcionários, decisões numeradas e esboço antes de código. Também muda **quatro pontos do MVP**: widget, visualizações em áudio, a tela de preço e as perguntas do quiz.

## Onde estamos nas 6 etapas da skill

| # | Etapa | Estado | O que falta para passar |
|---|---|---|---|
| 1 | Pesquisa | Quase fechada | Ajustes de registro (abaixo) e "Nós" em cada tabela |
| 2 | Produto e copy | **Aberta** | Você aprovar a **frase-essência** e a **lista do 1º envio** |
| 3 | Design por esboço | Não começou | Esboço aprovado de cada tela do 1º envio (A/B/C no chat) |
| 4 | Desenvolvimento | Bloqueada | Etapas 2 e 3 + sua aprovação |
| 5 | Loja e revisão | — | — |
| 6 | Medição, preço, lançamento | Preço sugerido, não aprovado | Fechar preço **antes** das capturas |

O rascunho do onboarding que ofereci ontem é trabalho da etapa 3. Pela skill, ele vem **depois** da etapa 2.

## 1. Como trabalhar (equipe)

- **Um Gerente, e você só fala com ele.** Ele abre conversas-funcionário, confere o que volta e traz para você um link só. As conversas são:
  - Programador;
  - Redator;
  - Testador;
  - Auditor (só lê);
  - Pesquisador;
  - Web designer.
- **Nome de cargo em cada conversa**, por exemplo `VisionBoard · Gerente (coordenação)`. O Gerente usa o modelo mais capaz com esforço alto; o Programador, o segundo modelo com esforço alto.
- **Esta conversa não é um bom Gerente.** Há quatro motivos:
  1. ela está na pasta `carrossel`, que você mandou nunca usar para o app;
  2. já foi resumida uma vez;
  3. mistura assuntos do escritório;
  4. a memória automática do Claude é guardada **por pasta**, então uma conversa aberta em `C:\apps\vision-board` não enxerga a memória daqui.

  A skill manda abrir o Gerente na pasta do projeto, com um texto de passagem de bastão (modelo 10).
- **Quatro arquivos de memória do projeto**, que hoje não existem:
  1. diário do estado;
  2. registro numerado de decisões, que nunca reinicia;
  3. pedido atual de cada funcionário;
  4. próximas versões + banco de ideias.

  As decisões de 09/12 (app nativo, Mac do namorado, só iOS, GitHub privado) viram as decisões 1 a 4.
- **Funcionário nunca pergunta na tela.** Toda dúvida sobe ao Gerente. Todo pedido leva um teto de uso, com um trabalho pesado por vez.
- **Conflito com uma regra sua de outros projetos.** Lá, quem programa é o Codex CLI. Aqui, a skill põe o Programador como conversa do Claude. Para este app, sigo a skill, a menos que você diga o contrário.

## 2. Pesquisa: o que ajustar no que já fizemos

| Ponto da skill | Nosso estado | Ajuste |
|---|---|---|
| Preço e onboarding só valem **vistos no app** | Onboarding: visto no iPhone ✔ | A página de preços mistura preço visto no app com a "lista" de compras da loja: marcar cada um com selo |
| Selo em toda afirmação (visto / relatado / inferência) | Parcial | Acrescentar nas tabelas |
| "Documento interno" na 1ª linha + linha "Nós" em cada tabela | Falta | Acrescentar |
| Até 10 oportunidades PRODUTO/VENDAS com "Não copiar:" | Temos "manter/modificar/retirar/adicionar" | Reescrever no formato |
| **Nome de concorrente nunca sai do documento interno** | A página "Concorrentes Vision Board" está **pública** (qualquer pessoa com o link) | **Recomendo deixá-la privada.** Só você consegue mudar isso, no menu de compartilhamento do artefato |
| Não copiar: cronômetro de pressão, raspadinha, 5 estrelas antes do preço, quiz de 35 perguntas | Já vimos tudo isso nos concorrentes | Vira lista "Não copiar" fixa do nosso onboarding |

## 3. O que muda no MVP (seção 8 da pesquisa)

1. **Widget.** A Apple recusou o widget do app de origem por "só abrir o app" (4.4) quando estava vazio, logo após a instalação. O nosso widget é central, então ele fica. Regra nova: **todo estado do widget tem conteúdo que muda, inclusive no 1º minuto**, antes de a pessoa montar o mural. A saída é mostrar uma imagem da biblioteca e uma ação exemplo. Alternativa: deixar o widget da tela de bloqueio para a 1.1.
2. **Visualizações guiadas em áudio.** A pesquisa tirou do v1 a "biblioteca de afirmações com voz e música". Ontem fizemos o guia de estilo das visualizações. A pergunta da skill é: **o 1º envio precisa disso?** Decisão sua.
3. **Tela de preço (3.1.2(c)).** Ela precisa:
   - abrir com três linhas do que a pessoa recebe;
   - mostrar o **valor cobrado como o número mais destacado** (o anual inteiro, e não o "por mês");
   - não ter preço riscado nem "era X";
   - **não mostrar oferta quando a pessoa fecha o paywall**.

   A oferta de lançamento (1º ano US$ 19,99) só pode existir como oferta real da loja, sem valor antigo exibido.
4. **Quiz.**
   - Toda pergunta pessoal precisa de "Prefiro não responder" (5.1.1(v)).
   - O botão antes de qualquer pedido do sistema (notificação, fotos) diz só **"Continuar"**, nunca "toque em Permitir".
5. **Medição anônima.** Isso falta na pesquisa. O primeiro passo é escrever a promessa de privacidade numa frase, por exemplo: "seus sonhos e fotos não saem do seu aparelho, exceto o que você manda à IA". Depois se fecha a lista do que sai: só contagens com ids. A v1 sai **sem rastreio de anúncio** e **sem gravação de sessão**.
6. **Plano semanal.** O app de origem usa o semanal como âncora. Nós decidimos não ter semanal, e isso fica registrado como decisão nossa.

## 4. Produto e copy (etapa 2): o que a skill pede de você

- **Frase-essência** aprovada, com a lista de onde ela entra e onde não entra. Candidata da pesquisa: *o vision board que vira plano* / *See it. Plan it. Become it.* Antes de usar em loja, essa frase também precisa de busca de anterioridade.
- **Lista do que o 1º envio precisa ter.** O resto vai para "próximas versões".
- Texto começa pelo **resultado**: "resultado, por meio do recurso".
- Frase ditada por você é a opção A. O Redator só corrige e avisa o que corrigiu.

## 5. iOS no Mac do namorado

A skill assume o Claude Code **rodando no Mac**. O nosso plano era escrever no Windows e compilar no Mac dele por SSH. A recomendação que tiro da skill é:
- deixar o **Programador e o Testador rodando no Mac dele**, num Claude Code instalado lá;
- deixar o Gerente onde você estiver.

Coisas a começar já, porque demoram:
- **Conta Apple Developer paga (US$ 99/ano), em pessoa física**, porque a de empresa leva semanas. Sem ela não há TestFlight nem compra dentro do app. Só você cria a conta e paga.
- **Chave de API da loja com papel App Manager.** A de papel Developer não cria versão. A chave fica fora do git, e nenhum valor dela é escrito no chat.
- **Domínio, site com política e página de suporte.** Também contratos, impostos e banco no App Store Connect.
- **iPhone de teste sem assinatura ativa**, para testar o paywall.

Cuidados com o Mac dele:
- o login do Xcode cai 2 a 3 horas depois de entrar;
- ele precisa ficar acordado (`caffeinate`);
- o disco enche com builds;
- **simulador sempre mudo**.

## 6. Ordem que eu proponho

1. Você responde às decisões abaixo.
2. Eu crio, em `C:\apps\vision-board`, os quatro arquivos de memória do projeto e o texto de passagem de bastão.
3. Você abre o Gerente numa conversa nova nessa pasta e cola o texto.
4. O Gerente fecha a etapa 2 com você (frase-essência + lista do 1º envio + preço) e só então faz os esboços das telas (etapa 3).

## Decisões para você (responda com número e letra)

1. **Onde fica o Gerente.**
   - A) Conversa nova na pasta do app.
   - B) Continuar nesta.
   - Recomendo **A**, pelos quatro motivos da seção 1.
2. **Widget no 1º envio.**
   - A) Widget inicial e da tela de bloqueio, ambos com conteúdo desde o 1º minuto.
   - B) Só o inicial; o da tela de bloqueio vai para a 1.1.
   - Recomendo **A**, porque o widget é o diferencial; o risco se resolve com o estado vazio.
3. **Visualizações guiadas em áudio.**
   - A) Ficam para a 1.1.
   - B) Entram no 1º envio, com poucas faixas.
   - Recomendo **A**: atrasa menos o envio e dá tempo de produzir música original ou licenciada.
4. ~~**Onde roda o Programador.** A) Claude Code no Mac do namorado; B) no Windows, compilando por SSH no Mac dele.~~
   **Decidido (10/12/2026).** Vanessa: "desenvolver aqui pelo Windows e depois validar o que for necessário e indispensável pelo Mac."

   O que isso implica:
   - **No Windows:**
     - o código inteiro é escrito aqui;
     - as regras do app (metas, etapas, créditos, quiz, textos) ficam num pacote Swift separado, que compila e roda testes no Windows com o Swift oficial para Windows.
   - **Só no Mac:**
     - o que usa SwiftUI, WidgetKit, StoreKit e PhotoKit não compila no Windows;
     - build, simulador, assinatura e envio à loja;
     - instalação no iPhone;
     - compras de teste;
     - widgets reais e VoiceOver.
   - **Rede de segurança:** uma checagem automática de compilação no GitHub (Mac na nuvem) a cada envio. Ela pega erro de código antes de ocupar o Mac dele. Em repositório privado, o minuto de Mac é caro, então só rodam checagens curtas.
   - **Idas ao Mac:** agrupadas. Uma lista do que precisa do Mac por rodada, seguindo a regra da skill de "juntar tudo numa ida só".
5. **Conta Apple Developer.**
   - A) Criar já, em pessoa física.
   - B) Esperar o app ficar pronto.
   - Recomendo **A**, porque várias coisas só começam com ela.
