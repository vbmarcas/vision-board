# Passo a passo visual da tela de bloqueio

Redator, 19/12/2026. **PROVISÓRIO até a Vanessa conferir no iPhone.** Base: resposta do Gerente sobre o que o iOS permite (o app não cria a automação, não abre a tela de Automação e o único "Permitir" é o de acesso às fotos). Mesmo molde do `GUIA_FOTOS_VISUAL.md`: título de até 5 palavras, linha de até 120 caracteres, ilustração descrita em 1 linha.

Regras seguidas:
- Sem pergunta na tela. Sem culpa. Ilustrações genéricas, sem marca e sem rostos.
- Nomes de botão: **sem marca** os que o Programador conferiu ("Nova Automação", "Hora do Dia", "Diariamente", "Executar Imediatamente"). **[conferir]** nos demais ("Embaralhar Fotos", "Personalizar", "Definir Foto do Papel de Parede", "Mostrar Pré-visualização" e o resto do que eu não vi no iPhone).
- Os murais são o álbum "Lumea", que o app já cria.

## Caminho principal: embaralhar fotos (sem Atalhos)

### Tela 1
| | Título | Linha |
|---|---|---|
| PT-BR | Segure a tela de bloqueio | Com o iPhone desbloqueado, toque e segure a tela de bloqueio. [conferir] |
| EN | Hold the Lock Screen | With your iPhone unlocked, touch and hold the Lock Screen. [conferir] |

**Ilustração:** Tela de bloqueio genérica (hora grande, sem foto reconhecível) com um dedo apertando o centro.

### Tela 2
| | Título | Linha |
|---|---|---|
| PT-BR | Crie uma nova tela | Toque no “+” e escolha “Embaralhar Fotos”. [conferir] |
| EN | Create a new screen | Tap “+” and choose “Photo Shuffle”. [conferir] |

**Ilustração:** Carrossel de telas de bloqueio com um “+” destacado e um cartão “Embaralhar Fotos” com 4 miniaturas.

### Tela 3
| | Título | Linha |
|---|---|---|
| PT-BR | Escolha o álbum Lumea | Em “Álbuns”, toque em “Lumea”. Seus murais entram aqui. [conferir] |
| EN | Pick the Lumea album | Under “Albums”, tap “Lumea”. Your boards come in here. [conferir] |

**Ilustração:** Lista de álbuns genérica com um álbum chamado “Lumea” marcado e um visto ao lado.

### Tela 4
| | Título | Linha |
|---|---|---|
| PT-BR | Troca todo dia | Em “Frequência”, escolha “Diariamente”. [conferir] |
| EN | Changes every day | Under “Frequency”, choose “Daily”. [conferir] |

**Ilustração:** Seletor com 4 opções, “Diariamente” marcada; ao lado, um calendário com um dia circulado.

### Tela 5
| | Título | Linha |
|---|---|---|
| PT-BR | Pronto, sem Atalhos | Toque em “Adicionar”. Seus murais trocam sozinhos na tela de bloqueio. [conferir] |
| EN | Done, no Shortcuts | Tap “Add”. Your boards change by themselves on the Lock Screen. [conferir] |

**Ilustração:** Duas telas de bloqueio lado a lado (hoje e amanhã) com fotos diferentes e uma seta entre elas.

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
- Dúvida para o relato: a lista “Embaralhar Fotos” pede um mínimo de fotos no álbum Lumea; se o álbum estiver quase vazio, o app deve gerar os murais antes (aviso sugerido: “Gere seus murais antes: o álbum Lumea ainda está vazio.” / “Generate your boards first: the Lumea album is empty.”).
