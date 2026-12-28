"""Confere os tipos do app no Windows, sem Mac (rodada 9).

O app só compila no Mac, mas quase todo erro de compilação é de tipo: nome trocado, argumento que falta, opcional sem abrir. Aqui o
compilador do Swift confere tudo contra módulos de mentira com as assinaturas da Apple que o app usa (`modulos/`).

    python ferramentas/tipos/conferir.py            # app e widget, como no iPhone dela (Personal)
    python ferramentas/tipos/conferir.py release    # como na loja
    python ferramentas/tipos/conferir.py testes     # os testes que rodam no Mac

Passar aqui não prova que compila no Mac: as assinaturas foram escritas à mão. Falhar aqui é erro de verdade ou falta de uma
assinatura em `modulos/`. O LumeaCore precisa estar compilado (rode os testes do Core antes).
"""
import glob, json, os, pathlib, re, shutil, subprocess, sys, time

RAIZ = pathlib.Path(__file__).resolve().parents[2]
AQUI = pathlib.Path(__file__).resolve().parent
SAIDA = RAIZ / '.tmp' / 'tipos'
# Na ordem: cada um só importa os de antes.
MODULOS = ['Extras', 'UIKit', 'UniformTypeIdentifiers', 'ImageIO', 'CoreML', 'Vision', 'UserNotifications', 'CloudKit', 'SwiftUI', 'Photos',
           'PhotosUI', 'AuthenticationServices', 'StoreKit', 'WidgetKit', 'SwiftData', 'AppIntents', 'StoreKitTest']


def ambiente():
    arquivo = SAIDA / 'ambiente.json'
    if not arquivo.exists():
        SAIDA.mkdir(parents=True, exist_ok=True)
        subprocess.run(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', str(AQUI / 'ambiente.ps1'), str(arquivo)], check=True)
    env = json.loads(arquivo.read_text(encoding='utf-8-sig'))
    env['TMP'] = env['TEMP'] = str(RAIZ / '.tmp')
    return env


def swiftc(*args):
    r = subprocess.run([shutil.which('swiftc', path=ENV.get('Path') or ENV.get('PATH')), *map(str, args)], capture_output=True, text=True,
                       encoding='utf-8', errors='replace', cwd=RAIZ, env=ENV)
    return r.returncode, r.stdout + r.stderr


def core():
    achados = sorted(glob.glob(str(RAIZ / '.tmp/build-*/out/Products/*/LumeaCore.swiftmodule')), key=os.path.getmtime)
    if not achados:
        sys.exit('LumeaCore não compilado: rode os testes do Core antes.')
    return pathlib.Path(achados[-1]).parent


def modulos():
    pasta = SAIDA / 'modulos'
    pasta.mkdir(parents=True, exist_ok=True)
    refazer = False
    for nome in MODULOS:
        fonte, alvo = AQUI / 'modulos' / f'{nome}.swift', pasta / f'{nome}.swiftmodule'
        if not refazer and alvo.exists() and alvo.stat().st_mtime > fonte.stat().st_mtime:
            continue
        refazer = True
        t = time.time()
        cod, txt = swiftc('-emit-module', '-module-name', nome, '-parse-as-library', '-swift-version', '5', '-suppress-warnings',
                          '-I', pasta, '-emit-module-path', alvo, fonte)
        if cod:
            print(txt)
            sys.exit(f'módulo de mentira {nome} não compilou')
        print(f'  {nome}: {time.time() - t:.0f} s', flush=True)
    return pasta


def fontes(alvo):
    """Cópias dos .swift com os poucos trechos que só o Xcode entende trocados."""
    pasta = SAIDA / alvo
    shutil.rmtree(pasta, ignore_errors=True)
    lista = []
    dirs = {'widget': ['LumeaWidget', 'Lumea/Shared'], 'testes': ['Lumea', 'LumeaTests']}.get(alvo, ['Lumea'])
    extras = ['Theme', 'Collage', 'DemoPicture', 'Components'] if alvo == 'widget' else []
    arquivos = [p for d in dirs for p in sorted((RAIZ / 'App' / d).rglob('*.swift'))]
    if alvo == 'widget':
        arquivos += [RAIZ / f'App/Lumea/Design/{n}.swift' for n in extras] + [RAIZ / 'App/Lumea/App/Formats.swift']
    for p in arquivos:
        s = p.read_text(encoding='utf-8')
        s = s.replace('@Model\nfinal class StoredSnapshot {', 'final class StoredSnapshot: PersistentModel {')
        s = s.replace('@Model\r\nfinal class StoredSnapshot {', 'final class StoredSnapshot: PersistentModel {')
        s = s.replace('#selector(UIResponder.resignFirstResponder)', 'Selector("")')
        s = s.replace('NSPredicate(format:', 'NSPredicate(texto:')
        s = re.sub(r'@testable import Lumea\b', '', s)
        d = pasta / p.relative_to(RAIZ / 'App')
        d.parent.mkdir(parents=True, exist_ok=True)
        d.write_text(s, encoding='utf-8', newline='\n')
        lista.append(d)
    if alvo == 'testes':
        lista.append(AQUI / 'modulos/_testes.swift')
    return lista


def conferir(alvo, defs):
    lista = pasta_lista = SAIDA / f'{alvo}.txt'
    arquivos = fontes(alvo)
    pasta_lista.write_text('\n'.join(f'"{a.as_posix()}"' for a in arquivos), encoding='utf-8')
    t = time.time()
    cod, txt = swiftc('-typecheck', '-wmo', '-module-name', 'LumeaWidget' if alvo == 'widget' else 'Lumea', '-swift-version', '5',
                      *sum((['-D', d] for d in defs), []), '-I', MODS, '-I', CORE,
                      '-Xfrontend', '-import-module', '-Xfrontend', 'Extras', f'@{lista}')
    erros = []
    for linha in txt.splitlines():
        m = re.match(r'(.*?\.swift):(\d+):(\d+): error: (.*)', linha.strip())
        if m:
            erros.append((os.path.relpath(m[1], SAIDA / alvo).replace('\\', '/'), int(m[2]), m[4]))
    erros = sorted(set(erros))
    for a, n, e in erros:
        print(f'{a}:{n}: {e}')
    if cod and not erros:
        print(txt[-3000:])
    print(f'{alvo} ({" ".join(defs)}): {len(arquivos)} arquivos, {len(erros)} erros, {time.time() - t:.0f} s', flush=True)
    return cod != 0


if __name__ == '__main__':
    ENV = ambiente()
    MODS, CORE = modulos(), core()
    modo = sys.argv[1] if len(sys.argv) > 1 else 'personal'
    ruim = False
    if modo == 'testes':
        ruim |= conferir('testes', ['DEBUG', 'LUMEA_DEMO'])
    else:
        defs = {'release': ['RELEASE'], 'debug': ['DEBUG', 'LUMEA_DEMO']}.get(modo, ['PERSONAL', 'LUMEA_DEMO'])
        ruim |= conferir('app', defs)
        ruim |= conferir('widget', defs)
    sys.exit(1 if ruim else 0)
