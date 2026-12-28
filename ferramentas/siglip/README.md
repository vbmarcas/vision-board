# SigLIP 2: separar fotos por área (decisão 48)

Pedido: `pedidos/CLASSIFICADOR.md`. O Swift que usa isto é o item 54 de `pedidos/PROGRAMADOR.md`.

| Arquivo | O que é |
|---|---|
| `frases.json` | Frases de cada área e subtema, em PT-BR e EN. É o que se edita para melhorar a separação |
| `calibrar.py` | Calcula os vetores das frases, calibra o limite e a folga nas fotos do pacote e grava `App/Lumea/Resources/Classificador/areas_siglip.json` e `referencia.json` |
| `gabarito_ajustes.json` | Fotos do pacote que mudaram de área para os **murais** (o app usa: `PackRetag`) |
| `gabarito_cena.json` | Só para **medir**: em que área cairia uma foto assim, subida pela pessoa (tabela de `docs/pesquisa/AREAS_E_FOTOS.md`, seção 5) |
| `pinterest.py` | Faz 54 imagens "estilo Pinterest" com as fotos de reserva do pacote (em `.tmp/siglip/pinterest/`, fora do repositório) e dá a nota |
| `converter_coreml.py` | **Roda no Mac.** Converte o codificador de imagem para `SigLIPImagem.mlpackage`, confere com `referencia.json` e escolhe 8 ou 16 bits |
| `referencia.json` | Vetores de PyTorch de 5 fotos, para conferir o Core ML |
| `comum.py` | Partes comuns (carregar o modelo, preparar a foto, vetores) |

## Rodar no Windows

```powershell
py -3.12 -m venv .tmp\siglip
.tmp\siglip\Scripts\python.exe -m pip install torch --index-url https://download.pytorch.org/whl/cpu
.tmp\siglip\Scripts\python.exe -m pip install transformers pillow
.tmp\siglip\Scripts\python.exe ferramentas\siglip\calibrar.py
.tmp\siglip\Scripts\python.exe ferramentas\siglip\pinterest.py
```

Os pesos (~1,5 GB) vão para o cache do Hugging Face do usuário, nunca para o repositório.

Mudou `frases.json`? Rode `calibrar.py` de novo: ele recalcula os vetores e os limites. O `.mlpackage` não muda, porque só depende do modelo.
Os vetores já calculados ficam em `.tmp/siglip/cache`, um por frase e um por foto: mudar uma frase leva segundos, e uma foto nova, uns 2 segundos. A primeira vez, com tudo, leva uns 15 minutos num PC sem placa de vídeo.

## Notas (29/12/2026, rodada 10)

São 12 áreas, com Autocuidado e beleza, e 657 fotos. As frases foram acertadas pela tabela de cenas: antes, "notebook e café" e "casa minimalista" puxavam para Finanças, e "estrada aberta" também. Área certa, com o mesmo gabarito de cena nos dois lados:

| Fotos | Arquivo da rodada 9 | Agora |
|---|---|---|
| As 657 do pacote | 76,3% | **90,1%** |
| As 252 antigas | 86,5% | 90,5% |
| As 405 novas (rodadas 8b e 10) | 69,9% | 89,9% |
| Reserva (206, fora da calibração) | 73,3% | **84,5%** |

- **A nota que vale é a da reserva.** As frases e o limite foram escolhidos sem olhar os erros dela.
- O gabarito de cena tem 45 fotos diferentes do pacote. Com o gabarito dos murais, a nota é 85,1% (reserva, 81,1%): o pacote usa uma bolsa em "comprar uma bolsa" (Finanças), mas uma bolsa que a pessoa sobe vai para Autocuidado.
- **Paisagens em Viagens** (regra da Vanessa): 87 de 94 na calibração e 35 de 42 na reserva.
- **Estilo Pinterest:** 36 de 36 nos recortes com filtro, nas frases por cima e nas colagens. Nos cartões só de frase, 5 de 12: no app, quem decide esses é o texto lido na foto, que vem antes do SigLIP.
- As mais difíceis: `finances.car` (carro na estrada fica entre Finanças e Viagens), `spirituality.calm`, `finances.purchases` e `spirituality.purpose`. Ela corrige com um toque, e o app aprende.
- Um ajuste fixo por área, aprendido nas fotos, foi testado e não entrou: ganhava 1 ponto na reserva e nada com assuntos inteiros de fora.
- São medidas no PyTorch, com fotos do pacote. A nota no iPhone sai do `ClassificadorTests`, no Mac, e nas fotos dela pode ser outra.

## Rodar no Mac

Veja o topo de `converter_coreml.py`.
