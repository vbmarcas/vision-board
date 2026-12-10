# Textos dos acessos — [NOME]

Redator, 10/12/2026. **Todas as frases abaixo são PROVISÓRIAS até a Vanessa aprovar.**
Base: docs/PERMISSOES_IOS.md. Cada acesso: (1) tela própria antes do aviso, (2) texto do aviso do sistema, (3) mensagem para quem recusa.
Botão da tela própria: só **Continuar** / **Continue**. Sem pergunta na tela e sem culpa na recusa.

Os textos do aviso (2) vão nos campos do Info.plist (Programador). Verdade conferida contra PERMISSOES_IOS.md; pontos a verificar no build estão marcados.

---

## 1. Fotos (leitura e gravação, para o álbum do app)

**1. Tela própria**

| | Título | Frase | Botão |
|---|---|---|---|
| PT-BR | Seu mural na tela de bloqueio | Para trocar a imagem sozinha, guardamos seus murais em um álbum só do [NOME]. | Continuar |
| EN | Your board on your Lock Screen | To rotate your images for you, we keep your boards in an album just for [NOME]. | Continue |

**2. Aviso do sistema** (NSPhotoLibraryUsageDescription; a mesma frase serve para NSPhotoLibraryAddUsageDescription)

- PT-BR: "O [NOME] cria um álbum com os seus murais para que o iPhone troque a imagem da tela de bloqueio. O app só mexe nesse álbum."
- EN: "[NOME] creates an album with your boards so your iPhone can rotate your Lock Screen image. The app only works with that album."

[verificar no build] "só mexe nesse álbum": o acesso é de leitura e gravação; o código tem de ler só o álbum do app. Se não for assim, trocar por "usa para criar esse álbum".

**3. Se recusar**

- PT-BR: "Tudo bem. Você ainda pode baixar ou compartilhar cada mural e usar como fundo de tela quando quiser. Se mudar de ideia, é só ligar em Ajustes."
- EN: "No problem. You can still download or share any board and set it as your wallpaper whenever you like. If you change your mind, you can turn it on in Settings."

---

## 2. Notificações

**1. Tela própria**

| | Título | Frase | Botão |
|---|---|---|---|
| PT-BR | Seu mural novo, na hora que você escolher | Um lembrete por dia com o mural, o seu passo de hoje e a visualização. | Continuar |
| EN | Your new board, right when you want it | One reminder a day with your board, today's step and your visualization. | Continue |

**2. Aviso do sistema.** O iOS mostra um texto fixo da Apple ("[NOME] quer enviar notificações") e **não aceita texto nosso**; a explicação está só na tela própria acima. Nada a colocar no Info.plist.

**3. Se recusar**

- PT-BR: "Sem lembretes, tudo bem: seu mural do dia continua te esperando na aba Hoje. Se quiser avisos depois, ligue em Você."
- EN: "No reminders, no problem: today's board is always waiting for you in Today. If you want reminders later, turn them on in You."

[verificar] nomes das abas "Hoje" e "Você" (decisão 21 ainda sem ordem final); ajustar se mudarem.

---

## 3. Microfone

**1. Tela própria**

| | Título | Frase | Botão |
|---|---|---|---|
| PT-BR | Suas afirmações, na sua voz | Grave as frases que fazem sentido para você e ouça nas suas visualizações. | Continuar |
| EN | Your affirmations, in your own voice | Record the words that matter to you and hear them in your visualizations. | Continue |

**2. Aviso do sistema** (NSMicrophoneUsageDescription)

- PT-BR: "O [NOME] usa o microfone só quando você toca em gravar, para guardar suas afirmações na sua voz."
- EN: "[NOME] uses the microphone only when you tap record, to save your affirmations in your own voice."

[verificar no build] se a gravação sai do aparelho (iCloud/servidor). Se sair, o texto precisa dizer; hoje não afirmo onde fica guardada.

**3. Se recusar**

- PT-BR: "Tudo bem, você pode usar as vozes prontas do [NOME]. Se quiser gravar a sua depois, ligue em Ajustes."
- EN: "That's fine, you can use [NOME]'s ready-made voices. If you'd like to record your own later, turn it on in Settings."

---

## Dúvidas para a Vanessa (não perguntei na tela)

1. A tela própria tem só "Continuar"; a pessoa sai dela voltando/fechando. Quer um segundo botão "Agora não"? (Pode ajudar quem teme o aviso; a Apple aceita se não induzir erro.)
2. "Ajustes" nas mensagens de recusa: o botão leva direto aos Ajustes do iPhone. Combinar com o Programador.
3. "[NOME]" nos avisos do sistema: o nome final precisa entrar antes do envio.
