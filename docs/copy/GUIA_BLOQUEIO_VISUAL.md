# Passo a passo visual da tela de bloqueio (reescrito na R22.4)

Redator, 21/12/2026. **PROVISÓRIO até a Vanessa conferir no iPhone.** Base: item 70 de `pedidos/PROGRAMADOR.md`, R22.4 de `pedidos/REDATOR.md` e a resposta do Gerente sobre o que o iOS permite (o app não cria a automação, não abre a tela de Automação nem a de tela de bloqueio, e o único "Permitir" é o acesso às fotos). Mesmo molde do `GUIA_FOTOS_VISUAL.md`: título de até 5 palavras, linha de até 120 caracteres, ilustração descrita em 1 linha.

O que mudou desde 19/12:
- O 1º passo agora é **criar o álbum Lumea no Fotos** (botão do próprio app). Antes o guia mandava escolher um álbum que podia não existir.
- No iOS 27 em PT-BR a opção se chama **"Fotos Aleatórias"** (print da Vanessa de 21/12), não "Embaralhar Fotos".
- Entrou o **caminho sem acesso total** às fotos: "Salvar os murais no Fotos" e escolher as fotos à mão.

Regras seguidas:
- Sem pergunta na tela. Sem culpa. Ilustrações genéricas, sem marca e sem rostos.
- **Nenhum texto diz o que tocar no aviso de acesso do iPhone** (diretriz 5.1.1(iv)).
- Nomes de botão das telas 1 a 5 e A a C: **conferidos em 28/12/2026 nas páginas oficiais da Apple**, em português e em inglês (support.apple.com/pt-br/102638 e /en-us/102638). O print que faltava não é mais preciso. No caminho dos Atalhos, o Programador viu no simulador "Nova Automação", "Hora do Dia", "Diariamente" e "Executar Imediatamente"; o que ainda tem **[conferir]** só dá para ver no iPhone.
- O app nunca diz "ativa": ele não sabe se a pessoa trocou o fundo.

## Caminho principal: Fotos Aleatórias (sem Atalhos)

### Tela 1
| | Título | Linha |
|---|---|---|
| PT-BR | Crie o álbum Lumea | Toque em “Criar o álbum Lumea no Fotos”. Seus murais ficam lá. |
| EN | Create the Lumea album | Tap “Create the Lumea album in Photos”. Your boards live there. |

**Ilustração:** Tela do Lumea com o botão “Criar o álbum Lumea no Fotos” e, embaixo, um álbum “Lumea” com 3 miniaturas de murais.

**Antes do aviso do iPhone, uma linha na tela (sem dizer em que tocar):**
- PT-BR: O álbum Lumea guarda seus murais no Fotos, para a tela de bloqueio trocá-los sozinha.
- EN: The Lumea album keeps your boards in Photos, so your Lock Screen can change them on its own.

**Depois:** “Álbum Lumea criado no Fotos, com {N} murais.” / “Lumea album created in Photos, with {N} boards.”

### Tela 2
| | Título | Linha |
|---|---|---|
| PT-BR | Segure a tela de bloqueio | Com o iPhone desbloqueado, toque e segure a tela de bloqueio. |
| EN | Hold the Lock Screen | With your iPhone unlocked, touch and hold the Lock Screen. |

**Ilustração:** Tela de bloqueio genérica (hora grande, sem foto reconhecível) com um dedo apertando o centro.

### Tela 3
| | Título | Linha |
|---|---|---|
| PT-BR | Escolha “Fotos Aleatórias” | Toque no “+” e escolha “Fotos Aleatórias”. |
| EN | Choose “Photo Shuffle” | Tap “+” and choose “Photo Shuffle”. |

**Ilustração:** Galeria de fundos genérica com um “+” destacado e um cartão “Fotos Aleatórias” com 4 miniaturas.

### Tela 4
| | Título | Linha |
|---|---|---|
| PT-BR | Escolha o álbum Lumea | Escolha “Lumea” na lista de álbuns. Seus murais entram aqui. |
| EN | Pick the Lumea album | Choose “Lumea” from the list of albums. Your boards come in here. |

**Ilustração:** Lista de álbuns genérica com um álbum chamado “Lumea” marcado e um visto ao lado.

### Tela 5
| | Título | Linha |
|---|---|---|
| PT-BR | Troca todo dia | Escolha “Diariamente” e toque em “Usar Álbum”. |
| EN | Changes every day | Choose “Daily” and tap “Use Album”. |

**Ilustração:** Seletor com 4 opções, “Diariamente” marcada; ao lado, duas telas de bloqueio (hoje e amanhã) com fotos diferentes.

**Fecho da tela 5:** PT-BR “Seus murais trocam sozinhos.” / EN “Your boards change by themselves.”

## Caminho sem acesso total às fotos

Para quem deixou o acesso **limitado** ou **negado**, ou quando o álbum não pôde ser criado. O app explica e oferece o botão **“Salvar os murais no Fotos”** (salva todos de uma vez). Depois, a pessoa escolhe essas fotos à mão em “Fotos Aleatórias”.

### Tela A
| | Título | Linha |
|---|---|---|
| PT-BR | Salve os murais no Fotos | Sem acesso a todas as fotos, toque em “Salvar os murais no Fotos”. |
| EN | Save the boards to Photos | Without access to all photos, tap “Save the boards to Photos”. |

**Ilustração:** Botão “Salvar os murais no Fotos” com uma seta para uma grade de 3 murais no app Fotos.

**Depois:** “{N} murais salvos no Fotos.” / “{N} boards saved to Photos.”

### Tela B
| | Título | Linha |
|---|---|---|
| PT-BR | Escolha as fotos à mão | Em “Fotos Aleatórias”, toque em “Selecionar Fotos Manualmente” e escolha seus murais. |
| EN | Pick the photos by hand | In “Photo Shuffle”, tap “Select Photos Manually” and choose your boards. |

**Ilustração:** Grade de fotos com os 3 murais marcados e um contador “3 selecionadas”.

### Tela C
| | Título | Linha |
|---|---|---|
| PT-BR | Troca todo dia | Nos três pontos, escolha “Diariamente”. Depois, toque em “Adicionar”. |
| EN | Changes every day | Under the three dots, choose “Daily”. Then tap “Add”. |

**Ilustração:** Igual à tela 5 do caminho principal.

**Observação:** com a escolha à mão, murais novos ou editados **não** entram sozinhos. A linha embaixo da tela C diz:
- PT-BR: Murais novos precisam ser escolhidos de novo. Dar acesso a todas as fotos evita esse passo.
- EN: New boards need to be picked again. Allowing access to all photos avoids this step.

(Sem dizer onde tocar para dar o acesso.)

## Caminho avançado (opcional): atalho com troca automática

Fica atrás de um link discreto no fim da tela 5: PT-BR “Prefere um atalho? Veja o passo a passo.” é pergunta, por isso o link diz só **“Ver o caminho com Atalhos”** / **“See the Shortcuts way”**.

### Avançado 1
| | Título | Linha |
|---|---|---|
| PT-BR | Abra o app Atalhos | Toque em “Abrir Atalhos”. A ação “Mural do dia” já está lá. [conferir] |
| EN | Open Shortcuts | Tap “Open Shortcuts”. The “Today's board” action is already there. [conferir] |

**Ilustração:** Ícone do app Atalhos (genérico, quadrado com setas) e um cartão “Mural do dia”. Botão do Lumea: “Abrir Atalhos” / “Open Shortcuts”.

### Avançado 2
| | Título | Linha |
|---|---|---|
| PT-BR | Nova automação | Na aba Automação, toque em “Nova Automação” e em “Hora do Dia”. |
| EN | New automation | In the Automation tab, tap “New Automation” and “Time of Day”. |

**Ilustração:** Aba de automação com um botão “+” e um relógio.

### Avançado 3
| | Título | Linha |
|---|---|---|
| PT-BR | Todo dia, sem aviso | Escolha “Diariamente” e “Executar Imediatamente”. |
| EN | Daily, no prompt | Choose “Daily” and “Run Immediately”. |

**Ilustração:** Relógio com “Diariamente” marcado e um interruptor “Executar Imediatamente” ligado.

### Avançado 4
| | Título | Linha |
|---|---|---|
| PT-BR | Duas ações | Adicione “Mural do dia” e, depois dela, “Definir Foto do Papel de Parede”. [conferir] |
| EN | Two actions | Add “Today's board”, then “Set Wallpaper Photo” after it. [conferir] |

**Ilustração:** Duas caixas empilhadas ligadas por uma seta: “Mural do dia” e “Definir Foto do Papel de Parede”.

### Avançado 5
| | Título | Linha |
|---|---|---|
| PT-BR | Sem pré-visualização | Em “Definir Foto…”, desligue “Mostrar Pré-visualização” e toque em “OK”. [conferir] |
| EN | No preview | In “Set Photo…”, turn off “Show Preview” and tap “Done”. [conferir] |

**Ilustração:** A caixa “Definir Foto…” com um interruptor desligado.

## Observações para o Programador

- O texto “Permitir” só aparece uma vez: o acesso às fotos (já em `TEXTOS_1_0_SEM_AUDIO.md`). Não prometer “permitir e pronto” em nenhuma tela.
- Cada tela do caminho principal pode ter um botão “Abrir Ajustes”? **Não**: o app não abre a tela de bloqueio (links privados são recusados). Só “Abrir Atalhos” no caminho avançado.
- Última tela do caminho principal e fechamento: “Pronto, sem Atalhos” faz sentido só se o caminho principal for o padrão.
- Dúvida para o relato: a lista “Fotos Aleatórias” pede um mínimo de fotos no álbum Lumea; se o álbum estiver quase vazio, o app deve gerar os murais antes (aviso sugerido: “Gere seus murais antes: o álbum Lumea ainda está vazio.” / “Generate your boards first: the Lumea album is empty.”).
