# SigLIP 2: separar fotos por área (decisão 48)

Pedido: `pedidos/CLASSIFICADOR.md`. O Swift que usa isto é o item 54 de `pedidos/PROGRAMADOR.md`.

| Arquivo | O que é |
|---|---|
| `frases.json` | Frases de cada área e subtema, em PT-BR e EN. É o que se edita para melhorar a separação |
| `calibrar.py` | Calcula os vetores das frases, calibra o limite e a folga nas 252 fotos e grava `App/Lumea/Resources/Classificador/areas_siglip.json` e `referencia.json` |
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

## Rodar no Mac

Veja o topo de `converter_coreml.py`.
