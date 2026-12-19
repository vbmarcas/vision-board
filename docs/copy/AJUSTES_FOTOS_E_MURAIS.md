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
