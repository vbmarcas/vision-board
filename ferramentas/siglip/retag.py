"""Gera ferramentas/siglip/retag_pacote.json: as fotos do pacote que mudam de área (gabarito_ajustes.json),
com a área e o subtema novos. O Programador aplica essa lista no catálogo do pacote (item 72a).

O subtema novo é o de maior cosseno entre as frases (EN, com "a photo of") dos subtemas da área nova,
salvo as regras fixas abaixo. Uso (na raiz do repositório):
    .tmp\\siglip\\Scripts\\python.exe ferramentas\\siglip\\retag.py
"""
from __future__ import annotations

import json

import numpy as np

from calibrar import lista_de_frases
from comum import MODELO_PADRAO, PASTA, ajustes_do_gabarito, carregar, frases, manifesto, vetores_de_textos, vetores_do_pacote

# Regras fixas (decisão 52): capelo e diploma são curso ou faculdade. Revisão a olho: livro aberto
# na mesa é leitura (o modelo dizia "exams" por causa de "study desk"); pessoa pequena na praia é praia.
FIXOS = {**{f"career.study-0{i}": "studies.course" for i in range(1, 7)},
         "career.workspace-05": "studies.reading", "career.workspace-06": "studies.reading",
         "health_body.energy-04": "travel.beach"}


def main() -> None:
    m, p = carregar(MODELO_PADRAO)
    itens, img = vetores_do_pacote(m, MODELO_PADRAO)
    lista = [x for x in lista_de_frases(frases(), ("en",), True) if x["subtema"]]
    vet = vetores_de_textos(m, p, [x["texto"] for x in lista])
    ajustes = ajustes_do_gabarito()
    por_id = {x["id"]: i for i, x in enumerate(itens)}
    fotos = []
    for foto, area in ajustes.items():
        x = itens[por_id[foto]]
        if foto in FIXOS:
            sub, como = FIXOS[foto], "regra"
        else:
            ks = [k for k, fr in enumerate(lista) if fr["area"] == area]
            sub, como = lista[ks[int(np.argmax(vet[ks] @ img[por_id[foto]]))]]["subtema"], "modelo"
        fotos.append({"id": foto, "arquivo": x["arquivo"], "de": f'{x["area"]}.{x["subtema"]}',
                      "area": area, "subtema": sub, "escolhaDoSubtema": como})
    saida = {
        "versao": 1,
        "nota": "Fotos do pacote que mudam de área (decisões 51 e 52). O resto segue o manifest.json. "
                "Gerado por ferramentas/siglip/retag.py a partir de gabarito_ajustes.json.",
        "fotos": fotos,
    }
    (PASTA / "retag_pacote.json").write_text(json.dumps(saida, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for f in fotos:
        print(f'{f["id"]:30} {f["de"]:28} → {f["subtema"]:20} ({f["escolhaDoSubtema"]})')
    print(f"\nGravado ferramentas/siglip/retag_pacote.json: {len(fotos)} fotos")


if __name__ == "__main__":
    main()
