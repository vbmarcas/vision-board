"""Partes comuns dos scripts do SigLIP 2 (Windows, PyTorch CPU).

Rodar com o venv .tmp/siglip (Python 3.12, torch CPU, transformers, pillow).
"""
from __future__ import annotations

import hashlib
import json
from pathlib import Path

import numpy as np
import torch
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
PASTA = Path(__file__).resolve().parent
IMAGENS = RAIZ / "App/Lumea/Resources/Imagens"
MANIFESTO = IMAGENS / "manifest.json"
SAIDA_APP = RAIZ / "App/Lumea/Resources/Classificador/areas_siglip.json"
CACHE = RAIZ / ".tmp/siglip/cache"
RETAG = PASTA / "retag_pacote.json"

MODELO_PADRAO = "google/siglip2-base-patch16-256"
TAMANHO = 256

AREAS = ["health_body", "finances", "career", "love", "family",
         "spirituality", "home", "travel", "personal_growth", "leisure", "studies", "self_care"]


def manifesto() -> list[dict]:
    return json.loads(MANIFESTO.read_text(encoding="utf-8"))


def ajustes_do_gabarito() -> dict[str, str]:
    """id da foto → área nova (gabarito_ajustes.json: Estudos, paisagens em Viagens e aquarelas em Lazer)."""
    aj = json.loads((PASTA / "gabarito_ajustes.json").read_text(encoding="utf-8"))
    return {foto: area for area, d in aj.items() if isinstance(d, dict) for foto in d["fotos"]}


def cena() -> dict[str, str]:
    """id da foto → área pela tabela de cenas (gabarito_cena.json), nas fotos do pacote que servem a outra meta."""
    return {foto: r["area"] for r in json.loads((PASTA / "gabarito_cena.json").read_text(encoding="utf-8"))["regras"]
            for foto in r["fotos"]}


def gabarito(itens: list[dict], ajustar: bool = True, pela_cena: bool = True) -> list[str]:
    """Área certa de cada foto. `pela_cena`: a área em que cairia uma foto assim, subida pela pessoa.
    Sem ela, a área que o app usa nos murais (a do manifest, com os ajustes das rodadas 2 e 8b)."""
    aj = ajustes_do_gabarito() if ajustar else {}
    if pela_cena:
        aj = aj | cena()
    return [aj.get(x["id"], x["area"]) for x in itens]


def subtemas_do_app(itens: list[dict]) -> list[str]:
    """Subtema completo de cada foto como o app usa: o do manifest, com as trocas de retag_pacote.json."""
    novo = {f["id"]: f["subtema"] for f in json.loads(RETAG.read_text(encoding="utf-8"))["fotos"]}
    return [novo.get(x["id"], f'{x["area"]}.{x["subtema"]}') for x in itens]


def conferir_gabarito() -> None:
    """A área certa da calibração tem de ser a que o app usa (retag_pacote.json, igual ao PackRetag do Swift)."""
    app = {f["id"]: f["area"] for f in json.loads(RETAG.read_text(encoding="utf-8"))["fotos"]}
    aqui = ajustes_do_gabarito()
    if app != aqui:
        dif = sorted(f for f in set(app) | set(aqui) if app.get(f) != aqui.get(f))
        raise SystemExit(f"gabarito_ajustes.json e retag_pacote.json não batem em {len(dif)} fotos: {', '.join(dif)}. "
                         "Acerte gabarito_ajustes.json, rode retag.py e copie a lista para RetagDoPacote.swift.")
    pacote = {x["id"]: aqui.get(x["id"], x["area"]) for x in manifesto()}
    ruins = sorted(f for f, a in cena().items() if f not in pacote or a not in AREAS or pacote[f] == a)
    if ruins:
        raise SystemExit(f"gabarito_cena.json: foto que não existe, área errada ou igual à do pacote: {', '.join(ruins)}")


def frases() -> dict:
    return json.loads((PASTA / "frases.json").read_text(encoding="utf-8"))


def carregar(modelo: str = MODELO_PADRAO):
    from transformers import AutoModel, AutoProcessor
    torch.set_grad_enabled(False)
    m = AutoModel.from_pretrained(modelo).eval()
    p = AutoProcessor.from_pretrained(modelo)
    return m, p


class ModeloSobDemanda:
    """Carrega o modelo (1,5 GB na memória) só quando um vetor falta no cache. Com tudo no cache, calibrar leva segundos."""

    def __init__(self, modelo: str = MODELO_PADRAO):
        self.modelo = modelo
        self._par = None

    @property
    def par(self):
        if self._par is None:
            self._par = carregar(self.modelo)
        return self._par

    def get_image_features(self, **k):
        return self.par[0].get_image_features(**k)

    def textos(self, textos: list[str]) -> np.ndarray:
        """Um vetor por frase, guardado em .tmp/siglip/cache: mudou uma frase, só ela é calculada de novo."""
        CACHE.mkdir(parents=True, exist_ok=True)
        arquivo = CACHE / f"textos-{hashlib.sha1(self.modelo.encode()).hexdigest()[:12]}.npz"
        guardados: dict[str, np.ndarray] = {}
        if arquivo.exists():
            z = np.load(arquivo, allow_pickle=False)
            guardados = dict(zip(z["t"].tolist(), z["v"]))
        faltam = sorted(set(textos) - set(guardados))
        for i in range(0, len(faltam), 160):  # grava aos poucos: se parar no meio, não perde o que já fez
            parte = faltam[i:i + 160]
            guardados.update(zip(parte, vetores_de_textos(*self.par, parte)))
            np.savez(arquivo, t=np.array(list(guardados)), v=np.stack(list(guardados.values())))
            print(f"  {min(i + 160, len(faltam))} de {len(faltam)} frases novas", flush=True)
        return np.stack([guardados[t] for t in textos])


def _tensor(saida) -> torch.Tensor:
    # Em algumas versões do transformers get_*_features devolve um objeto com pooler_output.
    if isinstance(saida, torch.Tensor):
        return saida
    return saida.pooler_output


def preparar(imagem: Image.Image) -> Image.Image:
    """O mesmo que o iPhone faz: RGB e 256×256 esticado (sem cortar), bilinear."""
    return imagem.convert("RGB").resize((TAMANHO, TAMANHO), Image.Resampling.BILINEAR)


def pixels(imagens: list[Image.Image]) -> torch.Tensor:
    """(x / 255 − 0,5) / 0,5, como o processador do SigLIP."""
    a = np.stack([np.asarray(preparar(i), dtype=np.float32) for i in imagens])
    a = a / 127.5 - 1.0
    return torch.from_numpy(a).permute(0, 3, 1, 2).contiguous()


def vetores_de_imagens(m, imagens: list[Image.Image], lote: int = 16) -> np.ndarray:
    saida = []
    for i in range(0, len(imagens), lote):
        v = _tensor(m.get_image_features(pixel_values=pixels(imagens[i:i + lote])))
        saida.append(torch.nn.functional.normalize(v, dim=-1).numpy())
    return np.concatenate(saida)


def vetores_de_textos(m, p, textos: list[str], lote: int = 32) -> np.ndarray:
    saida = []
    for i in range(0, len(textos), lote):
        # SigLIP 2 foi treinado com texto em minúsculas e preenchido até 64 tokens.
        t = p(text=[x.lower() for x in textos[i:i + lote]], padding="max_length", max_length=64,
              truncation=True, return_tensors="pt")
        v = _tensor(m.get_text_features(input_ids=t["input_ids"]))
        saida.append(torch.nn.functional.normalize(v, dim=-1).numpy())
    return np.concatenate(saida)


def vetores_do_pacote(m, modelo: str) -> tuple[list[dict], np.ndarray]:
    """Um vetor por foto, guardado em .tmp/siglip/cache pelo conteúdo do arquivo: só a foto nova ou trocada é calculada."""
    itens = manifesto()
    CACHE.mkdir(parents=True, exist_ok=True)
    arquivo = CACHE / f"fotos-{hashlib.sha1(modelo.encode()).hexdigest()[:12]}.npz"
    guardados: dict[str, np.ndarray] = {}
    if arquivo.exists():
        z = np.load(arquivo, allow_pickle=False)
        guardados = dict(zip(z["f"].tolist(), z["v"]))
    chaves = [hashlib.sha1((IMAGENS / x["arquivo"]).read_bytes()).hexdigest() for x in itens]
    faltam = [i for i, k in enumerate(chaves) if k not in guardados]
    for n in range(0, len(faltam), 48):  # grava aos poucos, como nas frases
        parte = faltam[n:n + 48]
        v = vetores_de_imagens(m, [Image.open(IMAGENS / itens[i]["arquivo"]) for i in parte])
        guardados.update(zip((chaves[i] for i in parte), v))
        np.savez(arquivo, f=np.array(list(guardados)), v=np.stack(list(guardados.values())))
        print(f"  {min(n + 48, len(faltam))} de {len(faltam)} fotos novas", flush=True)
    return itens, np.stack([guardados[k] for k in chaves])


def normalizar(v: np.ndarray) -> np.ndarray:
    return v / np.linalg.norm(v, axis=-1, keepdims=True)


def notas_por_regra(img: np.ndarray, vet_frases: np.ndarray, area_da_frase: list[str], regra: str) -> np.ndarray:
    """(fotos × 11) com a nota de cada área, na ordem de AREAS. É a regra que o app usa.
    frase: maior cosseno com uma frase da área; top3: média dos 3 maiores."""
    cos = img @ vet_frases.T
    colunas = []
    for area in AREAS:
        c = cos[:, [k for k, a in enumerate(area_da_frase) if a == area]]
        if c.shape[1] == 0:  # área sem frases (arquivo antigo): nunca ganha
            colunas.append(np.full(len(img), -1.0))
        elif regra == "frase":
            colunas.append(c.max(1))
        elif regra == "top3":
            colunas.append(np.sort(c, 1)[:, -3:].mean(1))
        else:
            raise ValueError(regra)
    return np.stack(colunas, 1)


def notas_do_app(img: np.ndarray, cfg: dict) -> np.ndarray:
    """Notas com o areas_siglip.json gravado."""
    vet = np.array([x["vetor"] for x in cfg["frases"]], dtype=np.float32)
    return notas_por_regra(img, vet, [x["area"] for x in cfg["frases"]], cfg["regra"]["tipo"])
