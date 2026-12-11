#!/usr/bin/env python3
"""Copia conteudo/biblioteca/*.json para dentro do LumeaCore (Sources/LumeaCore/BibliotecaGerada.swift).

Rode depois de mudar a biblioteca:  python Core/scripts/gerar_biblioteca.py
O teste LibraryFilesTests.testCopiaNoAppEstaIgualAosArquivos falha se a cópia estiver velha.
Só entram os arquivos que o app usa (as 10 áreas, lugares e afirmações); sonhos_teste.json fica de fora.
"""
import json, os, sys

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
PASTA = os.path.join(RAIZ, 'conteudo', 'biblioteca')
SAIDA = os.path.join(RAIZ, 'Core', 'Sources', 'LumeaCore', 'BibliotecaGerada.swift')
FORA = {'sonhos_teste'}
DELIM = '###'


def main():
    nomes = sorted(n[:-5] for n in os.listdir(PASTA) if n.endswith('.json') and n[:-5] not in FORA)
    partes = []
    for nome in nomes:
        with open(os.path.join(PASTA, nome + '.json'), encoding='utf-8') as f:
            dados = json.load(f)
        texto = json.dumps(dados, ensure_ascii=False, separators=(',', ':'))
        if '"' + DELIM in texto:
            sys.exit(f'{nome}.json tem a sequência {DELIM!r}: troque o delimitador do script')
        partes.append(f'        "{nome}": {DELIM}"{texto}"{DELIM},')
    swift = (
        '// Gerado por Core/scripts/gerar_biblioteca.py a partir de conteudo/biblioteca/*.json. Não edite à mão.\n'
        '// O texto é do Redator; o teste LibraryFilesTests confere que esta cópia está igual aos arquivos.\n\n'
        'enum BibliotecaGerada {\n'
        '    static let arquivos: [String: String] = [\n'
        + '\n'.join(partes) + '\n'
        '    ]\n'
        '}\n'
    )
    with open(SAIDA, 'w', encoding='utf-8', newline='\n') as f:
        f.write(swift)
    print(f'{len(nomes)} arquivos: {", ".join(nomes)}')


if __name__ == '__main__':
    main()
