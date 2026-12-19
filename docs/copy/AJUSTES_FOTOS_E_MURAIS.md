# Ajustes pelo teste da Vanessa no iPhone (19/12/2026)

Dois achados dela, com os textos. Sem pergunta na tela. Lógica e telas são do Programador.

## 1. Escolher de onde vêm as fotos dos murais

Achado: os murais misturam as fotos do app com as que ela importou. Ela quer poder usar só as suas.

Onde: em Você → Suas fotos (e, se couber, ao fim da importação do álbum).

| Item | PT-BR | EN |
|---|---|---|
| Título da seção | Fotos dos murais | Photos in your boards |
| Opção 1 | Fotos do Lumea e as minhas | Lumea photos and mine |
| Opção 2 | Só as minhas fotos | Only my photos |
| Apoio (opção 2 ligada) | Os murais usam apenas as fotos que você importou. | Boards use only the photos you imported. |
| Apoio (opção 1 ligada) | Os murais misturam as fotos do app com as suas. | Boards mix the app's photos with yours. |
| Sem fotos importadas (opção 2 tocada) | Você ainda não importou fotos. Importe um álbum para usar só as suas. | You haven't imported photos yet. Import an album to use only yours. |
| Botão desse aviso | Importar um álbum | Import an album |
| Poucas fotos importadas (menos de 6, [conferir] o mínimo do mural) | Poucas fotos por enquanto. Os murais vão repetir as que você tem. | Few photos so far. Boards will repeat the ones you have. |

Sugestão de padrão: opção 1 até a pessoa importar um álbum; depois da primeira importação, oferecer a troca com a linha "Quer usar só as suas? Mude em Você → Suas fotos." (sem pergunta: "Para usar só as suas, mude em Você → Suas fotos." / "To use only yours, change it in You → Your photos.")

## 2. Depois de gerar murais, mostrar o resultado

Achado: ela tocou em Gerar murais e nada mudou na tela; precisou ir à aba Murais para saber se tinha gerado.

Proposta: ao terminar, abrir uma tela (ou folha) com os murais criados, cada um editável na hora.

| Item | PT-BR | EN |
|---|---|---|
| Enquanto gera | Criando seus murais… | Creating your boards… |
| Título do resultado | {N} murais prontos para {área} | {N} boards ready for {area} |
| Um mural só | 1 mural pronto para {área} | 1 board ready for {area} |
| Linha de apoio | Toque em um mural para ajustar fotos e frases. | Tap a board to adjust photos and phrases. |
| Botão por mural | Editar | Edit |
| Botão principal | Ver em Murais | See in Boards |
| Botão secundário | Gerar outros | Generate others |
| Aviso rápido (se for só um toast) | {N} murais criados em {área}. Veja em Murais. | {N} boards created in {area}. See them in Boards. |
| Limite do plano grátis atingido | Seu plano grátis tem 1 mural. Os outros ficam no plano completo. | Your free plan has 1 board. The others come with the full plan. |

Observação: o limite grátis é 1 mural (`freeBoardLimit = 1`). Se "Gerar murais" cria 3 para quem está no grátis, a tela de resultado precisa dizer isso, senão a pessoa fica sem entender. A última linha cobre esse caso. [conferir] com o Programador como o app trata hoje.

## 3. Poucas fotos da área do mural (item 47 do Programador)

Achado: os murais traziam fotos que não combinavam com a meta. Regra nova do app: o mural usa fotos da área da meta; foto "Sem área" nunca entra; dentro da área, prefere o subtema da meta. Quando faltam fotos, a tela avisa, sem culpa e sem pergunta.

| Situação | PT-BR | EN |
|---|---|---|
| Modo misto (fotos do Lumea e as minhas), faltam fotos da área | Poucas fotos de {área}. Completei com fotos do Lumea. | Few photos for {area}. I filled in with Lumea photos. |
| Modo "Só as minhas fotos", há algumas da área | Poucas fotos de {área}. O mural repete as que você tem. | Few photos for {area}. The board repeats the ones you have. |
| Modo "Só as minhas fotos", nenhuma da área | Você ainda não tem fotos de {área}. Importe um álbum para montar este mural. | You don't have photos for {area} yet. Import an album to build this board. |
| Botão (nos dois últimos casos) | Importar um álbum | Import an album |

Notas:
- Os avisos ficam em letra pequena, sob o mural ou no resultado do "Gerar murais" (seção 2).
- No caso sem nenhuma foto, o mural não é criado vazio: o aviso e o botão ocupam o lugar dele. [conferir] com o Programador.
- Quem quiser mais fotos da área também pode usar "Mudar área" numa foto já importada (texto em `TEXTOS_1_0_SEM_AUDIO.md`).

## 4. Estados da classificação por área (fotos importadas)

Achado: no álbum ligado, todas as fotos apareciam como "Sem área". O app precisa mostrar que está organizando e o que fazer com a que ficar sem área. Sem pergunta na tela.

| Situação | PT-BR | EN |
|---|---|---|
| Organizando (durante a importação) | Organizando as fotos por área… {N} de {M} | Sorting photos by area… {N} of {M} |
| Organizando, apoio | Pode sair desta tela. Continuamos em segundo plano. [conferir] | You can leave this screen. We keep going in the background. [conferir] |
| Terminou | {N} fotos organizadas por área. | {N} photos sorted by area. |
| Terminou, com sobras | {N} organizadas. {K} ficaram sem área. | {N} sorted. {K} have no area. |
| Foto sem área, em uma só linha (pedido do Gerente) | Sem área ainda. Toque para escolher a área. | No area yet. Tap to choose one. |
| Rótulo da foto sem área | Sem área ainda | No area yet |
| Linha de ajuda (ao tocar na foto) | Escolha a área para ela entrar nos murais. | Choose an area so it can join your boards. |
| Botão na foto | Mudar área | Change area |
| Aviso no topo da lista (há fotos sem área) | {K} fotos sem área não entram nos murais. Toque em uma para escolher. | {K} photos with no area stay out of your boards. Tap one to choose. |
| Falha na classificação | Não foi possível organizar as fotos agora. Elas continuam salvas. Tente de novo ao abrir o app. [conferir] | We couldn't sort the photos right now. They're still saved. Try again next time you open the app. [conferir] |
| Botão da falha | Organizar de novo | Sort again |

Notas:
- "Sem área ainda" substitui "Sem área": o "ainda" diz que é passageiro.
- O aviso de topo e a regra "foto sem área nunca entra em mural" precisam andar juntos: sem o aviso, a pessoa não entende por que o mural ficou com poucas fotos.
