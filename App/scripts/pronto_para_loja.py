#!/usr/bin/env python3
"""O app está pronto para ir à Apple? (rodada 9, decisão 55)

Confere, no Windows ou no Mac, o que já fez app ser recusado ou envio voltar: contato em branco, ícone faltando, endereço de exemplo,
permissão sem texto, texto de teste na versão da loja. Sai com 1 enquanto faltar alguma coisa e diz o que é, em português simples.

    python App/scripts/pronto_para_loja.py

O que só dá para ver no site da Apple está em docs/loja/PASSO_A_PASSO.md.
"""
import json, pathlib, plistlib, re, struct, subprocess, sys

APP = pathlib.Path(__file__).resolve().parent.parent
RAIZ = APP.parent
falta, ok = [], []


def ver(certo, bom, ruim):
    (ok if certo else falta).append(bom if certo else ruim)


def ler(p):
    return (APP / p).read_text(encoding='utf-8')


# 1. Quem responde pelo app (política, ajuda e página de suporte)
info = json.loads(ler('Lumea/Resources/Legal/contato.json'))
ver(info['responsavel'].strip(), 'Nome de quem responde pelo app', 'Falta o nome de quem responde pelo app (contato.json, "responsavel"): tem de ser o mesmo da conta da Apple')
ver(re.fullmatch(r'[^@\s]+@[^@\s]+\.[^@\s]+', info['email'].strip()), 'E-mail de contato', 'Falta o e-mail de contato (contato.json, "email")')
ver(info['site'].startswith('https://'), 'Endereço público da política', 'Falta publicar a política e pôr o endereço em contato.json, "site"')
for idioma in ('pt', 'en'):
    t = ler(f'Lumea/Resources/Legal/politica-{idioma}.txt')
    soltas = set(re.findall(r'\{\{(\w+)\}\}', t)) - {'app', 'responsavel', 'email', 'data'}
    ver(not soltas and '[PREENCHER' not in t, f'Política de privacidade ({idioma})', f'A política ({idioma}) tem trecho sem preencher: {soltas}')

# 2. Nada provisório na versão da loja
fontes = {p: p.read_text(encoding='utf-8') for p in (APP / 'Lumea').rglob('*.swift')}
exemplo = [p.name for p, t in fontes.items() if re.search(r'https?://(www\.)?example\.', t)]
ver(not exemplo, 'Nenhum endereço de exemplo no app', f'Endereço de exemplo em {", ".join(exemplo)}')
release = ler('Config/Release.xcconfig')
ver(not re.search(r'\b(DEBUG|PERSONAL|LUMEA_DEMO)\b', re.sub(r'//.*', '', release)), 'Versão da loja sem ferramentas de teste',
    'Release.xcconfig liga alguma opção de teste')


def fora_do_teste(texto):
    """O código que entra na loja: sem os blocos #if DEBUG || PERSONAL e #if LUMEA_DEMO."""
    saida, pilha = [], []
    for linha in texto.splitlines():
        s = linha.strip()
        if s.startswith('#if'): pilha.append(not re.search(r'\b(DEBUG|PERSONAL|LUMEA_DEMO)\b', s) or '!' in s); continue
        if s.startswith('#else') and pilha: pilha[-1] = not pilha[-1]; continue
        if s.startswith('#endif') and pilha: pilha.pop(); continue
        if all(pilha): saida.append(linha)
    return '\n'.join(saida)


loja = {p.name: fora_do_teste(t) for p, t in fontes.items()}
vazou = sorted({n for n, t in loja.items() for nome in ('TestToolsView', 'fullPlanForTesting', 'testSubscription', 'usesTestStore', 'startOver()')
                if re.search(r'(?<!`)\b' + re.escape(nome), re.sub(r'//.*', '', t))})
ver(not vazou, 'Ferramentas de teste só na versão de teste', f'Ferramenta de teste fora do #if em {", ".join(vazou)}')

# 3. Ícone: 1024 × 1024, PNG, sem transparência
icone = APP / 'Lumea/Resources/Assets.xcassets/AppIcon.appiconset/icone.png'
if icone.exists():
    b = icone.read_bytes()[:33]
    w, h = struct.unpack('>II', b[16:24])
    ver((w, h) == (1024, 1024) and b[25] in (0, 2, 3), 'Ícone de 1024 × 1024 sem transparência', f'Ícone com {w} × {h} ou com transparência')
else:
    falta.append('Falta o ícone do app')

# 4. Permissões, privacidade e direitos
yml = ler('project.yml')
textos = json.loads(ler('Lumea/Resources/InfoPlist.xcstrings'))['strings']
for chave in sorted(set(re.findall(r'(NS\w+UsageDescription):', yml))):
    ver(chave in textos and 'en' in textos[chave]['localizations'], f'Texto da permissão {chave} em 2 idiomas', f'Falta o texto em inglês de {chave}')
ver('ITSAppUsesNonExemptEncryption: false' in yml, 'Declaração de criptografia', 'Falta ITSAppUsesNonExemptEncryption no project.yml')
priv = plistlib.loads((APP / 'Lumea/PrivacyInfo.xcprivacy').read_bytes())
ver(priv['NSPrivacyTracking'] is False and any('UserDefaults' in x['NSPrivacyAccessedAPIType'] for x in priv['NSPrivacyAccessedAPITypes']),
    'Manifesto de privacidade', 'Confira o PrivacyInfo.xcprivacy')
direitos = plistlib.loads((APP / 'Lumea/Lumea.entitlements').read_bytes())
ver('com.apple.developer.applesignin' in direitos and 'com.apple.developer.icloud-services' in direitos, 'Login com a Apple e iCloud ligados',
    'O arquivo de direitos perdeu o login com a Apple ou o iCloud')
ver('deleteAccount' in loja.get('AccountScreens.swift', ''), 'Apagar conta dentro do app', 'A tela de apagar conta sumiu (exigência 5.1.1(v))')

# 5. Assinatura: o que a tela de compra precisa dizer
compra = loja.get('Permissions.swift', '')
for trecho, nome in (('Renova sozinha até você cancelar', 'como renova'), ('Restaurar compras', 'restaurar compras'),
                     ('StoreConfig.termsURL', 'termos de uso'), ('PrivacyPolicyView', 'política de privacidade')):
    ver(trecho in compra, f'Tela de compra: {nome}', f'A tela de compra não mostra: {nome}')

# 6. O modelo que separa as fotos (gerado no Mac, fora do GitHub)
modelo = APP / 'Lumea/Resources/Classificador/SigLIPImagem.mlpackage'
ver(modelo.exists() or sys.platform != 'darwin', 'Modelo que separa as fotos' + ('' if modelo.exists() else ' (conferir no Mac)'),
    'Falta gerar o SigLIPImagem.mlpackage neste Mac (ferramentas/siglip/converter_coreml.py)')

# 7. Os outros verificadores
for nome in ('textos.py', 'botoes.py'):
    r = subprocess.run([sys.executable, '-X', 'utf8', str(APP / 'scripts' / nome)], capture_output=True, text=True, encoding='utf-8')
    ver(r.returncode == 0, nome, f'{nome} achou problema: rode python App/scripts/{nome}')

for x in ok: print('  certo  ', x)
for x in falta: print('  FALTA  ', x)
print(f'\n{len(ok)} itens certos, {len(falta)} faltando.')
sys.exit(1 if falta else 0)
