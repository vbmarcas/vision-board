# SigLIP 2: separar fotos por área (decisão 48)

Pedido: `pedidos/CLASSIFICADOR.md`. O Swift que usa isto é o item 54 de `pedidos/PROGRAMADOR.md`.

| Arquivo | O que é |
|---|---|
| `frases.json` | Frases de cada área e subtema, em PT-BR e EN. É o que se edita para melhorar a separação |
| `calibrar.py` | Calcula os vetores das frases, calibra o limite e a folga nas 509 fotos do pacote e grava `App/Lumea/Resources/Classificador/areas_siglip.json` e `referencia.json` |
| `pinterest.py` | Faz 45 imagens "estilo Pinterest" com as fotos de reserva do pacote (em `.tmp/siglip/pinterest/`, fora do repositório) e dá a nota |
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
Os vetores já calculados ficam em `.tmp/siglip/cache`: mudar uma frase leva segundos. A primeira vez leva uns 5 minutos.

## Notas (28/12/2026, rodada 9)

As fotos da rodada 8b entraram na calibração, com frases para os 13 assuntos novos (academia, beleza, carro, escritório, tecnologia, bebê, cachorro, gato, reforma, mala e passaporte, cozinha, dança e fotografia). Área certa, com o mesmo gabarito nos dois lados:

| Fotos | Arquivo de antes | Agora |
|---|---|---|
| As 509 do pacote | 57,8% | **90,4%** |
| As 252 antigas | 76,6% | 88,9% |
| As 257 novas | 39,3% | 91,8% |
| Reserva (161, fora da calibração) | 57,8% | **87,6%** |

- O arquivo de antes não tinha as frases de Estudos que o gabarito já pedia: por isso as antigas também subiram.
- Nenhuma foto fica sem área. Exigir mais certeza (folga de 0,005) evitaria 1,5% de erros e deixaria 5% das fotos sem área: não vale.
- As mais difíceis: `finances.savings` (1 de 6) e `finances.freedom` (3 de 8). Cofrinho e planta viram Casa ou Desenvolvimento; ela corrige com um toque, e o app aprende.
- São medidas no PyTorch, com fotos do pacote. A nota no iPhone sai do `ClassificadorTests`, no Mac, e nas fotos dela pode ser outra.

## Rodar no Mac

Veja o topo de `converter_coreml.py`.
