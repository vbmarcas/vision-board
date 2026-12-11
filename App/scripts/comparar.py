#!/usr/bin/env python3
"""Monta as comparações foto do app x esboço (docs/esbocos/comparacao/).

Uso: python App/scripts/comparar.py <pasta com as fotos do artefato "telas">

Cada esboço tem os iPhones lado a lado: 390 pt de largura, 56 de espaço, 64 de margem (gerador_esbocos.py).
A foto do iPhone 16 é reduzida para a mesma altura do iPhone do esboço.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
ESBOCOS = os.path.join(RAIZ, 'docs', 'esbocos')
SAIDA = os.path.join(ESBOCOS, 'comparacao')
FUNDO = (0xE6, 0xE9, 0xE2)

# (nome da saída, foto do app, esboço, posição do iPhone no esboço, ou a caixa (x0, y0, x1, y1) dele)
PARES = [
    ('01-boas-vindas', '01-boas-vindas', 'Tela1Onboarding.png', 0),
    # Decisão 38: Metas (1ª aba) e Murais. O esboço tem outra escala: vale a caixa de cada iPhone.
    ('12-metas', '12-metas', 'Tela9MetasPrimeiro.png', (60, 182, 784, 1345)),
    ('10-murais', '10-murais', 'Tela9MetasPrimeiro.png', (864, 182, 1588, 1548)),
    ('09-assinatura', '09-assinatura', 'Tela2Onboarding.png', 3),
]


def recorte_do_esboco(arquivo, indice):
    img = Image.open(os.path.join(ESBOCOS, arquivo)).convert('RGB')
    if isinstance(indice, tuple):
        caixa = img.crop(indice)
        return caixa.resize((round(caixa.width * 844 / caixa.height), 844), Image.LANCZOS)
    x0 = 64 + indice * (390 + 56)
    meio = x0 + 195
    topo = None
    # Começa abaixo do título e da descrição do esboço (até 2 linhas).
    for y in range(150, img.height):
        r, g, b = img.getpixel((meio, y))
        if abs(r - FUNDO[0]) + abs(g - FUNDO[1]) + abs(b - FUNDO[2]) > 40:
            topo = y
            break
    if topo is None:
        raise SystemExit(f'iPhone {indice} não achado em {arquivo}')
    return img.crop((x0, topo, x0 + 390, topo + 844))


def main():
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    fotos = sys.argv[1]
    os.makedirs(SAIDA, exist_ok=True)
    fonte = None
    for nome in ('segoeui.ttf', 'DejaVuSans.ttf', 'Arial.ttf'):
        try:
            fonte = ImageFont.truetype(nome, 22)
            break
        except OSError:
            pass
    fonte = fonte or ImageFont.load_default(size=22)
    for saida, foto, esboco, indice in PARES:
        for idioma in ('pt-BR', 'en'):
            caminho = os.path.join(fotos, f'{foto}-{idioma}-iphone-16.png')
            if not os.path.exists(caminho):
                print(f'falta a foto: {caminho}')
                continue
            app = Image.open(caminho).convert('RGB')
            altura = 844
            app = app.resize((round(app.width * altura / app.height), altura), Image.LANCZOS)
            desenho = recorte_do_esboco(esboco, indice)
            margem, titulo = 40, 50
            folha = Image.new('RGB', (margem * 3 + app.width + desenho.width, altura + margem * 2 + titulo), FUNDO)
            folha.paste(app, (margem, margem + titulo))
            folha.paste(desenho, (margem * 2 + app.width, margem + titulo))
            d = ImageDraw.Draw(folha)
            d.text((margem, margem), f'App ({idioma}, iPhone 16)', fill=(0x1F, 0x2A, 0x22), font=fonte)
            d.text((margem * 2 + app.width, margem), 'Esboço aprovado', fill=(0x1F, 0x2A, 0x22), font=fonte)
            destino = os.path.join(SAIDA, f'{saida}-{idioma}.png')
            folha.save(destino, optimize=True)
            print(destino)


if __name__ == '__main__':
    main()
