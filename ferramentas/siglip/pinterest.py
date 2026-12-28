"""Teste "estilo Pinterest": 54 imagens (12 áreas) feitas das fotos de RESERVA do pacote (nada de terceiros),
com recorte vertical e filtro, frase por cima, colagem e cartão só de frase. Sem rosto: só fotos de
objetos, paisagens, mãos, costas ou silhuetas (lista abaixo, conferida a olho na folha de contato).

Uso (na raiz do repositório):
    .tmp\\siglip\\Scripts\\python.exe ferramentas\\siglip\\pinterest.py [areas_siglip.json]

Grava as imagens em .tmp/siglip/pinterest/ (fora do repositório), uma folha de contato e a nota,
usando os vetores e os limites de App/Lumea/Resources/Classificador/areas_siglip.json.
"""
from __future__ import annotations

import json
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont, ImageOps

from comum import AREAS, IMAGENS, RAIZ, SAIDA_APP, carregar, notas_do_app, vetores_de_imagens

PASTA = RAIZ / ".tmp/siglip/pinterest"
FONTES = Path("C:/Windows/Fonts")

# Fotos de reserva (3ª e 6ª de cada subtema) sem rosto. 1ª = recorte, 2ª = frase por cima, as 3 = colagem.
FOTOS = {
    "health_body": ["health_body.food-03", "health_body.energy-06", "health_body.rest-03"],
    "finances": ["finances.investing-03", "finances.car-12", "finances.car-06"],
    "career": ["career.workspace-03", "career.stage-03", "career.team-03"],
    "love": ["love.romance-03", "love.wedding-03", "love.romance-06"],
    "family": ["family.gathering-06", "family.play-06", "family.care-03"],
    "spirituality": ["spirituality.meditation-06", "spirituality.gratitude-03", "spirituality.faith-12"],
    "home": ["home.decor-03", "home.garden-06", "home.order-03"],
    "travel": ["travel.mountains-03", "travel.cities-06", "travel.beach-03"],
    "personal_growth": ["personal_growth.discipline-03", "personal_growth.discipline-06", "personal_growth.skills-09"],
    "leisure": ["leisure.music-06", "leisure.outdoors-03", "leisure.creativity-03"],
    "studies": ["personal_growth.reading-06", "career.study-03", "career.workspace-06"],
    "self_care": ["self_care.skincare-03", "self_care.style-06", "self_care.style-09"],
}

FRASES = {
    "health_body": ("Meu corpo, meu templo", "Strong is the new beautiful"),
    "finances": ("Dinheiro guardado é liberdade", "My money works for me"),
    "career": ("Eu nasci para brilhar no que faço", "Boss moves only"),
    "love": ("Amor que acalma o coração", "You are my favorite place"),
    "family": ("Família é onde a vida começa", "Home is wherever we are together"),
    "spirituality": ("Gratidão, fé e paz interior", "Breathe, trust, let go"),
    "home": ("Lar doce lar", "My cozy little home"),
    "travel": ("O mundo é grande demais para ficar parada", "Wanderlust"),
    "personal_growth": ("Todo dia um pouco melhor", "Become the best version of you"),
    "leisure": ("Mais domingos, mais risadas", "Good times and tan lines"),
    "studies": ("Um idioma novo por ano", "Study hard, dream big"),
    "self_care": ("Hoje eu cuido de mim", "Take care of yourself first"),
}

FUNDOS = [(244, 228, 220), (226, 236, 228), (232, 226, 244), (250, 240, 214), (222, 232, 242)]


def fonte(nome: str, tamanho: int) -> ImageFont.FreeTypeFont:
    for n in (nome, "georgia.ttf", "arial.ttf"):
        if (FONTES / n).exists():
            return ImageFont.truetype(str(FONTES / n), tamanho)
    return ImageFont.load_default(tamanho)


def abrir(id_: str) -> Image.Image:
    return Image.open(IMAGENS / f"{id_}.jpg").convert("RGB")


def vertical(img: Image.Image, w: int = 600, h: int = 900) -> Image.Image:
    return ImageOps.fit(img, (w, h), Image.Resampling.LANCZOS)


def texto_centralizado(d: ImageDraw.ImageDraw, caixa, texto: str, f, cor, largura_max: int):
    palavras, linhas, atual = texto.split(), [], ""
    for p in palavras:
        teste = (atual + " " + p).strip()
        if d.textlength(teste, font=f) <= largura_max:
            atual = teste
        else:
            linhas.append(atual)
            atual = p
    linhas.append(atual)
    alt = f.size * 1.25
    x0, y0, x1, y1 = caixa
    y = (y0 + y1) / 2 - alt * len(linhas) / 2
    for linha in linhas:
        d.text(((x0 + x1) / 2, y), linha, font=f, fill=cor, anchor="ma")
        y += alt


def recorte_filtro(img: Image.Image, i: int) -> Image.Image:
    v = vertical(img)
    if i % 3 == 0:  # quente e suave
        v = ImageEnhance.Color(v).enhance(0.75)
        v = Image.blend(v, Image.new("RGB", v.size, (255, 214, 170)), 0.18)
    elif i % 3 == 1:  # preto e branco com grão
        v = ImageOps.grayscale(v).convert("RGB")
        ruido = Image.effect_noise(v.size, 24).convert("RGB")
        v = Image.blend(v, ruido, 0.08)
    else:  # desbotado
        v = ImageEnhance.Contrast(v).enhance(0.7)
        v = ImageEnhance.Brightness(v).enhance(1.1)
    return v


def frase_por_cima(img: Image.Image, frase: str) -> Image.Image:
    v = vertical(img)
    v = Image.blend(v, Image.new("RGB", v.size, (0, 0, 0)), 0.35)
    d = ImageDraw.Draw(v)
    texto_centralizado(d, (40, 0, 560, 900), frase, fonte("georgiab.ttf", 58), (255, 255, 255), 500)
    return v


def colagem(imgs: list[Image.Image], frase: str) -> Image.Image:
    c = Image.new("RGB", (600, 900), (250, 247, 242))
    c.paste(ImageOps.fit(imgs[0], (560, 420)), (20, 20))
    c.paste(ImageOps.fit(imgs[1], (272, 300)), (20, 460))
    c.paste(ImageOps.fit(imgs[2], (272, 300)), (308, 460))
    d = ImageDraw.Draw(c)
    texto_centralizado(d, (20, 770, 580, 890), frase, fonte("segoesc.ttf", 34), (80, 60, 50), 540)
    return c


def cartao(frase: str, i: int) -> Image.Image:
    c = Image.new("RGB", (600, 900), FUNDOS[i % len(FUNDOS)])
    d = ImageDraw.Draw(c)
    d.rectangle((30, 30, 570, 870), outline=(120, 100, 90), width=2)
    texto_centralizado(d, (60, 0, 540, 900), frase, fonte("georgiai.ttf", 60), (70, 55, 50), 470)
    return c


def gerar() -> list[dict]:
    PASTA.mkdir(parents=True, exist_ok=True)
    itens = []
    for i, area in enumerate(AREAS):
        ids = FOTOS[area]
        fotos = [abrir(x) for x in ids]
        pt, en = FRASES[area]
        feitas = {
            "recorte": recorte_filtro(fotos[0], i),
            "frase_por_cima": frase_por_cima(fotos[1], pt if i % 2 == 0 else en),
            "colagem": colagem(fotos, en if i % 2 == 0 else pt),
            "cartao": cartao(pt if i % 2 else en, i),
        }
        # Uma 5ª imagem para metade das áreas: recorte quadrado bem fechado no centro, saturado.
        if i % 2 == 0:
            q = ImageOps.fit(fotos[2], (600, 600), centering=(0.5, 0.5))
            q = q.crop((100, 100, 500, 500)).resize((600, 600))
            feitas["recorte_fechado"] = ImageEnhance.Color(q).enhance(1.4)
        for tipo, im in feitas.items():
            nome = f"{area}--{tipo}.jpg"
            im.save(PASTA / nome, quality=88)
            itens.append({"arquivo": nome, "area": area, "tipo": tipo})
    (PASTA / "gabarito.json").write_text(json.dumps(itens, ensure_ascii=False, indent=1), encoding="utf-8")
    folha(itens)
    return itens


def folha(itens: list[dict]) -> None:
    """Folha de contato para conferir a olho (sem rosto)."""
    cols, w, h = 9, 150, 225
    linhas = (len(itens) + cols - 1) // cols
    f = Image.new("RGB", (cols * w, linhas * h), (255, 255, 255))
    for k, x in enumerate(itens):
        im = Image.open(PASTA / x["arquivo"])
        f.paste(ImageOps.fit(im, (w - 6, h - 6)), ((k % cols) * w + 3, (k // cols) * h + 3))
    f.save(PASTA / "folha.jpg", quality=85)


def main() -> None:
    import sys
    itens = gerar()
    arquivo = Path(sys.argv[1]) if len(sys.argv) > 1 else SAIDA_APP
    cfg = json.loads(arquivo.read_text(encoding="utf-8"))
    print(f"Vetores e limites de {arquivo}\n")
    m, _ = carregar(cfg["modelo"])
    img = vetores_de_imagens(m, [Image.open(PASTA / x["arquivo"]) for x in itens])

    notas = notas_do_app(img, cfg)
    ordem = np.argsort(-notas, 1)
    n1 = notas[np.arange(len(notas)), ordem[:, 0]]
    n2 = notas[np.arange(len(notas)), ordem[:, 1]]
    lim, folga = cfg["limites"]["nota"], cfg["limites"]["folga"]
    pred = np.where((n1 >= lim) & (n1 - n2 >= folga), ordem[:, 0], -1)

    por_tipo = defaultdict(Counter)
    for i, x in enumerate(itens):
        r = "sem área" if pred[i] < 0 else ("certa" if AREAS[pred[i]] == x["area"] else "errada")
        por_tipo[x["tipo"]][r] += 1
        por_tipo["TOTAL"][r] += 1
        top1 = AREAS[ordem[i, 0]]
        print(f'{x["arquivo"]:40} → {("sem área" if pred[i] < 0 else AREAS[pred[i]]):16} '
              f'(1ª {top1} {n1[i]:.3f}, folga {n1[i] - n2[i]:.3f}) {"" if r == "certa" else "← " + r}')
    print()
    for tipo, c in por_tipo.items():
        n = sum(c.values())
        print(f"{tipo:16} {n:3} imagens · certas {c['certa'] / n:.0%} · erradas {c['errada'] / n:.0%} · sem área {c['sem área'] / n:.0%}")
    # 1ª área certa, sem limite (o que o modelo "acha", antes da regra de aceitar)
    topo = np.mean([AREAS[ordem[i, 0]] == x["area"] for i, x in enumerate(itens)])
    print(f"\n1ª área certa, sem limite: {topo:.0%}")


if __name__ == "__main__":
    main()
