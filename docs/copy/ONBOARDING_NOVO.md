# Onboarding novo: textos das 16 telas (decisão 49, item 59)

Redator, 21/12/2026. Refeito na ordem do item 59 de `pedidos/PROGRAMADOR.md`. Substitui o rascunho de 19/12. **Só a estrutura** do app de referência serviu de molde: nenhum texto, nome ou arte dele foi usado.

> **Ordem no app desde 23/12/2026 (rodada 8b, decisão 54):** boas-vindas, áreas, fé, sonho, hoje, respiro, o que já usou, por que não deu, seu plano, compromisso, **fotos** (uma tela para escolher entre as dela e as do Lumea, e outra com o álbum), montando, demonstração, resultado, oferta, parabéns e o que vem a seguir. "Some outras áreas ao seu ano" saiu. Os textos novos das fotos estão em `App/scripts/traducoes.py`, no bloco "Rodada 8b".

Regras seguidas:
- **Nenhuma estatística, número do mundo ou promessa de resultado.** O respiro (tela 5) fala só do que a pessoa acabou de fazer.
- **Telas de permissão (16a, 16b):** uma linha do ganho e "Continuar". **Nunca** dizer em que tocar no aviso do iPhone (5.1.1(iv)). Recusar segue em frente.
- Sem pergunta na tela, sem culpa, PT neutro quanto a gênero, sem religião (fora a variante de fé, que não cita religião).
- {área}, {sonho}, {N} e preços são preenchidos pelo app. Preços vêm do StoreKit, nunca digitados.
- **[conferir]** = depende do desenho final ou da conferência no iPhone.

Botão de voltar (acessibilidade): "Voltar" / "Back". Fechar: "Fechar" / "Close". Continuar: "Continuar" / "Continue".

## 1 · Boas-vindas

| | PT-BR | EN |
|---|---|---|
| Título | Atinja seus objetivos e seus sonhos | Reach your goals and your dreams |
| Linha | Suas metas viram um plano e um vision board para ver todo dia. | Your goals become a plan and a vision board to see every day. |
| Botão | Começar | Start |
| Link | Já tenho conta | I already have an account |
| Apoio do link (ao tocar) | Verificando sua assinatura… | Checking your subscription… |
| Sem assinatura encontrada | Não encontramos uma assinatura. Você pode começar do zero. | We couldn't find a subscription. You can start fresh. |

## 2 · Áreas

| | PT-BR | EN |
|---|---|---|
| Título | Escolha o que você quer transformar este ano | Choose what you want to change this year |
| Linha | De 1 a 3 áreas. Dá para mudar depois. | 1 to 3 areas. You can change them later. |
| Fichas | As 10 áreas do app | The app's 10 areas |
| Aviso do 4º toque | Você pode escolher no máximo 3 áreas. Tire uma para escolher outra. | You can choose at most 3 areas. Remove one to pick another. |
| Botão | Continuar | Continue |

## 2b · Fé (só se marcou Espiritualidade)

| | PT-BR | EN |
|---|---|---|
| Título | Imagens de fé nos seus murais | Faith imagery in your boards |
| Linha | Você escolheu Espiritualidade. Diga como prefere seus murais. | You chose Spirituality. Tell us how you'd like your boards. |
| Ficha 1 | Incluir imagens de fé | Include faith imagery |
| Ficha 2 | Só paz, natureza e gratidão | Only peace, nature and gratitude |
| Apoio | Dá para mudar depois em Você. | You can change this later in You. |

## 3 · Sonho (uma tela por área em foco, a 1ª no onboarding)

| | PT-BR | EN |
|---|---|---|
| Título | Seu maior sonho em {área} | Your biggest dream in {area} |
| Linha | Toque numa ideia ou escreva com suas palavras. | Tap an idea or write it in your own words. |
| Fichas | Sugestões da biblioteca da área (sonhos de exemplo já escritos) | Library suggestions for the area (example dreams already written) |
| Campo (exemplo) | Escreva aqui | Write here |
| Link | Escolho depois | I'll choose later |
| Botão | Continuar | Continue |

## 4 · Hoje (o que mais atrapalha, várias respostas)

| | PT-BR | EN |
|---|---|---|
| Título | O que mais pesa hoje | What weighs most right now |
| Linha | Marque tudo o que for verdade para você. | Select everything that's true for you. |
| Fichas | Falta de tempo · Esqueço no meio do caminho · Perco a motivação · Não sei por onde começar · Outro | Not enough time · I forget along the way · I lose motivation · I don't know where to start · Other |
| Campo de "Outro" | Conte com suas palavras (opcional) | Tell us in your own words (optional) |
| Botão | Continuar | Continue |

## 5 · Respiro (sem botão, ~2,5 s)

| | PT-BR | EN |
|---|---|---|
| Mensagem | Escrever o que você quer já é começar. | Writing down what you want is already a start. |
| Variante (se pulou o sonho) | Cada passo pequeno conta. | Every small step counts. |

Sem número, sem estatística, sem fonte a citar.

## 6 · Já tentou (várias respostas)

| | PT-BR | EN |
|---|---|---|
| Título | O que você já usou | What you've used before |
| Linha | Marque o que já fez. Não há certo nem errado. | Select what you've tried. There's no right or wrong. |
| Fichas | Listas de tarefas · Apps de metas · Mural de papel · Pinterest · Nada ainda | To-do lists · Goal apps · Paper board · Pinterest · Nothing yet |
| Botão | Continuar | Continue |

("Pinterest" só como ficha de resposta, sem logo nem destaque: uso descritivo, confirmado pelo Gerente.)

## 6b · Por que não deu (só se marcou algo além de "Nada ainda")

Mostra o texto da primeira resposta marcada, na ordem das fichas. Só leitura, sem julgamento: diz o que o Lumea faz, não o que falhou.

| Resposta | PT-BR | EN |
|---|---|---|
| Listas de tarefas | **Um passo de cada vez**<br>No Lumea, cada meta vira passos pequenos, e o de hoje aparece primeiro. | **One step at a time**<br>In Lumea, each goal becomes small steps, and today's comes first. |
| Apps de metas | **Metas com imagem e frase**<br>Aqui cada meta tem fotos e frases suas, que mudam todo dia e lembram do seu porquê. | **Goals with pictures and phrases**<br>Here each goal has your own photos and phrases, changing daily to remind you why. |
| Mural de papel | **Seu mural, sempre à mão**<br>Seu mural passa a ficar no iPhone e muda sozinho na tela de bloqueio. | **Your board, always at hand**<br>Your board lives on your iPhone and changes by itself on the Lock Screen. |
| Pinterest | **Suas imagens, ligadas às metas**<br>No Lumea, suas fotos viram murais ligados às suas metas e aparecem todo dia. | **Your images, tied to your goals**<br>In Lumea, your photos become boards tied to your goals and show up every day. |
| Botão | Continuar | Continue |

## 7 · Suas fotos (seletor do sistema, sem pedir permissão)

| | PT-BR | EN |
|---|---|---|
| Título | Escolha até 9 fotos suas | Choose up to 9 of your photos |
| Linha | Fotos que combinam com o que você quer. O app não as envia para lugar nenhum. | Photos that fit what you want. The app doesn't send them anywhere. |
| Botão | Escolher fotos | Choose photos |
| Contagem | {N} de 9 escolhidas | {N} of 9 chosen |
| Botão (com fotos) | Continuar | Continue |
| Link | Escolho depois | I'll choose later |
| Apoio do link | Usamos as fotos do Lumea por enquanto. | We'll use Lumea's photos for now. |

## 8 · Montando (sem botão, sem voltar, ~3 s)

| | PT-BR | EN |
|---|---|---|
| Título | Montando seu primeiro mural | Building your first board |
| Linha | Juntando suas fotos e uma frase para você. | Putting together your photos and a phrase for you. |
| Linha 2 (aparece depois) | Quase pronto. | Almost ready. |

## 9 · Demonstração (tela de bloqueio desenhada)

| | PT-BR | EN |
|---|---|---|
| Título | Seu mural na tela de bloqueio | Your board on the Lock Screen |
| Dica inicial | Toque no mural para ver. | Tap the board to see. |
| Seta 1 de 3 | Este é o seu mural, com as suas fotos. | This is your board, with your photos. |
| Seta 2 de 3 | Esta é a sua frase de hoje. | This is today's phrase. |
| Seta 3 de 3 | Todo dia ele muda sozinho. | Every day it changes by itself. |
| Contagem | 1 de 3 · 2 de 3 · 3 de 3 | 1 of 3 · 2 of 3 · 3 of 3 |
| Botão (na 3ª) | Continuar | Continue |
| Letra grande (cartão embaixo) | Mesmo texto da seta, no cartão. | Same arrow text, in the card. |
| Acessibilidade (VoiceOver) | Mural de exemplo com as suas fotos e a frase de hoje. | Sample board with your photos and today's phrase. |

## 10 · Primeiro passo

| | PT-BR | EN |
|---|---|---|
| Título | Seu primeiro passo | Your first step |
| Linha | Para {sonho}, comece por aqui. | For {dream}, start here. |
| Cartão 1 (rótulo) | Primeiro passo | First step |
| Cartão 2 (rótulo) | Hábito | Habit |
| Botão | Fica assim | Looks good |
| Link | Editar | Edit |

## 11 · Mais sonhos

| | PT-BR | EN |
|---|---|---|
| Título | Some outras áreas ao seu ano | Add other areas to your year |
| Linha | Cada área ganha murais e passos. | Each area gets boards and steps. |
| Fichas | As áreas ainda não escolhidas | The areas not yet chosen |
| Botão (com escolha) | Continuar | Continue |
| Link | Por enquanto, só essas | Just these for now |

## 12 · Compromisso

| | PT-BR | EN |
|---|---|---|
| Título | Um compromisso leve com você | A gentle promise to yourself |
| Linha | Dar um passo pequeno por vez, nos dias em que puder. | Taking one small step at a time, on the days you can. |
| Círculo de segurar (21/12: alvo único, o círculo com a mão) | Toque e segure o círculo | Touch and hold the circle |
| Soltou antes | Continue segurando até o círculo fechar. | Keep holding until the circle closes. |
| Enquanto segura | Segure… | Keep holding… |
| Ao concluir | Combinado. | Done. |
| Botão do não | Agora não | Not now |
| Acessibilidade do segurar | Toque duas vezes e segure para se comprometer. | Double-tap and hold to commit. |

## 13 · Resultado (só leitura)

| | PT-BR | EN |
|---|---|---|
| Título | Seu ano, até aqui | Your year so far |
| Rótulos | Áreas · Seu sonho · Seu primeiro passo · Murais prontos: {N} | Areas · Your dream · Your first step · Boards ready: {N} |
| Linha | Tudo isso fica salvo, e dá para mudar quando quiser. | All of this is saved, and you can change it anytime. |
| Botão | Continuar | Continue |

## 14 · Oferta (com saída)

| | PT-BR | EN |
|---|---|---|
| Título | Seus murais já estão prontos | Your boards are ready |
| Linha | Teste grátis por 7 dias. | Free for 7 days. |
| Linha do tempo | Hoje: tudo liberado · Dia 5: lembramos que o teste acaba · Dia 7: cobrança de {preço anual}. Cancele antes, se quiser. | Today: everything unlocked · Day 5: we remind you the trial ends · Day 7: charge of {annual price}. Cancel before, if you like. |
| Plano anual | Anual · 7 dias grátis · {preço por mês} por mês | Annual · 7 days free · {price per month} per month |
| Selo (no plano anual) | Economize {N}% | Save {N}% |
| Plano mensal | Mensal · sem teste grátis | Monthly · no free trial |
| Botão | Começar 7 dias grátis | Start 7 days free |
| Saída | Continuar grátis | Continue free |
| Apoio da saída | O plano grátis tem até 3 metas e 1 mural. | The free plan has up to 3 goals and 1 board. |
| Rodapé | Restaurar compras · Termos · Privacidade | Restore purchases · Terms · Privacy |
| Fechar (X) | Fechar | Close |
| Preços não carregaram | Não foi possível carregar os preços agora. · Tentar de novo (botão de teste desligado até carregar) | We couldn't load the prices right now. · Try again |

O selo "Economize {N}%" é calculado pelo app: preço anual contra 12 mensais, com os preços vindos do StoreKit. Se o preço não carregar, o selo não aparece. Não usar "Mais escolhido" nem "Melhor valor" (sem venda que prove).

## 15 · Parabéns (só depois de uma compra)

| | PT-BR | EN |
|---|---|---|
| Título | Tudo liberado | Everything unlocked |
| Linha | Obrigado por estar aqui. | Thank you for being here. |
| Linha (se for o teste) | Seu teste grátis de 7 dias começou. | Your 7-day free trial has started. |
| Botão | Continuar | Continue |

Confete leve; com Reduzir Movimento, só um esmaecer.

## 16 · O que vem a seguir

| | PT-BR | EN |
|---|---|---|
| Título | O que vem a seguir | What's next |
| Linha | Dois passos rápidos. Dá para fazer depois. | Two quick steps. You can do them later. |
| Passo a | Lembrete · Um aviso por dia com o passo de hoje. | Reminder · One note a day with today's step. |
| Passo b | Tela de bloqueio · Seus murais trocando sozinhos. | Lock Screen · Your boards changing by themselves. |
| Botão por passo | Continuar | Continue |
| Link | Fazer depois | Do it later |
| Comemoração a | Lembrete pronto. | Reminder set. |
| Comemoração b | Tela de bloqueio pronta. | Lock Screen ready. |
| Ao terminar | Tudo pronto. Abra seus murais. | All set. Open your boards. |
| Botão final | Ver meus murais | See my boards |

### 16a · Permissão de notificações (uma linha do ganho)

| | PT-BR | EN |
|---|---|---|
| Título | Um lembrete por dia | One reminder a day |
| Linha do ganho | Receba o passo de hoje no horário que você escolher. | Get today's step at the time you choose. |
| Botão | Continuar | Continue |
| Se recusar | Sem problema. Dá para ligar depois em Você. | No problem. You can turn it on later in You. |

### 16b · Permissão de fotos (cria o álbum Lumea e abre o guia da tela de bloqueio)

| | PT-BR | EN |
|---|---|---|
| Título | Murais na tela de bloqueio | Boards on your Lock Screen |
| Linha do ganho | Criamos o álbum Lumea para seus murais trocarem sozinhos na tela de bloqueio. | We create the Lumea album so your boards change by themselves on the Lock Screen. |
| Botão | Continuar | Continue |
| Se recusar | Sem problema. Dá para ligar depois em Você. | No problem. You can turn it on later in You. |
| Depois | Abre o passo a passo de `GUIA_BLOQUEIO_VISUAL.md` (caminho principal). | Opens the steps in `GUIA_BLOQUEIO_VISUAL.md`. |

Nas duas: o desenho do aviso do iPhone numa moldura, **sem destacar botão nenhum e sem dizer em que tocar**.

## Notas para o Programador

- O texto de permissão oficial (Info.plist) continua o de `TEXTOS_1_0_SEM_AUDIO.md`.
- Nenhuma tela usa "Parabéns" fora da 15, nem pontuação, nem contagem de dias seguidos.
- Se uma resposta (tela 4 ou 6) for "Outro" ou "Nada ainda", nada é julgado: o fluxo segue igual.
