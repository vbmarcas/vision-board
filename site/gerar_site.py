"""Gera as páginas públicas que a App Store exige: política de privacidade e suporte, em português e inglês.

O texto da política é o mesmo que o app mostra (App/Lumea/Resources/Legal), para nunca haver duas versões. O nome de quem
responde, o e-mail e a data vêm de contato.json, na mesma pasta.

    python site/gerar_site.py              # gera em site/publico (falha se faltar nome ou e-mail)
    python site/gerar_site.py --rascunho   # gera em .tmp/site, com o que falta marcado, só para olhar

Não publica nada: o endereço e quem hospeda são decisão da Vanessa (docs/loja/PASSO_A_PASSO.md).
"""
import html, json, pathlib, sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
LEGAL = RAIZ / 'App/Lumea/Resources/Legal'
APP = 'Lumea'  # o mesmo de Core/Sources/LumeaCore/AppIdentity.swift
MESES = 'janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro'.split()
MONTHS = 'January February March April May June July August September October November December'.split()

ESTILO = '''
:root{--fundo:#F4F5F0;--tinta:#1F2A22;--apoio:#56625A;--verde:#3D5C45;--linha:#E1E5DD}
*{box-sizing:border-box}
body{margin:0;background:var(--fundo);color:var(--tinta);font:17px/1.6 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif}
main{max-width:680px;margin:0 auto;padding:56px 22px 80px}
h1{font:400 34px/1.2 Georgia,"Times New Roman",serif;margin:0 0 20px}
h2{font-size:18px;margin:34px 0 8px}
p,li{margin:0 0 10px}
ul{padding-left:20px;margin:0 0 10px}
a{color:var(--verde)}
nav{display:flex;flex-wrap:wrap;gap:8px 18px;font-size:15px;margin:0 0 34px;color:var(--apoio)}
footer{margin-top:48px;padding-top:16px;border-top:1px solid var(--linha);font-size:14px;color:var(--apoio)}
'''
SUPORTE = {
    'pt': ('Suporte', [
        ('Como coloco os murais na tela de bloqueio?', 'No app, abra Você e toque em Tela de bloqueio. O passo a passo cria o álbum {app} no Fotos e mostra onde escolher esse álbum no iPhone.'),
        ('Como uso as minhas fotos?', 'Em Você, toque em Suas fotos. Dá para trazer um álbum inteiro ou escolher uma a uma.'),
        ('Como troco de iPhone sem perder nada?', 'Crie sua conta em Você, Sua conta. No iPhone novo, toque em Já tenho conta na primeira tela.'),
        ('Como cancelo a assinatura?', 'Nos Ajustes do iPhone, toque no seu nome e em Assinaturas. Quem cobra é a Apple.'),
        ('Como apago minha conta e meus dados?', 'Em Você, Sua conta, toque em Apagar conta. Sem conta, basta desinstalar o app.'),
    ], 'Não achou o que procurava? Escreva para', 'Política de privacidade', 'Termos de uso'),
    'en': ('Support', [
        ('How do I put my boards on the Lock Screen?', 'In the app, open You and tap Lock Screen. The step-by-step creates the {app} album in Photos and shows where to pick it on your iPhone.'),
        ('How do I use my own photos?', 'In You, tap Your photos. You can bring a whole album or pick them one by one.'),
        ('How do I change iPhones without losing anything?', 'Create your account in You, Your account. On the new iPhone, tap I already have an account on the first screen.'),
        ('How do I cancel the subscription?', 'In iPhone Settings, tap your name and then Subscriptions. Apple handles the billing.'),
        ('How do I delete my account and data?', 'In You, Your account, tap Delete account. Without an account, just delete the app.'),
    ], "Didn't find what you need? Write to", 'Privacy Policy', 'Terms of Use'),
}
EULA = 'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/'


def pagina(idioma, titulo, corpo):
    lang = 'pt-BR' if idioma == 'pt' else 'en'
    s = SUPORTE[idioma]
    nomes = {'pt': ('suporte.html', 'privacidade.html', 'support.html', 'English'), 'en': ('support.html', 'privacy.html', 'suporte.html', 'Português')}[idioma]
    nav = f'<nav><strong>{APP}</strong><a href="{nomes[0]}">{s[0]}</a><a href="{nomes[1]}">{s[3]}</a><a href="{EULA}">{s[4]}</a><a href="{nomes[2]}">{nomes[3]}</a></nav>'
    return (f'<!doctype html>\n<html lang="{lang}">\n<head>\n<meta charset="utf-8">\n<meta name="viewport" content="width=device-width, initial-scale=1">\n'
            f'<title>{html.escape(titulo)}</title>\n<style>{ESTILO}</style>\n</head>\n<body>\n<main>\n{nav}\n{corpo}\n</main>\n</body>\n</html>\n')


def politica(idioma, info):
    a, m, d = (int(x) for x in info['atualizado'].split('-'))
    data = f'{d} de {MESES[m - 1]} de {a}' if idioma == 'pt' else f'{MONTHS[m - 1]} {d}, {a}'
    texto = (LEGAL / f'politica-{idioma}.txt').read_text(encoding='utf-8')
    for k, v in {'app': APP, 'responsavel': info['responsavel'], 'email': info['email'], 'data': data}.items():
        texto = texto.replace('{{%s}}' % k, v)
    saida, lista, titulo = [], False, APP
    for linha in (x.strip() for x in texto.splitlines()):
        if lista and not linha.startswith('- ') and linha:
            saida.append('</ul>'); lista = False
        t = html.escape(linha)
        if info['email']:
            t = t.replace(html.escape(info['email']), f'<a href="mailto:{info["email"]}">{html.escape(info["email"])}</a>')
        if linha.startswith('## '): saida.append(f'<h2>{t[3:]}</h2>')
        elif linha.startswith('# '): titulo = linha[2:]; saida.append(f'<h1>{t[2:]}</h1>')
        elif linha.startswith('- '):
            if not lista: saida.append('<ul>'); lista = True
            saida.append(f'<li>{t[2:]}</li>')
        elif linha: saida.append(f'<p>{t}</p>')
    if lista: saida.append('</ul>')
    return pagina(idioma, titulo, '\n'.join(saida))


def suporte(idioma, info):
    titulo, perguntas, chamada, *_ = SUPORTE[idioma]
    corpo = [f'<h1>{titulo}</h1>'] + [f'<h2>{p}</h2>\n<p>{r.format(app=APP)}</p>' for p, r in perguntas]
    corpo.append(f'<footer>{chamada} <a href="mailto:{info["email"]}">{html.escape(info["email"])}</a>.</footer>')
    return pagina(idioma, f'{APP} · {titulo}', '\n'.join(corpo))


def main():
    rascunho = '--rascunho' in sys.argv
    info = json.loads((LEGAL / 'contato.json').read_text(encoding='utf-8'))
    faltam = [k for k in ('responsavel', 'email') if not info[k].strip()]
    if faltam and not rascunho:
        sys.exit('Falta preencher em contato.json: ' + ', '.join(faltam))
    for k in faltam: info[k] = f'[{k}: a preencher]'
    pasta = RAIZ / ('.tmp/site' if rascunho else 'site/publico')
    pasta.mkdir(parents=True, exist_ok=True)
    paginas = {'privacidade.html': politica('pt', info), 'privacy.html': politica('en', info),
               'suporte.html': suporte('pt', info), 'support.html': suporte('en', info), 'index.html': suporte('pt', info)}
    for nome, texto in paginas.items():
        (pasta / nome).write_text(texto, encoding='utf-8', newline='\n')
    print(f'{len(paginas)} páginas em {pasta}')


if __name__ == '__main__':
    main()
