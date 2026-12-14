# Textos provisórios da rodada 4e (R13)

Redator, 14/12/2026. **Tudo PROVISÓRIO até a Vanessa aprovar.** Fonte: `.relatos/programador-rodada4e.md` e o código atual (`Permissions.swift`, `Onboarding.swift`, `You.swift`, `BoardOpen.swift`, `LockGuide.swift`, `TodayBoardIntent.swift`). Quem troca no app é o Programador.
"=" quer dizer que o texto está bom. **[conferir]** é nome de botão do iPhone que eu não pude abrir daqui: conferir num iPhone em PT-BR e em EN antes de ir para a tela.
Critérios: claro sobre o que acontece e quando (regra da Apple para teste grátis), sem pressão, sem culpa, sem pergunta na tela.

## 1. Aviso do dia 5 do teste grátis (notificação)

| | Atual | Novo |
|---|---|---|
| PT-BR título | Seu teste grátis acaba em 2 dias | **Seu teste grátis termina em 2 dias** |
| PT-BR corpo | Se o Lumea faz bem para você, não precisa fazer nada. Se preferir não continuar, cancele nos Ajustes do iPhone antes do fim do teste. | **Se quiser continuar, não precisa fazer nada. Se preferir parar, cancele nos Ajustes do iPhone antes do fim do teste.** |
| EN título | Your free trial ends in 2 days | = |
| EN corpo | If Lumea is good for you, there's nothing to do. If you'd rather not continue, cancel in your iPhone Settings before the trial ends. | **If you'd like to continue, there's nothing to do. If you'd rather stop, cancel in your iPhone Settings before the trial ends.** |

Motivo: o texto atual presume que o app "faz bem" e soa como dúvida sobre o valor do app. O novo só informa a data e as duas saídas, com o mesmo peso.

## 2. Linha da assinatura sem lembretes permitidos

| | Atual | Novo |
|---|---|---|
| Rótulo | Dia 5 / Day 5 | = |
| PT-BR | Cancele quando quiser, nos Ajustes do iPhone | **Para parar, cancele antes do fim do teste, nos Ajustes do iPhone** |
| EN | Cancel anytime in your iPhone Settings | **To stop, cancel before the trial ends, in your iPhone Settings** |

Motivo: "quando quiser" não diz que o prazo é o fim do teste. Com os lembretes desligados, esta linha é o único aviso, então precisa dizer o prazo.

## 3. "Termina em" (assinatura sem renovação)

| | Atual | Novo |
|---|---|---|
| PT-BR | Termina em 12 de mar. | **Vale até 12 de mar.** |
| EN | Ends on Mar 12 | **Active until Mar 12** |

Motivo: diz o que a pessoa continua tendo, e não o que ela perde. Vale para quando a renovação está desligada.

## 4. Restaurar, na tela de boas-vindas

| Onde | Atual PT-BR | Novo PT-BR | Atual EN | Novo EN |
|---|---|---|---|---|
| Link | Já uso o Lumea: restaurar | = | I already use Lumea: restore | = |
| Deu certo | Assinatura restaurada. Agora é só montar suas metas. | = | Subscription restored. | **Subscription restored. Now it's time to set up your goals.** (confirmar o texto EN completo no `.xcstrings`) |
| Não achou | Nenhuma assinatura encontrada nesta conta. | **Não encontramos uma assinatura nesta conta da Apple.** | No subscription found on this account. | **We couldn't find a subscription on this Apple account.** |

Motivo: "nesta conta" parecia a conta do Lumea, que não existe; é a conta da Apple.

## 5. "Salvo" e "Sem acesso" no mural aberto (botão Baixar)

| | Atual PT-BR | Novo PT-BR | Atual EN | Novo EN |
|---|---|---|---|---|
| Botão | Baixar | = | Save | = |
| Depois de salvar | Salvo | = | Saved | = |
| Sem permissão | Sem acesso | = | No access | = |
| Linha de apoio (opcional, abaixo do ícone ou num aviso curto) | (não existe) | **Para salvar, permita o acesso às Fotos em Ajustes.** | (não existe) | **To save, allow access to Photos in Settings.** |

Motivo: "Sem acesso" sozinho não diz por quê nem o que fazer. A linha de apoio só aparece nesse estado e é opcional (o rótulo tem 10,5 pt e pouco espaço).

## 6. Instrução da tela de bloqueio

| | Atual | Novo |
|---|---|---|
| PT-BR | Toque e segure a tela de bloqueio para trocar o fundo. | **Com o iPhone desbloqueado, toque e segure a tela de bloqueio e escolha “Personalizar”.** **[conferir]** |
| EN | Touch and hold the Lock Screen to change the wallpaper. | **With your iPhone unlocked, touch and hold the Lock Screen and tap “Customize”.** **[conferir]** |

Motivo: no iOS a edição só abre com o aparelho desbloqueado; sem isso a pessoa toca e nada acontece.

## 7. Folha do atalho automático

Os nomes das ações são os do app Atalhos da Apple. **Todos [conferir]**, porque o Atalhos muda de nome entre versões do iOS.

| Onde | Atual PT-BR | Novo PT-BR | Novo EN |
|---|---|---|---|
| Título | Atalho automático | = | Automatic shortcut |
| Abertura | O app Atalhos pode trocar o fundo pelo mural do dia, todo dia, sozinho. Você monta uma vez. | **O app Atalhos, da Apple, pode trocar o fundo pelo mural do dia, todo dia, sozinho. Você monta uma vez.** | **Apple's Shortcuts app can set today's board as your wallpaper, every day, on its own. You set it up once.** |
| Passo 1 | **Abra o app Atalhos**: Toque em Automação e depois em Nova automação. | **Abra o app Atalhos**: Toque em Automação, depois em + e em Criar Automação Pessoal. **[conferir]** | **Open the Shortcuts app**: Tap Automation, then + and Create Personal Automation. **[conferir]** |
| Passo 2 | **Escolha “Horário do Dia”**: Por exemplo, 6h, Diariamente. Marque “Executar Imediatamente”. | **Escolha “Hora do Dia”**: Por exemplo, 6h, Diariamente. Marque “Executar imediatamente”. **[conferir]** | **Choose “Time of Day”**: For example, 6 AM, Daily. Choose “Run Immediately”. **[conferir]** |
| Passo 3 | **Adicione a ação “Mural do dia”**: Ela é do Lumea e entrega a imagem do mural de hoje. | = | **Add the “Today's board” action**: It comes from Lumea and gives you today's board image. |
| Passo 4 | **Adicione “Definir Foto do Papel de Parede”**: Escolha a tela de bloqueio, a tela inicial ou as duas. | = **[conferir]** | **Add “Set Wallpaper Photo”**: Choose the Lock Screen, the Home Screen or both. **[conferir]** |
| Passo 5 | **Desligue “Mostrar Pré-Visualização”**: Assim a troca acontece sem pedir nada. Toque em OK. | **Desligue “Mostrar Pré-visualização”**: Assim a troca acontece sem pedir nada. Toque em OK. **[conferir]** | **Turn off “Show Preview”**: That way the change happens without asking. Tap OK. **[conferir]** |
| Nota final | Se o seu iPhone não fizer a troca, use o passo a passo da tela anterior: ele não depende do Atalhos. | = | If your iPhone doesn't make the change, use the steps on the previous screen: they don't depend on Shortcuts. |
| Botão | Entendi | = | Got it |

Motivo das mudanças: "Horário do Dia" parece tradução literal do "Time of Day"; o iPhone em PT-BR mostra "Hora do Dia" (conferir). A abertura diz que o Atalhos é da Apple, para a pessoa não achar que o Lumea troca o fundo sozinho (decisão 27: nenhum app consegue).

## 8. Ação "Mural do dia" (app Atalhos)

| | Atual | Novo |
|---|---|---|
| Nome PT-BR | Mural do dia | = |
| Nome EN | Today's board | = |
| Descrição PT-BR | A imagem do mural de hoje, do tamanho da tela, para usar como fundo. | = |
| Descrição EN | (não existe no `.xcstrings`) | **Today's board as an image, the size of your screen, to use as a wallpaper.** |
| Erro PT-BR | Abra o Lumea uma vez para criar o mural de hoje. | = |
| Erro EN | Open Lumea once to create today's board. | = |

## 9. Dúvida do Programador sobre o fim da revisão

O botão "Voltar aos murais" leva a Metas (decisão 38). **Troque:** PT-BR **Voltar às metas**, EN **Back to goals**.

## Dúvidas para o Gerente

1. Todos os **[conferir]**: nomes do app Atalhos e do iOS em PT-BR e EN.
2. O texto EN completo do restaurar com sucesso (seção 4) está cortado no meu relato do Programador; conferir no `.xcstrings`.
3. A linha de apoio de "Sem acesso" fica? Se o espaço não deixar, só o rótulo basta.
