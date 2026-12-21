"""Converte o codificador de imagem do SigLIP 2 para Core ML: SigLIPImagem.mlpackage.

PARA O CLAUDE DO MAC (na raiz do repositório):
    python3 -m venv .tmp/coreml && source .tmp/coreml/bin/activate
    pip install torch transformers pillow numpy "coremltools>=8.0"
    python ferramentas/siglip/converter_coreml.py
Se o coremltools avisar que não conhece a versão do torch, instale a versão de torch que ele indica
(pip install "torch==X.Y") e rode de novo. No Windows, o mesmo codificador já foi exportado com
torch.export (PyTorch 2.16) e deu os vetores de referencia.json com diferença de 0,000001.

O que ele faz:
1. baixa google/siglip2-base-patch16-256 do Hugging Face (o modelo de areas_siglip.json);
2. converte SÓ o codificador de imagem (mlprogram, iOS 17+). Entrada `imagem`: 256×256 RGB, já com
   a normalização (pixel / 127,5 − 1). Saída `vetor`: 768 números, norma 1;
3. confere 5 fotos contra ferramentas/siglip/referencia.json (vetores de PyTorch): diferença < 0,01;
4. mede a nota nas 252 fotos em 16 bits e em 8 bits, com a regra e os limites de areas_siglip.json;
   fica com 8 bits se perder menos de 1 ponto, senão fica com 16 bits;
5. grava App/Lumea/Resources/Classificador/SigLIPImagem.mlpackage e diz o tamanho.
Se a conferência falhar, ele para com erro e não grava nada.

No app, a foto entra esticada para 256×256 (sem cortar), como aqui; no Vision, use
`imageCropAndScaleOption = .scaleFill`.
"""
from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

import numpy as np
import torch
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
PASTA = Path(__file__).resolve().parent
IMAGENS = RAIZ / "App/Lumea/Resources/Imagens"
CLASSIFICADOR = RAIZ / "App/Lumea/Resources/Classificador"
DESTINO = CLASSIFICADOR / "SigLIPImagem.mlpackage"
TAMANHO = 256
LIMITE_DIFERENCA = 0.01
PERDA_MAXIMA_8BITS = 0.01  # 1 ponto

AREAS = ["health_body", "finances", "career", "love", "family",
         "spirituality", "home", "travel", "personal_growth", "leisure", "studies"]


class CodificadorDeImagem(torch.nn.Module):
    def __init__(self, modelo):
        super().__init__()
        self.visao = modelo.vision_model

    def forward(self, imagem: torch.Tensor) -> torch.Tensor:
        v = self.visao(pixel_values=imagem).pooler_output
        return v / v.norm(dim=-1, keepdim=True)


def exportar(cod: torch.nn.Module, exemplo: torch.Tensor):
    """torch.export (PyTorch novo; torch.jit.trace saiu no 2.16); trace nas versões antigas."""
    if hasattr(torch, "export"):
        return torch.export.export(cod, (exemplo,)).run_decompositions({})
    return torch.jit.trace(cod, exemplo)


def preparar(caminho: Path) -> Image.Image:
    return Image.open(caminho).convert("RGB").resize((TAMANHO, TAMANHO), Image.Resampling.BILINEAR)


def vetor(ml, img: Image.Image) -> np.ndarray:
    v = np.asarray(ml.predict({"imagem": img})["vetor"], dtype=np.float32).reshape(-1)
    return v / np.linalg.norm(v)


def tamanho(p: Path) -> float:
    return sum(f.stat().st_size for f in p.rglob("*") if f.is_file()) / 1e6


def conferir(ml, referencia: dict, nome: str) -> float:
    pior = 0.0
    for foto in referencia["fotos"]:
        v = vetor(ml, preparar(IMAGENS / foto["arquivo"]))
        dif = float(np.abs(v - np.array(foto["vetor"], dtype=np.float32)).max())
        cos = float(v @ np.array(foto["vetor"], dtype=np.float32))
        print(f"  {nome}: {foto['arquivo']:32} maior diferença {dif:.5f} · cosseno {cos:.5f}")
        pior = max(pior, dif)
    return pior


def nota(ml, cfg: dict) -> float:
    """Certas no total, nas 252 fotos, com a regra e os limites do app."""
    itens = json.loads((IMAGENS / "manifest.json").read_text(encoding="utf-8"))
    img = np.stack([vetor(ml, preparar(IMAGENS / x["arquivo"])) for x in itens])
    regra = cfg["regra"]["tipo"]
    vet = np.array([x["vetor"] for x in cfg["frases"]], dtype=np.float32)
    cos = img @ vet.T
    colunas = []
    for a in AREAS:
        c = cos[:, [k for k, x in enumerate(cfg["frases"]) if x["area"] == a]]
        if c.shape[1] == 0:
            colunas.append(np.full(len(img), -1.0))
            continue
        colunas.append(c.max(1) if regra == "frase" else np.sort(c, 1)[:, -3:].mean(1))
    notas = np.stack(colunas, 1)
    ordem = np.argsort(-notas, 1)
    n1 = notas[np.arange(len(notas)), ordem[:, 0]]
    n2 = notas[np.arange(len(notas)), ordem[:, 1]]
    pred = np.where((n1 >= cfg["limites"]["nota"]) & (n1 - n2 >= cfg["limites"]["folga"]), ordem[:, 0], -1)
    # Gabarito: a área do manifest, com os ajustes da rodada 2 (Estudos, paisagens) se o arquivo existir.
    arq = PASTA / "gabarito_ajustes.json"
    ajustes = json.loads(arq.read_text(encoding="utf-8")) if arq.exists() else {}
    novo = {f: a for a, d in ajustes.items() if isinstance(d, dict) for f in d["fotos"]}
    gabarito = np.array([AREAS.index(novo.get(x["id"], x["area"])) for x in itens])
    return float((pred == gabarito).mean())


def main() -> None:
    import coremltools as ct
    import coremltools.optimize.coreml as cto
    from transformers import AutoModel

    if sys.platform != "darwin":
        sys.exit("Este script roda no Mac (o Core ML só prevê no macOS).")
    cfg = json.loads((CLASSIFICADOR / "areas_siglip.json").read_text(encoding="utf-8"))
    referencia = json.loads((PASTA / "referencia.json").read_text(encoding="utf-8"))
    modelo_id = cfg["modelo"]
    print(f"Modelo: {modelo_id}")

    torch.set_grad_enabled(False)
    modelo = AutoModel.from_pretrained(modelo_id, attn_implementation="eager").eval()
    cod = CodificadorDeImagem(modelo).eval()
    exemplo = torch.rand(1, 3, TAMANHO, TAMANHO) * 2 - 1
    rastreado = exportar(cod, exemplo)

    ml16 = ct.convert(
        rastreado,
        inputs=[ct.ImageType(name="imagem", shape=(1, 3, TAMANHO, TAMANHO), scale=1 / 127.5,
                             bias=[-1.0, -1.0, -1.0], color_layout=ct.colorlayout.RGB)],
        outputs=[ct.TensorType(name="vetor")],
        convert_to="mlprogram",
        minimum_deployment_target=ct.target.iOS17,
        compute_precision=ct.precision.FLOAT16,
    )
    ml16.short_description = f"Codificador de imagem do {modelo_id} (Apache 2.0, Google). Saída: vetor normalizado."
    ml16.input_description["imagem"] = "Foto RGB esticada para 256×256"
    ml16.output_description["vetor"] = "Vetor de 768, norma 1"

    print("\n16 bits:")
    pior16 = conferir(ml16, referencia, "16 bits")
    if pior16 >= LIMITE_DIFERENCA:
        sys.exit(f"Falhou: diferença {pior16:.4f} ≥ {LIMITE_DIFERENCA} em 16 bits. Nada foi gravado.")

    config = cto.OptimizationConfig(global_config=cto.OpLinearQuantizerConfig(mode="linear_symmetric"))
    ml8 = cto.linear_quantize_weights(ml16, config=config)
    print("\n8 bits:")
    pior8 = conferir(ml8, referencia, "8 bits")

    print("\nNota nas 252 fotos (pode levar alguns minutos)...")
    n16, n8 = nota(ml16, cfg), nota(ml8, cfg)
    print(f"  16 bits: {n16:.1%} certas · 8 bits: {n8:.1%} certas · areas_siglip.json diz {cfg['calibracao']['todas']['certasDoTotal']:.1%} (PyTorch)")

    usar8 = pior8 < LIMITE_DIFERENCA and (n16 - n8) < PERDA_MAXIMA_8BITS
    escolhido = ml8 if usar8 else ml16
    if DESTINO.exists():
        shutil.rmtree(DESTINO)
    escolhido.save(str(DESTINO))
    print(f"\nGravado {DESTINO.relative_to(RAIZ)} em {'8' if usar8 else '16'} bits: {tamanho(DESTINO):.1f} MB")
    if not usar8:
        print(f"  (8 bits não entrou: diferença {pior8:.4f}, perda {(n16 - n8) * 100:.1f} pontos)")


if __name__ == "__main__":
    main()
