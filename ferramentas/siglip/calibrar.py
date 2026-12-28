"""Calcula os vetores das frases, calibra os limites nas fotos do pacote e grava:

- App/Lumea/Resources/Classificador/areas_siglip.json (vetores das frases + regra + limites, para o app);
- ferramentas/siglip/referencia.json (5 fotos, vetores de PyTorch, para conferir o Core ML no Mac).

Uso (Windows, na raiz do repositório):
    .tmp\\siglip\\Scripts\\python.exe ferramentas\\siglip\\calibrar.py [--modelo ID] [--so-testar]

Separação: em cada subtema, 1 foto em cada 3 (a 3ª, a 6ª...) fica de reserva e só entra na nota final.
As escolhas (idioma das frases, prefixo, limite e folga) usam só as outras 2/3. O gabarito é o de cena
(gabarito_cena.json): em que área cairia uma foto assim, subida pela pessoa. A nota com o gabarito dos murais sai junto. A regra é sempre "top3", a
única que o app lê (AreaVectors, no Swift); as outras saem na tabela só para comparar.

Cortes: "antigas" são as 252 fotos do piloto (têm numeroNoPiloto no manifest); "novas", as que entraram depois
(rodada 8b). Um quarto das novas é foto de cidade, que é fácil: olhe também a tabela por subtema.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
from collections import defaultdict
from itertools import product

import numpy as np

from pathlib import Path

from comum import (AREAS, MODELO_PADRAO, PASTA, RAIZ, SAIDA_APP, TAMANHO, ModeloSobDemanda, ajustes_do_gabarito, conferir_gabarito,
                   cena, frases, gabarito as gabarito_de, notas_do_app, notas_por_regra, normalizar, subtemas_do_app,
                   vetores_do_pacote)

META_CERTAS = 0.85
META_SEM_AREA = 0.10
PREFIXO = {"pt": "uma foto de ", "en": "a photo of "}
# O que o app sabe ler. Gravar outra regra faria o AreaVectors recusar o arquivo e o motor seguir sem o SigLIP.
REGRAS_DO_APP = ("top3",)
REGRAS = {
    "media": "maior cosseno entre a foto e a média das frases de cada grupo (geral da área e cada subtema)",
    "frase": "maior cosseno entre a foto e uma frase da área",
    "top3": "média dos 3 maiores cossenos entre a foto e as frases da área",
}


def lista_de_frases(f: dict, idiomas: tuple[str, ...], prefixo: bool) -> list[dict]:
    """Todas as frases, com área e subtema (None = frase geral da área)."""
    saida = []
    for area, por_idioma in f["areas"].items():
        for i in idiomas:
            saida += [{"area": area, "subtema": None, "texto": (PREFIXO[i] if prefixo else "") + t}
                      for t in por_idioma[i]]
    for sub, por_idioma in f["subtemas"].items():
        for i in idiomas:
            saida += [{"area": sub.split(".")[0], "subtema": sub, "texto": (PREFIXO[i] if prefixo else "") + t}
                      for t in por_idioma[i]]
    return saida


def notas_media(img: np.ndarray, lista: list[dict], vet: np.ndarray) -> np.ndarray:
    """Regra antiga ("media"): média de cada grupo, maior cosseno por área."""
    grupos = defaultdict(list)
    for k, x in enumerate(lista):
        grupos[(x["area"], x["subtema"])].append(k)
    colunas = []
    for area in AREAS:
        ms = [normalizar(vet[ks].mean(0)) for (a, _), ks in grupos.items() if a == area]
        colunas.append((img @ np.stack(ms).T).max(1) if ms else np.full(len(img), -1.0))
    return np.stack(colunas, 1)


def decidir(notas: np.ndarray, limite: float, folga: float) -> np.ndarray:
    """Índice da área ou −1 (sem área)."""
    ordem = np.argsort(-notas, 1)
    n1 = notas[np.arange(len(notas)), ordem[:, 0]]
    n2 = notas[np.arange(len(notas)), ordem[:, 1]]
    ok = (n1 >= limite) & (n1 - n2 >= folga)
    return np.where(ok, ordem[:, 0], -1)


def medir(pred: np.ndarray, gabarito: np.ndarray) -> dict:
    n = len(gabarito)
    com_area = pred >= 0
    certas = int((pred == gabarito).sum())
    return {
        "fotos": n,
        "certas": certas,
        "certasDoTotal": round(certas / n, 4),
        "semArea": round(float(1 - com_area.mean()), 4),
        "certasDasComArea": round(float(certas / max(1, com_area.sum())), 4),
    }


def cortes(itens: list[dict]) -> dict[str, np.ndarray]:
    """Todas as fotos, as 252 antigas (do piloto) e as novas."""
    velha = np.array([x.get("numeroNoPiloto") is not None for x in itens])
    return {"todas": np.ones(len(itens), dtype=bool), "antigas": velha, "novas": ~velha}


def medir_cortes(itens: list[dict], pred: np.ndarray, gabarito: np.ndarray, reserva: np.ndarray) -> dict:
    """A nota de cada corte, com todas as fotos dele e só com as da reserva."""
    saida = {}
    for nome, sel in cortes(itens).items():
        saida[nome] = medir(pred[sel], gabarito[sel])
        saida["reserva" + ("" if nome == "todas" else nome.capitalize())] = medir(pred[sel & reserva], gabarito[sel & reserva])
    return saida


def linha_da_nota(nome: str, r: dict) -> str:
    sem = round(r["semArea"] * r["fotos"])
    return (f'  {nome:22} {r["certas"]:3}/{r["fotos"]:<3} certas ({r["certasDoTotal"]:.1%}) · '
            f'{r["fotos"] - r["certas"] - sem:2} em área errada · {sem:2} sem área ({r["semArea"]:.1%})')


def imprimir_cortes(c: dict) -> None:
    print("Nota por corte:")
    for nome, texto in (("todas", "todas"), ("antigas", "antigas (piloto)"), ("novas", "novas"), ("reserva", "reserva, todas"),
                        ("reservaAntigas", "reserva, antigas"), ("reservaNovas", "reserva, novas")):
        print(linha_da_nota(texto, c[nome]))


def imprimir_murais(pred: np.ndarray, dos_murais: np.ndarray, reserva: np.ndarray) -> None:
    print("Com o gabarito dos murais (a área que o app usa no pacote):")
    print(linha_da_nota("todas", medir(pred, dos_murais)))
    print(linha_da_nota("reserva, todas", medir(pred[reserva], dos_murais[reserva])))


def subtemas_previstos(img: np.ndarray, pred: np.ndarray, lista: list[dict], vet: np.ndarray) -> list[str | None]:
    """O subtema que o app daria: o da frase de maior cosseno, entre as frases da área prevista que têm subtema."""
    da_area = {a: [k for k, x in enumerate(lista) if x["area"] == a and x["subtema"]] for a in AREAS}
    saida = []
    for i, p in enumerate(pred):
        ks = da_area[AREAS[p]] if p >= 0 else []
        saida.append(lista[ks[int(np.argmax(vet[ks] @ img[i]))]]["subtema"] if ks else None)
    return saida


def por_subtema(itens: list[dict], pred: np.ndarray, gabarito: np.ndarray, previstos: list[str | None]) -> dict[str, dict]:
    """Por subtema (o que o app usa): fotos, quantas na área certa, sem área e no subtema certo. "novo" = só tem fotos da 8b."""
    velha = cortes(itens)["antigas"]
    grupos = defaultdict(list)
    for i, s in enumerate(subtemas_do_app(itens)):
        grupos[s].append(i)
    return {s: {"fotos": len(ks), "areaCerta": sum(bool(pred[i] == gabarito[i]) for i in ks),
                "semArea": sum(bool(pred[i] < 0) for i in ks), "subtemaCerto": sum(previstos[i] == s for i in ks),
                "novo": not any(velha[i] for i in ks)}
            for s, ks in sorted(grupos.items())}


def imprimir_subtemas(tabela: dict[str, dict]) -> None:
    for titulo, novo in (("Subtemas novos", True), ("Subtemas antigos", False)):
        print(f"\n{titulo}: área certa · sem área · subtema certo")
        for s, r in tabela.items():
            if r["novo"] == novo:
                print(f'  {s:28} {r["areaCerta"]:2}/{r["fotos"]:<3} ({r["areaCerta"] / r["fotos"]:4.0%}) · {r["semArea"]:2} · {r["subtemaCerto"]:2}/{r["fotos"]}')
    media = np.mean([r["areaCerta"] / r["fotos"] for r in tabela.values()])
    print(f"  média por subtema (cada um pesa igual): {media:.1%}")


def calibrar(notas: np.ndarray, gabarito: np.ndarray) -> tuple[float, float, dict]:
    """Limite e folga que dão mais certas no total com no máximo 10% sem área.
    Empate: mais certas entre as com área; depois o limite e a folga mais altos (mais cautela)."""
    top = np.sort(notas, 1)[:, -1]
    melhor = None
    for limite in np.round(np.arange(np.floor(top.min() * 400) / 400, top.max(), 0.0025), 4):
        for folga in np.round(np.arange(0, 0.0401, 0.0025), 4):
            r = medir(decidir(notas, limite, folga), gabarito)
            if r["semArea"] > META_SEM_AREA:
                continue
            chave = (r["certasDoTotal"], r["certasDasComArea"], limite, folga)
            if melhor is None or chave > melhor[0]:
                melhor = (chave, float(limite), float(folga), r)
    return melhor[1], melhor[2], melhor[3]


def matriz(pred: np.ndarray, gabarito: np.ndarray) -> str:
    curto = {"health_body": "saude", "finances": "finan", "career": "carre", "love": "amor",
             "family": "famil", "spirituality": "espir", "home": "casa", "travel": "viag",
             "personal_growth": "desen", "leisure": "lazer", "studies": "estud", "self_care": "autoc"}
    cab = "gabarito \\ previsto".ljust(20) + "".join(curto[a].rjust(6) for a in AREAS) + "  sem".rjust(6) + "  acerto"
    linhas = [cab]
    for i, a in enumerate(AREAS):
        sel = gabarito == i
        cont = [int(((pred == j) & sel).sum()) for j in range(len(AREAS))]
        sem = int(((pred == -1) & sel).sum())
        linhas.append(a.ljust(20) + "".join(str(c).rjust(6) for c in cont) + str(sem).rjust(6)
                      + f"  {cont[i]}/{int(sel.sum())}".rjust(9))
    return "\n".join(linhas)


def separar(itens: list[dict]) -> np.ndarray:
    """True = reserva (1/3 de cada subtema)."""
    vistos: dict[str, int] = defaultdict(int)
    reserva = []
    for x in itens:
        k = f'{x["area"]}.{x["subtema"]}'
        reserva.append(vistos[k] % 3 == 2)
        vistos[k] += 1
    return np.array(reserva)


def pior_par(pred: np.ndarray, gabarito: np.ndarray) -> str:
    """O par de áreas que mais se confunde (nos dois sentidos)."""
    melhor = (0, "")
    for i in range(len(AREAS)):
        for j in range(i + 1, len(AREAS)):
            n = int(((gabarito == i) & (pred == j)).sum() + ((gabarito == j) & (pred == i)).sum())
            if n > melhor[0]:
                melhor = (n, f"{AREAS[i]} × {AREAS[j]}: {n} fotos")
    return melhor[1] or "nenhum"


def paisagens(itens: list[dict], pred: np.ndarray, sel: np.ndarray) -> str:
    """Paisagens (as de Viagens do pacote + as movidas para Viagens) que caem em Viagens."""
    fora = {f for f, a in cena().items() if a != "travel"}
    movidas = ({f for f, a in ajustes_do_gabarito().items() if a == "travel"} | {f for f, a in cena().items() if a == "travel"}) - fora
    t = AREAS.index("travel")
    linhas = []
    for nome, filtro in (("movidas para Viagens", lambda x: x["id"] in movidas),
                         ("todas as paisagens", lambda x: x["id"] in movidas or x["area"] == "travel")):
        ks = [i for i, x in enumerate(itens) if filtro(x) and sel[i]]
        linhas.append(f"{nome}: {sum(pred[i] == t for i in ks)}/{len(ks)}")
    return " · ".join(linhas)


def arred(v: np.ndarray) -> list[float]:
    return [round(float(x), 4) for x in v]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--modelo", default=MODELO_PADRAO)
    ap.add_argument("--so-testar", action="store_true", help="só imprime as notas; não grava nada")
    ap.add_argument("--gravar-em", type=Path, default=SAIDA_APP,
                    help="onde gravar o areas_siglip.json (padrão: o do app); a referência só é gravada no padrão")
    ap.add_argument("--antes", type=Path, help="só mede um areas_siglip.json já gravado, com o gabarito novo")
    args = ap.parse_args()

    m = ModeloSobDemanda(args.modelo)
    conferir_gabarito()
    itens, img = vetores_do_pacote(m, args.modelo)
    gabarito = np.array([AREAS.index(a) for a in gabarito_de(itens)])
    dos_murais = np.array([AREAS.index(a) for a in gabarito_de(itens, pela_cena=False)])
    reserva = separar(itens)
    cal = ~reserva
    if args.antes:
        cfg = json.loads(args.antes.read_text(encoding="utf-8"))
        pred = decidir(notas_do_app(img, cfg), cfg["limites"]["nota"], cfg["limites"]["folga"])
        print(f"ANTES ({args.antes.name}), gabarito novo:")
        imprimir_cortes(medir_cortes(itens, pred, gabarito, reserva))
        imprimir_murais(pred, dos_murais, reserva)
        vet = np.array([x["vetor"] for x in cfg["frases"]], dtype=np.float32)
        imprimir_subtemas(por_subtema(itens, pred, gabarito, subtemas_previstos(img, pred, cfg["frases"], vet)))
        print()
        print(f"  paisagens da calibração em Viagens: {paisagens(itens, pred, cal)}")
        print(f"  paisagens da reserva em Viagens: {paisagens(itens, pred, reserva)}")
        print(f"  pior par (todas): {pior_par(pred, gabarito)}")
        print(matriz(pred, gabarito))
        return
    f = frases()
    print(f"Modelo {args.modelo}: {len(itens)} fotos, {cal.sum()} para calibrar e {reserva.sum()} de reserva.\n")

    # 1. Escolha do idioma das frases e do prefixo, só na calibração (e só entre as regras que o app lê).
    resultados = []
    candidatos = {}
    for idiomas, prefixo in product((("pt",), ("en",), ("pt", "en")), (False, True)):
        lista = lista_de_frases(f, idiomas, prefixo)
        vet = m.textos([x["texto"] for x in lista])
        candidatos[(idiomas, prefixo)] = (lista, vet)
        for regra in REGRAS:
            if regra == "media":
                notas = notas_media(img, lista, vet)
            else:
                notas = notas_por_regra(img, vet, [x["area"] for x in lista], regra)
            limite, folga, r = calibrar(notas[cal], gabarito[cal])
            topo1 = float((notas[cal].argmax(1) == gabarito[cal]).mean())
            if regra in REGRAS_DO_APP:
                resultados.append((r["certasDoTotal"], r["certasDasComArea"], len(idiomas), prefixo,
                                   idiomas, regra, limite, folga, r))
            print(f"frases {'+'.join(idiomas):6} prefixo {'sim' if prefixo else 'não'} regra {regra:5} "
                  f"1ª área certa {topo1:.1%} · limite {limite:.4f} folga {folga:.4f} → certas {r['certasDoTotal']:.1%}, "
                  f"sem área {r['semArea']:.1%}")
    # Empate na calibração: mais idiomas, com prefixo.
    resultados.sort(key=lambda x: x[:4], reverse=True)
    *_, idiomas, regra, limite, folga, rcal = resultados[0]
    prefixo = resultados[0][3]
    lista, vet = candidatos[(idiomas, prefixo)]
    print(f"\nEscolha (pela calibração): frases {'+'.join(idiomas)}, prefixo {'sim' if prefixo else 'não'}, "
          f"regra {regra}, limite {limite}, folga {folga}.")

    notas = (notas_media(img, lista, vet) if regra == "media"
             else notas_por_regra(img, vet, [x["area"] for x in lista], regra))
    pred = decidir(notas, limite, folga)
    notas_dos_cortes = medir_cortes(itens, pred, gabarito, reserva)
    print(f"\nCalibração (2/3): {rcal}\n")
    imprimir_cortes(notas_dos_cortes)
    imprimir_murais(pred, dos_murais, reserva)
    print("\nMatriz de confusão, reserva (1/3):")
    print(matriz(pred[reserva], gabarito[reserva]))
    print(f"\nMatriz de confusão, todas as {len(itens)}:")
    print(matriz(pred, gabarito))
    print(f"\nPior par, reserva: {pior_par(pred[reserva], gabarito[reserva])} · todas: {pior_par(pred, gabarito)}")
    print(f"Paisagens da calibração em Viagens: {paisagens(itens, pred, cal)}")
    print(f"Paisagens da reserva em Viagens: {paisagens(itens, pred, reserva)}")

    previstos = subtemas_previstos(img, pred, lista, vet)
    subtemas = por_subtema(itens, pred, gabarito, previstos)
    imprimir_subtemas(subtemas)
    certos = sum(s == p for i, (s, p) in enumerate(zip(subtemas_do_app(itens), previstos)) if pred[i] == gabarito[i])
    print(f"\nSubtema certo nas fotos com área certa: {certos}/{notas_dos_cortes['todas']['certas']} "
          f"({certos / max(1, notas_dos_cortes['todas']['certas']):.1%})")

    erradas = [(x["id"], "→", AREAS[pred[i]] if pred[i] >= 0 else "sem área", f"(certo: {AREAS[gabarito[i]]})",
                "reserva" if reserva[i] else "")
               for i, x in enumerate(itens) if pred[i] != gabarito[i]]
    print(f"\nErradas ou sem área ({len(erradas)}):")
    for e in erradas:
        print("  ", *e)

    if args.so_testar:
        return

    # 2. Arquivo do app.
    saida = {
        "versao": 1,
        "modelo": args.modelo,
        "dimensao": int(img.shape[1]),
        "data": dt.date.today().isoformat(),
        "origem": "ferramentas/siglip/frases.json, calculado por ferramentas/siglip/calibrar.py",
        "entrada": {
            "largura": TAMANHO, "altura": TAMANHO,
            "redimensionar": "esticar para 256×256, sem cortar (no Vision: imageCropAndScaleOption = .scaleFill)",
            "normalizacao": "(pixel / 255 − 0,5) / 0,5; já vem dentro do SigLIPImagem.mlpackage",
            "saida": "vetor de 768 já normalizado (norma 1)",
        },
        "regra": {
            "tipo": regra,
            "nota": REGRAS[regra],
            "aceitar": "1ª área se nota ≥ limites.nota e (nota da 1ª − nota da 2ª) ≥ limites.folga; senão, sem área",
            "subtema": "subtema da frase de maior cosseno entre as frases da área escolhida que têm subtema",
            "cosseno": "produto escalar: o vetor da foto e o das frases já têm norma 1",
        },
        "limites": {"nota": limite, "folga": folga},
        # "cena" vai junto para o ClassificadorTests (Mac) medir com o mesmo gabarito daqui.
        "calibracao": {"calibracao": rcal, **notas_dos_cortes, "todasPelosMurais": medir(pred, dos_murais), "cena": cena(),
                       "subtemasNovos": {s: {k: v for k, v in r.items() if k != "novo"} for s, r in subtemas.items() if r["novo"]}},
        "frases": [{"area": x["area"], "subtema": x["subtema"], "texto": x["texto"], "vetor": arred(vet[k])}
                   for k, x in enumerate(lista)],
    }
    destino = args.gravar_em.resolve()
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(json.dumps(saida, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"\nGravado {destino}: {len(lista)} frases, {destino.stat().st_size / 1024:.0f} KB")
    if destino != SAIDA_APP.resolve():
        return

    # 3. Referência para o Core ML: 1 foto de 5 áreas diferentes.
    escolhidas = ["health_body.food-01", "career.workspace-01", "travel.mountains-01",
                  "home.decor-02", "leisure.music-02"]
    ref = {
        "modelo": args.modelo,
        "data": dt.date.today().isoformat(),
        "nota": "Vetores de PyTorch (float32), normalizados, das fotos esticadas para 256×256 com PIL bilinear.",
        "fotos": [{"arquivo": x["arquivo"], "vetor": [round(float(v), 6) for v in img[i]]}
                  for i, x in enumerate(itens) if x["id"] in escolhidas],
    }
    (PASTA / "referencia.json").write_text(json.dumps(ref, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"Gravado ferramentas/siglip/referencia.json ({len(ref['fotos'])} fotos)")


if __name__ == "__main__":
    main()
