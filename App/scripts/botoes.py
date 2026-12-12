"""Procura botões sem ação no app (auditor-1, achado 4): um toque que não faz nada.

Acusa um bloco vazio `{}` ligado a um botão: `Button(...) {}`, `TextLink(...) {}`, `WideButton(...) {}`,
`action: {}`, `.onTapGesture {}` e parecidos. Roda no Windows (`python App/scripts/botoes.py`) e no Mac do
GitHub, antes de montar o app. Sai com 1 se achar algum.
Exceção: a linha com o comentário `// botoes.py:` e o motivo (só para telas de demonstração das fotos).
"""
import pathlib
import re
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
PASTAS = ['Lumea', 'LumeaWidget']
BOTOES = r'(?:Button|TextLink|WideButton|GlassCircleButton|IconButton|Menu)'
PADROES = [
    # Button(...) {}  /  TextLink(title: "...") { }
    re.compile(BOTOES + r'\((?:[^()]|\([^()]*\))*\)\s*\{\s*\}'),
    # action: {}  /  onClose: { }  /  onTap: {}
    re.compile(r'\b(?:action|on[A-Z]\w*)\s*:\s*\{\s*\}'),
    # .onTapGesture {}
    re.compile(r'\.onTapGesture(?:\([^()]*\))?\s*\{\s*\}'),
]


def procurar(texto):
    achados = []
    for padrao in PADROES:
        for m in padrao.finditer(texto):
            linha = texto.count('\n', 0, m.start()) + 1
            if '// botoes.py:' in texto.splitlines()[linha - 1]:
                continue
            achados.append((linha, ' '.join(m.group(0).split())))
    return sorted(set(achados))


def main():
    total = 0
    for pasta in PASTAS:
        for arquivo in sorted((RAIZ / pasta).rglob('*.swift')):
            for linha, trecho in procurar(arquivo.read_text(encoding='utf-8')):
                print(f'BOTÃO SEM AÇÃO: {arquivo.relative_to(RAIZ)}:{linha}: {trecho}')
                total += 1
    if total:
        print(f'{total} botão(ões) sem ação')
        sys.exit(1)
    print('botões ok')


if __name__ == '__main__':
    main()
