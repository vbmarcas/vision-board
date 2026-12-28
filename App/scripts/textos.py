#!/usr/bin/env python3
"""Confere e gera o catálogo de textos do app (Lumea/Resources/Localizable.xcstrings).

- Lê todo literal de texto dos .swift do app.
- Cada literal é: traduzido (TRADUCOES), ou ignorado de propósito (IGNORAR, com motivo).
- Falha (saída 1) se algum literal não estiver em nenhuma das duas listas, ou se sobrar tradução sem uso.
- Falha também se o .xcstrings estiver atrasado: é ele que o app lê, e o texto novo sairia em português no iPhone em inglês.
- Com --gerar, escreve o .xcstrings (fonte pt-BR, tradução en).
"""
import json, os, re, sys

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
# Textos do app e do widget (o widget usa o mesmo catálogo).
FONTES = [os.path.join(RAIZ, 'Lumea'), os.path.join(RAIZ, 'LumeaWidget')]
CATALOGO = os.path.join(RAIZ, 'Lumea', 'Resources', 'Localizable.xcstrings')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traducoes import TRADUCOES, IGNORAR, INTEIROS  # noqa: E402

LITERAL = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
INTERP = re.compile(r'\\\(([^()]*(?:\([^()]*\)[^()]*)*)\)')


def chave(literal):
    r"""Troca \(expr) pelo especificador: %lld para inteiros conhecidos, %@ para o resto."""
    def troca(m):
        expr = m.group(1).strip()
        return '%lld' if expr in INTEIROS else '%@'
    return INTERP.sub(troca, literal)


def literais():
    achados = {}
    for pasta, _, arquivos in (item for raiz in FONTES for item in os.walk(raiz)):
        for nome in arquivos:
            if not nome.endswith('.swift'):
                continue
            caminho = os.path.join(pasta, nome)
            for n, linha in enumerate(open(caminho, encoding='utf-8'), 1):
                if linha.strip().startswith('//') or linha.strip().startswith('///'):
                    continue
                for m in LITERAL.finditer(linha):
                    antes = linha[:m.start()]
                    if antes.rstrip().endswith('verbatim:'):
                        continue
                    texto = m.group(1)
                    if not re.search(r'[A-Za-zÀ-ú]', texto):
                        continue
                    # Identificadores (play.fill, tela.x, 01-boas-vindas): sem espaço, sem maiúscula, com . ou -
                    if ' ' not in texto and texto == texto.lower() and re.search(r'[.\-]', texto):
                        continue
                    achados.setdefault(chave(texto), []).append(f'{os.path.relpath(caminho, RAIZ)}:{n}')
    return achados


def no_catalogo():
    """O que o .xcstrings tem hoje: {texto: tradução}."""
    try:
        with open(CATALOGO, encoding='utf-8') as f:
            strings = json.load(f)['strings']
    except (OSError, ValueError, KeyError):
        return {}
    return {k: v.get('localizations', {}).get('en', {}).get('stringUnit', {}).get('value') for k, v in strings.items()}


def main():
    if '--expressoes' in sys.argv:
        vistas = set()
        for pasta, _, arquivos in (item for raiz in FONTES for item in os.walk(raiz)):
            for nome in arquivos:
                if nome.endswith('.swift'):
                    for linha in open(os.path.join(pasta, nome), encoding='utf-8'):
                        for m in LITERAL.finditer(linha):
                            vistas.update(e.strip() for e in INTERP.findall(m.group(1)))
        print('\n'.join(sorted(vistas)))
        return 0
    achados = literais()
    faltam = [k for k in achados if k not in TRADUCOES and k not in IGNORAR]
    sobram = [k for k in TRADUCOES if k not in achados]
    vazias = [k for k, v in TRADUCOES.items() if not v.strip()]
    marcadores = [k for k, v in TRADUCOES.items() if sorted(re.findall(r'%(?:lld|@)', k)) != sorted(re.findall(r'%(?:lld|@)', v))]
    ok = True
    for k in faltam:
        ok = False
        print(f'SEM TRADUÇÃO: {k!r}  ({achados[k][0]})')
    for k in sobram:
        ok = False
        print(f'TRADUÇÃO SEM USO: {k!r}')
    for k in vazias + marcadores:
        ok = False
        print(f'TRADUÇÃO VAZIA OU MARCADOR DIFERENTE: {k!r}')
    if '--gerar' in sys.argv:
        strings = {}
        for k in sorted(TRADUCOES):
            strings[k] = {'localizations': {'en': {'stringUnit': {'state': 'translated', 'value': TRADUCOES[k]}}}}
        dados = {'sourceLanguage': 'pt-BR', 'strings': strings, 'version': '1.0'}
        with open(CATALOGO, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(dados, f, ensure_ascii=False, indent=2, sort_keys=True)
            f.write('\n')
        print(f'catálogo: {len(strings)} textos')
    antigo = no_catalogo()
    atrasados = [k for k in TRADUCOES if antigo.get(k) != TRADUCOES[k]] + [k for k in antigo if k not in TRADUCOES]
    if atrasados:
        ok = False
        print(f'CATÁLOGO ATRASADO: {len(atrasados)} textos (ex.: {atrasados[0]!r}). Rode com --gerar.')
    print('textos ok' if ok else 'textos com problema')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
