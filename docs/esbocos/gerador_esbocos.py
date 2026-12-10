import os, sys, json
P = os.path.join(sys.argv[1], 'project')

# ---------- tokens (decisões 23 e 24) ----------
bg, ink, mut, acc, blue, line, card = '#F4F5F0', '#1F2A22', '#56625A', '#3D5C45', '#4F6F86', '#E1E5DD', '#FFFFFF'
soft = 'rgba(61,92,69,.10)'
SANS = "'Montserrat', system-ui, sans-serif"
SERIF = "'Playfair Display', Georgia, serif"
GLASS = 'background: rgba(255,255,255,.66); backdrop-filter: blur(18px); -webkit-backdrop-filter: blur(18px); border: 1px solid rgba(255,255,255,.85); box-shadow: 0 8px 24px rgba(31,42,34,.10)'

IC = {
 'sun': '<circle cx="12" cy="12" r="3.6"/><path d="M12 4v1.6M12 18.4V20M4 12h1.6M18.4 12H20M6.3 6.3l1.1 1.1M16.6 16.6l1.1 1.1M6.3 17.7l1.1-1.1M16.6 7.4l1.1-1.1"/>',
 'target': '<circle cx="12" cy="12" r="7.5"/><circle cx="12" cy="12" r="3.5"/>',
 'grid': '<rect x="4.5" y="4.5" width="6" height="6" rx="1.2"/><rect x="13.5" y="4.5" width="6" height="6" rx="1.2"/><rect x="4.5" y="13.5" width="6" height="6" rx="1.2"/><rect x="13.5" y="13.5" width="6" height="6" rx="1.2"/>',
 'wave': '<path d="M5 12h1.5M8.5 9v6M12 6v12M15.5 9v6M19 12h-1.5"/>',
 'user': '<circle cx="12" cy="9" r="3.2"/><path d="M5.5 19.5c1.4-3 3.7-4.5 6.5-4.5s5.1 1.5 6.5 4.5"/>',
 'play': '<path d="M9.5 7.5l7 4.5-7 4.5z"/>',
 'pause': '<path d="M9 7v10M15 7v10"/>',
 'plus': '<path d="M12 6v12M6 12h12"/>',
 'check': '<path d="M6 12.5l4 4 8-9"/>',
 'chev': '<path d="M10 7l5 5-5 5"/>',
 'back': '<path d="M14 7l-5 5 5 5"/>',
 'drag': '<path d="M7 9h10M7 12h10M7 15h10"/>',
 'lock': '<rect x="6.5" y="11" width="11" height="8" rx="2"/><path d="M9 11V8.5a3 3 0 016 0V11"/>',
 'down': '<path d="M12 5v10M8 11l4 4 4-4M6 19h12"/>',
 'share': '<path d="M12 15V5M8.5 8.5L12 5l3.5 3.5M7 12H6v7h12v-7h-1"/>',
 'pin': '<path d="M9 4.5h6l-1 5 3 3H7l3-3zM12 12.5V19.5"/>',
 'edit': '<path d="M5 19l1-4 9.5-9.5 3 3L9 18z"/>',
 'mic': '<rect x="9.5" y="4.5" width="5" height="9" rx="2.5"/><path d="M7 11.5a5 5 0 0010 0M12 16.5v3"/>',
 'bell': '<path d="M7 16V11a5 5 0 0110 0v5l1.5 2h-13z"/><path d="M10.5 20.5h3"/>',
 'spark': '<path d="M12 4l1.6 4.8L18.5 10l-4.9 1.4L12 16l-1.6-4.6L5.5 10l4.9-1.2z"/>',
 'close': '<path d="M7 7l10 10M17 7L7 17"/>',
 'refresh': '<path d="M18 9a6.5 6.5 0 10.5 5"/><path d="M18.5 4.5V9H14"/>',
 'cloud': '<path d="M7.5 17.5h9a3.5 3.5 0 00.3-7A5 5 0 007 11a3.3 3.3 0 00.5 6.5z"/>',
 'shield': '<path d="M12 4l6 2.5v5c0 4-2.6 6.6-6 8-3.4-1.4-6-4-6-8v-5z"/>',
 'star': '<path d="M12 5l2.1 4.3 4.7.7-3.4 3.3.8 4.7L12 15.8 7.8 18l.8-4.7L5.2 10l4.7-.7z"/>',
}
def ic(n, c=ink, s=22, w=1.5, fill='none'):
    return f'<svg aria-hidden="true" width="{s}" height="{s}" viewBox="0 0 24 24" fill="{fill}" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round">{IC[n]}</svg>'

PH = {
 'forest': 'linear-gradient(165deg,#3F4B38 0%,#6F7D5C 55%,#B9B593 100%)',
 'mist': 'linear-gradient(170deg,#C7D5DC 0%,#8EA6B4 100%)',
 'sand': 'linear-gradient(175deg,#F1D3B3 0%,#E0AE84 45%,#B7754E 100%)',
 'olive': 'linear-gradient(170deg,#C9C6A8 0%,#8F8F6A 100%)',
 'lake': 'linear-gradient(180deg,#6F8C9E 0%,#A3B8BB 40%,#6E8A76 60%,#2F4A3B 100%)',
 'sea': 'linear-gradient(180deg,#E7C7A6 0%,#F2DCC3 42%,#D4C2AE 57%,#8E9CA2 59%,#5D717C 100%)',
 'linen': 'radial-gradient(circle at 30% 25%,#FFF7EA 0%,#E6D7C2 55%,#C7B39A 100%)',
 'stone': 'linear-gradient(160deg,#D9D6D0 0%,#AFA9A0 100%)',
 'sage': 'linear-gradient(170deg,#DCE3D2 0%,#A9B89A 100%)',
 'rose': 'linear-gradient(170deg,#F2DCD3 0%,#D7A99A 100%)',
 'sky': 'linear-gradient(180deg,#BFD3E2 0%,#E9EEF0 100%)',
 'dawn': 'linear-gradient(180deg,#F3D9C4 0%,#E7C0B2 40%,#9FB3BE 100%)',
}
def slot(k, style):
    return f'<div data-picture-slot style="{style}; background: {PH[k]}"></div>'

def status(c=ink):
    return f'<div style="position: absolute; left: 30px; right: 26px; top: 16px; display: flex; justify-content: space-between; font-size: 15px; font-weight: 600; color: {c}; z-index: 5"><span>9:41</span><span style="display: flex; gap: 5px; align-items: center"><span style="width: 18px; height: 10px; border-radius: 2px; background: {c}; opacity: .85"></span></span></div>'

def tabbar(active):
    items = [('sun', 'Hoje'), ('target', 'Metas'), ('grid', 'Murais'), ('wave', 'Ouvir'), ('user', 'Você')]
    t = ''.join(f'<a href="#" style="flex: 1; min-height: 50px; border-radius: 25px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 2px; text-decoration: none; color: {acc if l == active else ink}; font-size: 10.5px; font-weight: {600 if l == active else 400}; {"background: rgba(61,92,69,.12)" if l == active else ""}">{ic(i, acc if l == active else ink, 21)}<span>{l}</span></a>' for i, l in items)
    return f'<nav style="position: absolute; left: 14px; right: 14px; bottom: 22px; height: 64px; border-radius: 32px; {GLASS}; display: flex; align-items: center; padding: 0 7px; gap: 0; z-index: 6">{t}</nav>'

def phone(inner, pbg=bg, dark=False):
    return f'<div style="width: 390px; height: 844px; flex-shrink: 0; border-radius: 50px; overflow: hidden; background: {pbg}; box-shadow: 0 40px 80px rgba(20,16,12,.20), 0 0 0 1px rgba(0,0,0,.06); position: relative; font-family: {SANS}; color: {ink}">{status("#FFFFFF" if dark else ink)}{inner}</div>'

def btn(label, primary=True, icon=None, extra=''):
    st = f'background: {acc}; color: #FFFFFF; border: none' if primary else f'background: transparent; color: {acc}; border: 1.5px solid {acc}'
    i = ic(icon, '#FFFFFF' if primary else acc, 19, 1.5, '#FFFFFF' if (primary and icon == 'play') else 'none') if icon else ''
    return f'<button style="height: 54px; border-radius: 16px; {st}; font-family: {SANS}; font-size: 14.5px; font-weight: 600; letter-spacing: .06em; display: flex; align-items: center; justify-content: center; gap: 10px; cursor: pointer; width: 100%; {extra}">{i}<span>{label}</span></button>'

def textbtn(label, c=mut):
    return f'<button style="height: 44px; border: none; background: transparent; color: {c}; font-family: {SANS}; font-size: 14px; font-weight: 500; cursor: pointer; width: 100%">{label}</button>'

def sec(title, sub=None):
    s = f'<span style="font-size: 14px; font-weight: 300; color: {mut}">{sub}</span>' if sub else ''
    return f'<div style="display: flex; flex-direction: column; gap: 2px"><span style="font-size: 13.5px; font-weight: 600; letter-spacing: .1em; color: {ink}">{title}</span>{s}</div>'

def progress(p, h=6, c=acc):
    return f'<div style="height: {h}px; border-radius: {h}px; background: #DCE2D8; overflow: hidden"><div style="width: {p}%; height: 100%; background: {c}; border-radius: {h}px"></div></div>'

def checkrow(t, s, done, last=False, right=''):
    mark = (f'<span style="width: 26px; height: 26px; flex-shrink: 0; border-radius: 13px; background: {acc}; display: flex; align-items: center; justify-content: center">{ic("check", "#FFFFFF", 15, 2.4)}</span>' if done
            else f'<span style="width: 26px; height: 26px; flex-shrink: 0; box-sizing: border-box; border-radius: 13px; border: 1.5px solid #B9C2B6"></span>')
    b = '' if last else f'border-bottom: 1px solid {line};'
    return f'<div style="display: flex; align-items: center; gap: 14px; min-height: 56px; {b}">{mark}<span style="display: flex; flex-direction: column; gap: 1px; flex: 1; min-width: 0"><span style="font-size: 15px; font-weight: 500; {"color: " + mut + "; text-decoration: line-through" if done else ""}">{t}</span><span style="font-size: 12.5px; color: {mut}">{s}</span></span>{right}</div>'

def collage(n, keys, style, gap=4, aff=None, r=14):
    if n == 4:
        cols, cells = '1fr 1fr', [(1, 1)] * 4
    elif n == 6:
        cols, cells = '1fr 1fr 1fr', [(2, 2), (1, 1), (1, 1), (1, 1), (1, 1), (1, 1)]
        cols = '1fr 1fr 1fr'
    else:
        cols, cells = '1fr 1fr 1fr', [(1, 1)] * 9
    items = ''
    for i, (cs, rs) in enumerate(cells):
        items += slot(keys[i % len(keys)], f'grid-column: span {cs}; grid-row: span {rs}; border-radius: 6px; min-height: 0')
    a = ''
    if aff:
        a = f'<div style="position: absolute; left: 50%; top: 50%; transform: translate(-50%,-50%); width: 76%; padding: 14px 16px; border-radius: 12px; background: rgba(244,245,240,.9); text-align: center; font-family: {SERIF}; font-style: italic; font-size: 17px; line-height: 1.3; color: {ink}">{aff}</div>'
    rows = 'repeat(3, 1fr)' if n == 6 else ('1fr 1fr' if n == 4 else 'repeat(3, 1fr)')
    return f'<div style="position: relative; {style}; border-radius: {r}px; overflow: hidden; background: {card}; padding: {gap}px; box-sizing: border-box"><div style="display: grid; grid-template-columns: {cols}; grid-template-rows: {rows}; gap: {gap}px; height: 100%">{items}</div>{a}</div>'

def chip(t, on=False):
    st = f'background: {acc}; color: #FFFFFF; border: 1.5px solid {acc}' if on else f'background: {card}; color: {ink}; border: 1.5px solid {line}'
    return f'<span style="display: inline-flex; align-items: center; gap: 6px; padding: 10px 14px; border-radius: 22px; font-size: 13.5px; font-weight: 500; {st}">{ic("check", "#FFFFFF", 14, 2.4) if on else ""}{t}</span>'

def steps(k, n=9):
    return f'<div style="position: absolute; left: 26px; right: 26px; top: 58px; display: flex; gap: 5px">' + ''.join(f'<span style="flex: 1; height: 3px; border-radius: 2px; background: {acc if i < k else "#D3D9CF"}"></span>' for i in range(n)) + '</div>'

def title(t, sub=None, top=92):
    s = f'<p style="margin: 0; font-size: 15px; line-height: 1.5; color: {mut}">{sub}</p>' if sub else ''
    return f'<div style="position: absolute; left: 26px; right: 26px; top: {top}px; display: flex; flex-direction: column; gap: 10px"><h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 31px; line-height: 1.15">{t}</h2>{s}</div>'

def bottom(inner, b=34):
    return f'<div style="position: absolute; left: 22px; right: 22px; bottom: {b}px; display: flex; flex-direction: column; gap: 6px">{inner}</div>'

# ======================================================================
# ONBOARDING
# ======================================================================
ob1 = phone(f'''{slot("dawn", "position: absolute; inset: 0")}
<div style="position: absolute; inset: 0; background: linear-gradient(180deg, rgba(244,245,240,0) 35%, rgba(244,245,240,.92) 62%, {bg} 74%)"></div>
<div style="position: absolute; left: 28px; right: 28px; top: 470px; display: flex; flex-direction: column; align-items: center; gap: 14px; text-align: center">
<span style="font-size: 12px; font-weight: 600; letter-spacing: .3em; color: {acc}">LUMEA</span>
<h1 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 34px; line-height: 1.15">Atinja seus objetivos e seus sonhos</h1>
<p style="margin: 0; font-size: 15px; line-height: 1.5; color: {mut}">Seu plano cria um vision board novo todo dia.</p></div>
{bottom(btn("COMEÇAR") + textbtn("Já uso o Lumea: restaurar"))}''')

areas = [('Saúde e corpo', True), ('Finanças', True), ('Carreira', False), ('Amor', False), ('Família', False), ('Espiritualidade', True), ('Casa', False), ('Viagens', False), ('Desenvolvimento pessoal', False), ('Lazer', False)]
ob2 = phone(f'''{steps(1)}{title("O que você quer transformar este ano?", "Escolha até 3 áreas. Dá para mudar depois.")}
<div style="position: absolute; left: 22px; right: 22px; top: 250px; display: flex; flex-wrap: wrap; gap: 10px">{"".join(chip(a, on) for a, on in areas)}</div>
{bottom(btn("CONTINUAR"))}''')

ob3 = phone(f'''{steps(2)}{title("Como é o seu sonho em Finanças?", "Escreva do seu jeito. Uma frase basta.")}
<div style="position: absolute; left: 22px; right: 22px; top: 240px; display: flex; flex-direction: column; gap: 16px">
<div style="min-height: 120px; border-radius: 16px; background: {card}; border: 1.5px solid {acc}; padding: 16px; box-sizing: border-box; font-size: 16px; line-height: 1.5">Viajar para o Japão em outubro de 2027, com a viagem já paga.<span style="display: inline-block; width: 2px; height: 18px; background: {acc}; vertical-align: -3px; margin-left: 2px"></span></div>
<span style="font-size: 12.5px; font-weight: 600; letter-spacing: .1em; color: {mut}">IDEIAS PARA TOCAR</span>
<div style="display: flex; flex-wrap: wrap; gap: 8px">{chip("Juntar minha reserva")}{chip("Quitar dívidas")}{chip("Viagem dos sonhos")}{chip("Primeiro imóvel")}</div>
</div>
{bottom(btn("CONTINUAR") + textbtn("Pular esta área"))}''')

ob4 = phone(f'''{steps(4)}{title("Seu plano está pronto", "Montamos a partir do que você escreveu. Mude o que quiser.")}
<div style="position: absolute; left: 18px; right: 18px; top: 228px; display: flex; flex-direction: column; gap: 12px">
<div style="border-radius: 18px; background: {card}; padding: 16px 16px 6px; box-shadow: 0 1px 0 {line}">
<div style="display: flex; justify-content: space-between; align-items: baseline"><span style="font-size: 12px; font-weight: 600; letter-spacing: .1em; color: {acc}">FINANÇAS · META</span><span style="font-size: 12px; color: {mut}">até out/2027</span></div>
<p style="margin: 6px 0 4px; font-family: {SERIF}; font-size: 21px; line-height: 1.25">Viajar para o Japão, com a viagem já paga</p>
<span style="font-size: 12px; font-weight: 600; letter-spacing: .1em; color: {mut}; display: block; margin-top: 10px">DE VEZ EM QUANDO</span>
{checkrow("Tirar o passaporte", "até março", False)}
{checkrow("Pesquisar passagens", "até maio", False)}
<span style="font-size: 12px; font-weight: 600; letter-spacing: .1em; color: {mut}; display: block; margin-top: 12px">TODO MÊS</span>
{checkrow("Guardar R$ 500", "R$ 0 de R$ 9.000", False, True)}
</div>
<div style="display: flex; align-items: center; gap: 8px; color: {acc}; font-size: 14px; font-weight: 600; padding: 4px 4px">{ic("plus", acc, 18)}<span>Adicionar ação</span></div>
</div>
{bottom(f'<p style="margin: 0 4px 6px; font-size: 11.5px; line-height: 1.45; color: {mut}; text-align: center">O texto das suas metas vai para a nossa IA para montar o plano. Fotos e dados ficam no seu iPhone e no seu iCloud.</p>' + btn("ESTÁ ÓTIMO"))}''')

ob5 = phone(f'''{steps(6)}{title("Escolha seu primeiro mural", "Os outros ficam guardados e entram na troca do dia.")}
<div style="position: absolute; left: 18px; right: 18px; top: 262px; display: flex; flex-direction: column; gap: 12px">
<div style="position: relative">{collage(6, ["sea", "sand", "sage", "forest", "linen", "mist"], "height: 286px", 4, "Eu realizo meus planos com calma e alegria.")}
<span style="position: absolute; top: 12px; right: 12px; width: 30px; height: 30px; border-radius: 15px; background: {acc}; display: flex; align-items: center; justify-content: center; box-shadow: 0 0 0 3px #FFFFFF">{ic("check", "#FFFFFF", 16, 2.4)}</span></div>
<div style="display: flex; gap: 10px">{collage(4, ["olive", "rose", "sky", "stone"], "flex: 1; height: 136px; opacity: .9", 3, None, 12)}{collage(9, ["lake", "dawn", "sage", "sand", "mist", "forest", "linen", "rose", "olive"], "flex: 1; height: 136px; opacity: .9", 3, None, 12)}</div>
</div>
{bottom(btn("USAR ESTE MURAL"))}''')

ob6 = phone(f'''{slot("lake", "position: absolute; inset: 0")}
<div style="position: absolute; inset: 0; background: linear-gradient(180deg, rgba(20,30,24,.10) 0%, rgba(20,30,24,.55) 100%)"></div>
{steps(7)}
<div style="position: absolute; left: 30px; right: 30px; top: 200px; display: flex; flex-direction: column; align-items: center; gap: 18px; text-align: center; color: #FFFFFF">
<span style="font-size: 12px; font-weight: 600; letter-spacing: .2em; opacity: .9">SUA PRIMEIRA AFIRMAÇÃO</span>
<p style="margin: 0; font-family: {SERIF}; font-style: italic; font-size: 33px; line-height: 1.22">Cada passo que eu dou me aproxima do Japão.</p></div>
{bottom(btn("OUVIR VISUALIZAÇÃO · 3 MIN", True, "play") + textbtn("Ouvir depois", "#FFFFFF"))}''', dark=True)

def lockmock(h=300):
    return f'''<div style="position: relative; width: 190px; height: {h}px; border-radius: 30px; overflow: hidden; box-shadow: 0 14px 34px rgba(31,42,34,.22), 0 0 0 5px #FFFFFF">{collage(6, ["sea", "sand", "sage", "forest", "linen", "mist"], "position: absolute; inset: 0", 2, None, 0)}
<div style="position: absolute; left: 0; right: 0; top: 28px; text-align: center; color: #FFFFFF; text-shadow: 0 1px 10px rgba(0,0,0,.3)"><div style="font-size: 10px; font-weight: 500">quinta, 11 de dezembro</div><div style="font-size: 46px; font-weight: 300; line-height: 1.05">7:42</div></div></div>'''

ob7 = phone(f'''{steps(8)}
<div style="position: absolute; left: 0; right: 0; top: 110px; display: flex; justify-content: center">{lockmock()}</div>
<div style="position: absolute; left: 28px; right: 28px; top: 452px; display: flex; flex-direction: column; gap: 12px; text-align: center">
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 29px; line-height: 1.18">Seu mural na tela de bloqueio</h2>
<p style="margin: 0; font-size: 15px; line-height: 1.5; color: {mut}">Para trocar a imagem sozinha, guardamos seus murais em um álbum só do Lumea.</p></div>
{bottom(btn("CONTINUAR") + textbtn("Agora não"))}''')

times = ''.join(f'<div style="display: flex; align-items: center; justify-content: space-between; min-height: 58px; padding: 0 16px; {"border-bottom: 1px solid " + line if i == 0 else ""}"><span style="display: flex; flex-direction: column"><span style="font-size: 15px; font-weight: 500">{a}</span><span style="font-size: 12.5px; color: {mut}">{b}</span></span><span style="padding: 7px 12px; border-radius: 10px; background: {soft}; font-size: 15px; font-weight: 600; color: {acc}">{c}</span></div>' for i, (a, b, c) in enumerate([('Manhã', 'Mural novo + visualização', '7:30'), ('Noite', 'Desligado', '—')]))
ob8 = phone(f'''{steps(8)}
<div style="position: absolute; left: 28px; right: 28px; top: 120px; display: flex; flex-direction: column; align-items: center; gap: 14px; text-align: center">
<span style="width: 64px; height: 64px; border-radius: 32px; background: {soft}; display: flex; align-items: center; justify-content: center">{ic("bell", acc, 30)}</span>
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 29px; line-height: 1.18">Seu mural novo, na hora que você escolher</h2>
<p style="margin: 0; font-size: 15px; line-height: 1.5; color: {mut}">Um lembrete por dia com o mural, o seu passo de hoje e a visualização.</p></div>
<div style="position: absolute; left: 22px; right: 22px; top: 410px; border-radius: 18px; background: {card}">{times}</div>
{bottom(btn("CONTINUAR") + textbtn("Agora não"))}''')

def plan(t, p, s, on=False, tag=None):
    bd = f'border: 2px solid {acc}' if on else f'border: 1.5px solid {line}'
    tg = f'<span style="position: absolute; top: -11px; right: 14px; padding: 4px 10px; border-radius: 10px; background: {acc}; color: #FFFFFF; font-size: 11px; font-weight: 600; letter-spacing: .06em">{tag}</span>' if tag else ''
    dot = f'<span style="width: 22px; height: 22px; border-radius: 11px; flex-shrink: 0; box-sizing: border-box; {"background: " + acc + "; border: 6px solid #DDE6DC" if on else "border: 1.5px solid #B9C2B6"}"></span>'
    return f'<div style="position: relative; display: flex; align-items: center; gap: 14px; padding: 16px; border-radius: 16px; background: {card}; {bd}">{tg}{dot}<span style="display: flex; flex-direction: column; gap: 2px; flex: 1"><span style="font-size: 15.5px; font-weight: 600">{t}</span><span style="font-size: 12.5px; color: {mut}">{s}</span></span><span style="font-size: 15px; font-weight: 600">{p}</span></div>'
tl = ''.join(f'<div style="display: flex; gap: 12px; align-items: flex-start"><span style="width: 26px; height: 26px; border-radius: 13px; flex-shrink: 0; background: {soft}; display: flex; align-items: center; justify-content: center">{ic(i, acc, 15)}</span><span style="display: flex; flex-direction: column; gap: 1px"><span style="font-size: 14px; font-weight: 600">{a}</span><span style="font-size: 12.5px; color: {mut}">{b}</span></span></div>' for i, a, b in [('spark', 'Hoje', 'Tudo liberado'), ('bell', 'Dia 5', 'Lembramos que o teste acaba'), ('star', 'Dia 7', 'Cobrança de R$ 129,90. Cancele antes, se quiser')])
ob9 = phone(f'''{slot("sage", "position: absolute; left: 0; right: 0; top: 0; height: 190px")}
<div style="position: absolute; left: 0; right: 0; top: 0; height: 190px; background: linear-gradient(180deg, rgba(244,245,240,0) 30%, {bg} 100%)"></div>
<button aria-label="Fechar" style="position: absolute; right: 18px; top: 52px; width: 40px; height: 40px; border-radius: 20px; border: none; {GLASS}; display: flex; align-items: center; justify-content: center; padding: 0">{ic("close", ink, 18)}</button>
<div style="position: absolute; left: 24px; right: 24px; top: 132px; display: flex; flex-direction: column; gap: 6px">
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 29px; line-height: 1.15">Murais novos todo dia, para todas as suas metas</h2></div>
<div style="position: absolute; left: 24px; right: 24px; top: 250px; display: flex; flex-direction: column; gap: 12px">{tl}</div>
<div style="position: absolute; left: 20px; right: 20px; top: 452px; display: flex; flex-direction: column; gap: 14px">
{plan("Anual", "R$ 129,90", "7 dias grátis · R$ 10,83 por mês", True, "MAIS ESCOLHIDO")}
{plan("Mensal", "R$ 24,90", "sem teste grátis")}</div>
{bottom(btn("COMEÇAR 7 DIAS GRÁTIS") + textbtn("Continuar com o grátis") + f'<span style="text-align: center; font-size: 11px; color: {mut}">Restaurar compras · Termos · Privacidade</span>', 26)}''')

# ======================================================================
# HOJE
# ======================================================================
hoje = phone(f'''<div style="position: absolute; left: 0; right: 0; top: 0; height: 470px">{collage(6, ["sea", "sand", "sage", "forest", "linen", "mist"], "position: absolute; inset: 0", 3, None, 0)}
<div style="position: absolute; inset: 0; background: linear-gradient(180deg, rgba(244,245,240,0) 40%, rgba(244,245,240,.92) 74%, {bg} 86%)"></div>
<div style="position: absolute; left: 24px; right: 24px; bottom: 6px; display: flex; flex-direction: column; align-items: center; gap: 4px; text-align: center">
<span style="font-size: 11.5px; font-weight: 600; letter-spacing: .18em; color: {acc}">QUINTA, 11 DE DEZEMBRO</span>
<p style="margin: 0; font-family: {SERIF}; font-style: italic; font-size: 25px; line-height: 1.2">Cada passo que eu dou me aproxima do Japão.</p></div></div>
<div style="position: absolute; left: 20px; right: 20px; top: 486px; display: flex; flex-direction: column; gap: 14px">
{btn("RITUAL DA MANHÃ · 5 MIN", True, "play")}
<div style="display: flex; align-items: center; gap: 12px; padding: 12px 14px; border-radius: 14px; background: {card}">
<span style="font-size: 11px; font-weight: 600; letter-spacing: .1em; color: {acc}; white-space: nowrap">FOCO DE DEZEMBRO</span>
<span style="font-size: 14px; font-weight: 600; flex: 1">Finanças</span><span style="width: 90px">{progress(38)}</span></div>
<div style="display: flex; flex-direction: column">{sec("HOJE")}
{checkrow("Guardar R$ 500", "Japão · R$ 3.500 de R$ 9.000", False)}
{checkrow("Treinar 30 min", "Corpo · 2 de 3 nesta semana", True, True)}</div></div>
{tabbar("Hoje")}''')

mural_full = phone(f'''{collage(6, ["sea", "sand", "sage", "forest", "linen", "mist"], "position: absolute; inset: 0", 3, None, 0)}
<div style="position: absolute; inset: 0; background: linear-gradient(180deg, rgba(0,0,0,.25) 0%, rgba(0,0,0,0) 20%, rgba(0,0,0,0) 60%, rgba(0,0,0,.45) 100%)"></div>
<button aria-label="Fechar" style="position: absolute; left: 18px; top: 54px; width: 42px; height: 42px; border-radius: 21px; border: none; {GLASS}; display: flex; align-items: center; justify-content: center; padding: 0">{ic("close", ink, 18)}</button>
<div style="position: absolute; left: 50%; top: 46%; transform: translate(-50%,-50%); width: 74%; padding: 18px; border-radius: 14px; background: rgba(244,245,240,.92); text-align: center; font-family: {SERIF}; font-style: italic; font-size: 21px; line-height: 1.3">Cada passo que eu dou me aproxima do Japão.</div>
<div style="position: absolute; left: 18px; right: 18px; bottom: 34px; height: 66px; border-radius: 33px; {GLASS}; display: flex; align-items: center; justify-content: space-around">
{"".join(f'<span style="display: flex; flex-direction: column; align-items: center; gap: 2px; font-size: 10.5px; font-weight: 500">{ic(i, ink, 21)}{l}</span>' for i, l in [("down", "Baixar"), ("share", "Enviar"), ("pin", "Fixar"), ("edit", "Editar")])}</div>''', dark=True)

# ======================================================================
# METAS
# ======================================================================
def goalrow(rank, area, t, p, sub, k):
    return f'''<div style="display: flex; align-items: center; gap: 12px; padding: 12px; border-radius: 16px; background: {card}">
<span style="font-size: 13px; font-weight: 600; color: {mut}; width: 14px; text-align: center">{rank}</span>
{slot(k, "width: 52px; height: 52px; border-radius: 12px; flex-shrink: 0")}
<span style="display: flex; flex-direction: column; gap: 5px; flex: 1; min-width: 0"><span style="font-size: 10.5px; font-weight: 600; letter-spacing: .1em; color: {acc}">{area}</span><span style="font-size: 14.5px; font-weight: 600; line-height: 1.25">{t}</span>{progress(p, 4)}<span style="font-size: 11.5px; color: {mut}">{sub}</span></span>
{ic("drag", "#A9B2A6", 20)}</div>'''
metas = phone(f'''<div style="position: absolute; left: 22px; right: 22px; top: 62px; display: flex; justify-content: space-between; align-items: center">
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 32px">Metas</h2>
<button aria-label="Nova meta" style="width: 44px; height: 44px; border-radius: 22px; border: none; background: {acc}; display: flex; align-items: center; justify-content: center; padding: 0">{ic("plus", "#FFFFFF", 22)}</button></div>
<div style="position: absolute; left: 18px; right: 18px; top: 128px; display: flex; flex-direction: column; gap: 10px">
<div style="position: relative; height: 96px; border-radius: 18px; overflow: hidden">{slot("sand", "position: absolute; inset: 0")}<div style="position: absolute; inset: 0; background: linear-gradient(90deg, rgba(31,42,34,.55) 0%, rgba(31,42,34,0) 75%)"></div>
<div style="position: absolute; left: 16px; top: 18px; color: #FFFFFF; display: flex; flex-direction: column; gap: 2px"><span style="font-size: 11px; font-weight: 600; letter-spacing: .16em">FOCO DE DEZEMBRO</span><span style="font-family: {SERIF}; font-size: 24px">Finanças</span><span style="font-size: 12px; opacity: .9">metade das fotos dos murais</span></div></div>
<div style="display: flex; justify-content: space-between; align-items: baseline; margin-top: 8px">{sec("PRIORIDADES", "Arraste para mudar a ordem")}</div>
{goalrow(1, "FINANÇAS", "Viajar para o Japão", 38, "R$ 3.500 de R$ 9.000", "sea")}
{goalrow(2, "SAÚDE E CORPO", "Treinar 3x por semana", 66, "2 de 3 nesta semana", "sage")}
{goalrow(3, "ESPIRITUALIDADE", "Meditar 10 min por dia", 50, "5 dias seguidos", "mist")}
</div>
{tabbar("Metas")}''')

meta_det = phone(f'''{slot("sea", "position: absolute; left: 0; right: 0; top: 0; height: 250px")}
<div style="position: absolute; left: 0; right: 0; top: 0; height: 250px; background: linear-gradient(180deg, rgba(244,245,240,0) 40%, {bg} 100%)"></div>
<button aria-label="Voltar" style="position: absolute; left: 18px; top: 54px; width: 42px; height: 42px; border-radius: 21px; border: none; {GLASS}; display: flex; align-items: center; justify-content: center; padding: 0">{ic("back", ink, 20)}</button>
<div style="position: absolute; left: 22px; right: 22px; top: 186px; display: flex; flex-direction: column; gap: 4px">
<span style="font-size: 11px; font-weight: 600; letter-spacing: .14em; color: {acc}">FINANÇAS · ATÉ OUT/2027</span>
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 27px; line-height: 1.18">Viajar para o Japão, com a viagem já paga</h2></div>
<div style="position: absolute; left: 18px; right: 18px; top: 300px; display: flex; flex-direction: column; gap: 12px">
<div style="padding: 16px; border-radius: 18px; background: {card}; display: flex; flex-direction: column; gap: 8px">
<div style="display: flex; justify-content: space-between; align-items: baseline"><span style="font-size: 13px; font-weight: 600">Guardar R$ 500 por mês</span><span style="font-size: 12px; color: {mut}">7 de 18 meses</span></div>
{progress(38, 8)}<div style="display: flex; justify-content: space-between; font-size: 12.5px; color: {mut}"><span>R$ 3.500</span><span>meta R$ 9.000</span></div>
<button style="margin-top: 4px; height: 44px; border-radius: 12px; border: none; background: {soft}; color: {acc}; font-family: {SANS}; font-size: 13.5px; font-weight: 600">Marcar dezembro · + R$ 500</button></div>
<div style="padding: 4px 16px; border-radius: 18px; background: {card}; display: flex; flex-direction: column">
{checkrow("Tirar o passaporte", "feito em 02/12", True)}
{checkrow("Pesquisar passagens", "até maio", False)}
{checkrow("Montar o roteiro", "sem data", False, True)}</div>
<div style="display: flex; gap: 10px">{btn("OUVIR 7 MIN", False, "play", "height: 48px; font-size: 12.5px")}{btn("GERAR MURAIS", False, "spark", "height: 48px; font-size: 12.5px")}</div>
</div>''')

sheet = phone(f'''{metas.split('<div style="position: absolute; left: 22px; right: 22px; top: 62px', 1)[0][-0:] if False else ""}
<div style="position: absolute; inset: 0; background: {bg}"></div>
<div style="position: absolute; left: 22px; top: 62px"><h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 32px">Metas</h2></div>
<div style="position: absolute; inset: 0; background: rgba(31,42,34,.38)"></div>
<div style="position: absolute; left: 0; right: 0; bottom: 0; height: 470px; border-radius: 30px 30px 0 0; background: {bg}; padding: 12px 22px 0; box-sizing: border-box; display: flex; flex-direction: column; gap: 14px">
<span style="align-self: center; width: 40px; height: 5px; border-radius: 3px; background: #C9CFC6"></span>
<div style="display: flex; gap: 6px; height: 92px; margin-top: 4px">{"".join(slot(k, "flex: 1; border-radius: 10px") for k in ["sage", "forest", "olive", "sky"])}</div>
<div style="display: flex; flex-direction: column; gap: 6px"><span style="font-size: 11px; font-weight: 600; letter-spacing: .14em; color: {acc}">META NOVA · SAÚDE E CORPO</span>
<h3 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 25px; line-height: 1.2">Gerar murais com esta meta?</h3>
<p style="margin: 0; font-size: 14px; line-height: 1.5; color: {mut}">"Correr 5 km" entra nas fotos e afirmações dos seus murais.</p></div>
{btn("GERAR 3 MURAIS", True, "spark")}
{btn("INCLUIR NOS MURAIS ATUAIS", False)}
{textbtn("Agora não")}</div>''')

# ======================================================================
# MURAIS
# ======================================================================
def mcard(keys, n, t, s, pin=False):
    p = f'<span style="position: absolute; top: 8px; right: 8px; width: 26px; height: 26px; border-radius: 13px; {GLASS}; display: flex; align-items: center; justify-content: center">{ic("pin", ink, 14)}</span>' if pin else ''
    return f'<div style="display: flex; flex-direction: column; gap: 6px"><div style="position: relative">{collage(n, keys, "height: 200px", 3, None, 14)}{p}</div><span style="font-size: 13px; font-weight: 600">{t}</span><span style="font-size: 11.5px; color: {mut}; margin-top: -4px">{s}</span></div>'
murais = phone(f'''<div style="position: absolute; left: 22px; right: 22px; top: 62px; display: flex; justify-content: space-between; align-items: center">
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 32px">Murais</h2>
<button style="height: 40px; padding: 0 14px; border-radius: 20px; border: none; background: {acc}; color: #FFFFFF; font-family: {SANS}; font-size: 12.5px; font-weight: 600; letter-spacing: .04em; display: flex; align-items: center; gap: 6px">{ic("spark", "#FFFFFF", 16)}GERAR NOVOS</button></div>
<div style="position: absolute; left: 18px; right: 18px; top: 122px; display: flex; flex-direction: column; gap: 14px">
<div style="display: flex; align-items: center; gap: 12px; padding: 12px 14px; border-radius: 16px; background: {card}">
<span style="width: 38px; height: 38px; border-radius: 19px; background: {soft}; display: flex; align-items: center; justify-content: center; flex-shrink: 0">{ic("lock", acc, 19)}</span>
<span style="display: flex; flex-direction: column; flex: 1"><span style="font-size: 14px; font-weight: 600">Tela de bloqueio ativa</span><span style="font-size: 12px; color: {mut}">8 murais trocando todo dia</span></span>{ic("chev", mut, 18)}</div>
<div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px 10px">
{mcard(["sea", "sand", "sage", "forest", "linen", "mist"], 6, "Japão e corpo forte", "Hoje", True)}
{mcard(["olive", "rose", "sky", "stone"], 4, "Paz e rotina", "há 2 dias")}
{mcard(["lake", "dawn", "sage", "sand", "mist", "forest", "linen", "rose", "olive"], 9, "Dezembro", "Foco: Finanças")}
{mcard(["sage", "forest", "olive", "sky", "dawn", "stone"], 6, "Correr 5 km", "novo")}
</div></div>
{tabbar("Murais")}''')

def gstep(n, t, s):
    return f'<div style="display: flex; gap: 14px; align-items: flex-start"><span style="width: 30px; height: 30px; border-radius: 15px; flex-shrink: 0; background: {acc}; color: #FFFFFF; font-size: 14px; font-weight: 600; display: flex; align-items: center; justify-content: center">{n}</span><span style="display: flex; flex-direction: column; gap: 2px; padding-top: 4px"><span style="font-size: 15px; font-weight: 600">{t}</span><span style="font-size: 13px; line-height: 1.45; color: {mut}">{s}</span></span></div>'
guia = phone(f'''<button aria-label="Voltar" style="position: absolute; left: 18px; top: 54px; width: 42px; height: 42px; border-radius: 21px; border: none; background: {card}; display: flex; align-items: center; justify-content: center; padding: 0">{ic("back", ink, 20)}</button>
<div style="position: absolute; left: 0; right: 0; top: 104px; display: flex; justify-content: center">{lockmock(250)}</div>
<div style="position: absolute; left: 24px; right: 24px; top: 386px; display: flex; flex-direction: column; gap: 16px">
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 25px; line-height: 1.2">Seus murais trocando na tela de bloqueio</h2>
{gstep(1, "Segure o dedo na tela de bloqueio", "Toque em + para criar uma nova.")}
{gstep(2, "Escolha “Embaralhar fotos”", "Depois, “Álbum” e o álbum Lumea.")}
{gstep(3, "Frequência: “Diariamente”", "O iPhone troca o mural sozinho todo dia.")}</div>
{bottom(btn("ABRIR A TELA DE BLOQUEIO") + textbtn("Prefiro o atalho automático (avançado)"))}''')

# ======================================================================
# OUVIR
# ======================================================================
def track(k, t, s, lock=False):
    l = f'<span style="position: absolute; top: 8px; right: 8px; width: 24px; height: 24px; border-radius: 12px; {GLASS}; display: flex; align-items: center; justify-content: center">{ic("lock", ink, 13)}</span>' if lock else ''
    return f'<div style="display: flex; flex-direction: column; gap: 6px; width: 140px; flex-shrink: 0"><div style="position: relative; height: 168px; border-radius: 16px; overflow: hidden">{slot(k, "position: absolute; inset: 0")}{l}</div><span style="font-size: 13.5px; font-weight: 600; line-height: 1.25">{t}</span><span style="font-size: 11.5px; color: {mut}; margin-top: -3px">{s}</span></div>'
ouvir = phone(f'''<div style="position: absolute; left: 22px; right: 22px; top: 62px"><h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 32px">Ouvir</h2></div>
<div style="position: absolute; left: 18px; right: 18px; top: 122px; display: flex; flex-direction: column; gap: 16px">
<div style="position: relative; height: 170px; border-radius: 20px; overflow: hidden">{slot("dawn", "position: absolute; inset: 0")}<div style="position: absolute; inset: 0; background: linear-gradient(90deg, rgba(31,42,34,.55) 0%, rgba(31,42,34,0) 80%)"></div>
<div style="position: absolute; left: 18px; top: 20px; right: 90px; color: #FFFFFF; display: flex; flex-direction: column; gap: 4px"><span style="font-size: 11px; font-weight: 600; letter-spacing: .16em">RITUAL DA MANHÃ</span><span style="font-family: {SERIF}; font-size: 23px; line-height: 1.15">Mural, afirmação e visualização</span><span style="font-size: 12px; opacity: .9">5 min</span></div>
<span style="position: absolute; right: 18px; bottom: 18px; width: 52px; height: 52px; border-radius: 26px; background: #FFFFFF; display: flex; align-items: center; justify-content: center">{ic("play", acc, 22, 1.5, acc)}</span></div>
{sec("DAS SUAS METAS", "Montadas com as suas áreas")}
<div style="display: flex; gap: 12px; margin-right: -18px; overflow: hidden">{track("sea", "Japão: o dia da viagem", "3 · 7 · 12 min")}{track("sage", "Corpo forte e leve", "3 · 7 · 12 min")}{track("mist", "Silêncio interior", "3 · 7 · 12 min")}</div>
{sec("PARA QUALQUER DIA")}
<div style="display: flex; gap: 8px; flex-wrap: wrap">{chip("Ansiedade")}{chip("Poder pessoal")}{chip("Gratidão")}{chip("Sono")}{chip("Confiança")}</div>
</div>
{tabbar("Ouvir")}''')

player = phone(f'''{slot("sea", "position: absolute; inset: 0")}
<div style="position: absolute; inset: 0; background: linear-gradient(180deg, rgba(20,30,24,.15) 0%, rgba(20,30,24,.15) 40%, rgba(20,30,24,.70) 100%)"></div>
<button aria-label="Fechar" style="position: absolute; left: 18px; top: 54px; width: 42px; height: 42px; border-radius: 21px; border: none; {GLASS}; display: flex; align-items: center; justify-content: center; padding: 0">{ic("close", ink, 18)}</button>
<div style="position: absolute; left: 26px; right: 26px; top: 430px; display: flex; flex-direction: column; gap: 6px; color: #FFFFFF">
<span style="font-size: 11px; font-weight: 600; letter-spacing: .16em; opacity: .9">FINANÇAS · MANHÃ</span>
<h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 30px; line-height: 1.15">Japão: o dia da viagem</h2>
<p style="margin: 6px 0 0; font-family: {SERIF}; font-style: italic; font-size: 16px; line-height: 1.4; opacity: .92">“Agora imagine o que pode te atrapalhar… e o que você vai fazer quando acontecer.”</p></div>
<div style="position: absolute; left: 26px; right: 26px; bottom: 150px; display: flex; flex-direction: column; gap: 8px">{progress(42, 4, "#FFFFFF")}<div style="display: flex; justify-content: space-between; font-size: 12px; color: rgba(255,255,255,.85)"><span>2:56</span><span>7:00</span></div></div>
<div style="position: absolute; left: 26px; right: 26px; bottom: 56px; display: flex; align-items: center; justify-content: space-between">
<span style="display: flex; gap: 6px">{"".join(f'<span style="padding: 7px 11px; border-radius: 14px; font-size: 12px; font-weight: 600; {"background: #FFFFFF; color: " + ink if m == "7" else "background: rgba(255,255,255,.18); color: #FFFFFF"}">{m} min</span>' for m in ["3", "7", "12"])}</span>
<span style="width: 66px; height: 66px; border-radius: 33px; background: #FFFFFF; display: flex; align-items: center; justify-content: center">{ic("pause", ink, 26, 2.2)}</span></div>''', dark=True)

# ======================================================================
# VOCÊ
# ======================================================================
def row(i, t, v=None, last=False):
    vv = f'<span style="font-size: 13.5px; color: {mut}">{v}</span>' if v else ''
    return f'<div style="display: flex; align-items: center; gap: 14px; min-height: 54px; {"" if last else "border-bottom: 1px solid " + line}">{ic(i, acc, 20)}<span style="font-size: 15px; font-weight: 500; flex: 1">{t}</span>{vv}{ic("chev", "#A9B2A6", 16)}</div>'
voce = phone(f'''<div style="position: absolute; left: 22px; right: 22px; top: 62px"><h2 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 32px">Você</h2></div>
<div style="position: absolute; left: 18px; right: 18px; top: 124px; display: flex; flex-direction: column; gap: 14px">
<div style="position: relative; padding: 18px; border-radius: 18px; overflow: hidden; color: #FFFFFF">{slot("forest", "position: absolute; inset: 0")}<div style="position: relative; display: flex; flex-direction: column; gap: 3px"><span style="font-size: 11px; font-weight: 600; letter-spacing: .16em; opacity: .9">LUMEA COMPLETO</span><span style="font-family: {SERIF}; font-size: 22px">Teste grátis até 18/12</span><span style="font-size: 12.5px; opacity: .9">Depois, R$ 129,90 por ano</span></div></div>
<div style="padding: 0 16px; border-radius: 18px; background: {card}">{row("bell", "Lembretes", "1 por dia · 7:30")}{row("lock", "Tela de bloqueio", "Ativa")}{row("grid", "Widgets")}{row("mic", "Minha voz", "3 gravações", True)}</div>
<div style="padding: 0 16px; border-radius: 18px; background: {card}">{row("target", "Revisões", "Semanal")}{row("cloud", "iCloud", "Sincronizado")}{row("shield", "Privacidade", None, True)}</div>
</div>
{tabbar("Você")}''')

# ======================================================================
# WIDGETS
# ======================================================================
def appicon(k):
    return slot(k, "width: 62px; height: 62px; border-radius: 15px")
home_w = phone(f'''{slot("sky", "position: absolute; inset: 0")}
<div style="position: absolute; left: 22px; right: 22px; top: 70px; display: grid; grid-template-columns: 1fr 1fr; gap: 22px">
<div style="position: relative; height: 158px; border-radius: 22px; overflow: hidden; box-shadow: 0 6px 18px rgba(31,42,34,.15)">{collage(4, ["sea", "sand", "sage", "linen"], "position: absolute; inset: 0", 2, None, 0)}<span style="position: absolute; left: 10px; bottom: 9px; font-size: 10px; font-weight: 600; letter-spacing: .12em; color: #FFFFFF; text-shadow: 0 1px 6px rgba(0,0,0,.4)">MURAL DO DIA</span></div>
<div style="height: 158px; border-radius: 22px; background: {bg}; padding: 14px; box-sizing: border-box; display: flex; flex-direction: column; justify-content: space-between; box-shadow: 0 6px 18px rgba(31,42,34,.15)">
<span style="font-size: 10px; font-weight: 600; letter-spacing: .12em; color: {acc}">HOJE</span>
<p style="margin: 0; font-family: {SERIF}; font-style: italic; font-size: 15px; line-height: 1.3">Cada passo me aproxima do Japão.</p>
<span style="font-size: 11px; color: {mut}">1 de 2 ações</span></div>
<div style="grid-column: span 2; height: 158px; border-radius: 22px; background: {bg}; overflow: hidden; display: flex; box-shadow: 0 6px 18px rgba(31,42,34,.15)">
<div style="width: 150px; flex-shrink: 0; position: relative">{collage(6, ["sea", "sand", "sage", "forest", "linen", "mist"], "position: absolute; inset: 0", 2, None, 0)}</div>
<div style="flex: 1; padding: 14px; display: flex; flex-direction: column; gap: 8px"><span style="font-size: 10px; font-weight: 600; letter-spacing: .12em; color: {acc}">FOCO: FINANÇAS</span>
<span style="font-size: 13px; font-weight: 600">Japão</span>{progress(38, 5)}<span style="font-size: 11px; color: {mut}">R$ 3.500 de R$ 9.000</span>
<span style="margin-top: auto; display: inline-flex; align-items: center; gap: 6px; font-size: 11.5px; font-weight: 600; color: {acc}">{ic("play", acc, 13, 1.5, acc)}Visualizar 3 min</span></div></div></div>
<div style="position: absolute; left: 30px; right: 30px; top: 470px; display: grid; grid-template-columns: repeat(4, 62px); justify-content: space-between; row-gap: 26px">{"".join(appicon(k) for k in ["stone", "rose", "mist", "olive", "sage", "linen", "dawn", "lake"])}</div>
<div style="position: absolute; left: 14px; right: 14px; bottom: 22px; height: 88px; border-radius: 30px; background: rgba(255,255,255,.35); backdrop-filter: blur(18px); display: flex; align-items: center; justify-content: space-around">{"".join(appicon(k) for k in ["forest", "sand", "sky", "olive"])}</div>''')

lock_w = phone(f'''{collage(6, ["sea", "sand", "sage", "forest", "linen", "mist"], "position: absolute; inset: 0", 2, None, 0)}
<div style="position: absolute; inset: 0; background: rgba(0,0,0,.12)"></div>
<div style="position: absolute; left: 0; right: 0; top: 64px; display: flex; flex-direction: column; align-items: center; color: #FFFFFF; text-shadow: 0 1px 14px rgba(0,0,0,.25)">
<span style="font-size: 17px; font-weight: 500">quinta-feira, 11 de dezembro</span>
<span style="font-size: 92px; font-weight: 300; line-height: 1.05; letter-spacing: -2px">7:42</span>
<div style="margin-top: 10px; display: flex; gap: 10px">
<span style="padding: 8px 14px; border-radius: 18px; background: rgba(255,255,255,.22); backdrop-filter: blur(10px); font-size: 12.5px; font-weight: 600">Japão · 38%</span>
<span style="padding: 8px 14px; border-radius: 18px; background: rgba(255,255,255,.22); backdrop-filter: blur(10px); font-size: 12.5px; font-weight: 600">Visualizar · 3 min</span></div></div>
<div style="position: absolute; left: 50%; top: 58%; transform: translate(-50%,-50%); width: 72%; padding: 16px; border-radius: 14px; background: rgba(244,245,240,.88); text-align: center; font-family: {SERIF}; font-style: italic; font-size: 19px; line-height: 1.3; color: {ink}">Cada passo que eu dou me aproxima do Japão.</div>''', dark=True)

# ======================================================================
# BOARDS
# ======================================================================
def board(fname, ttl, desc, phones):
    n = len(phones)
    w = n * 390 + (n - 1) * 56 + 2 * 64
    cols = ''.join(f'<div style="display: flex; flex-direction: column; gap: 18px; align-items: center">{ph}<span style="font-size: 15px; font-weight: 600; color: {ink}; text-align: center; max-width: 390px">{cap}</span></div>' for ph, cap in phones)
    html = f'''<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<title>{ttl}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;500;600&family=Playfair+Display:ital@0;1&display=swap">
<style>
body{{margin:0}}
button{{font-family:inherit}}
a{{color:inherit}}
</style>
</helmet>
<div style="width: {w}px; height: 1130px; box-sizing: border-box; padding: 56px 64px; background: #E6E9E2; font-family: {SANS}; display: flex; flex-direction: column; gap: 40px">
<div style="display: flex; flex-direction: column; gap: 6px">
<h1 style="margin: 0; font-family: {SERIF}; font-weight: 400; font-size: 38px; line-height: 1; color: {ink}">{ttl}</h1>
<p style="margin: 0; font-size: 15px; line-height: 1.45; color: {mut}; max-width: 900px">{desc}</p></div>
<div style="display: flex; gap: 56px">{cols}</div>
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":{w},"height":1130}}}}'>
class Component extends DCLogic {{
renderVals() {{ return {{}}; }}
}}
</script>
</body>
</html>
'''
    open(os.path.join(P, fname), 'w', encoding='utf-8').write(html)
    return w

B = [
 ('Tela1Onboarding.dc.html', 'Esboço 1 · Começo (1 a 5)', 'Promessa, áreas, sonho, plano montado pela IA e o primeiro mural. A pessoa sai daqui com plano e mural antes de qualquer cobrança.',
  [(ob1, '1 · Boas-vindas'), (ob2, '2 · Áreas da vida'), (ob3, '3 · O sonho de cada área'), (ob4, '4 · Plano montado'), (ob5, '5 · Primeiro mural')]),
 ('Tela2Onboarding.dc.html', 'Esboço 2 · Começo (6 a 9)', 'Afirmação e visualização curta, os dois acessos (cada um com a própria tela e só “Continuar”) e a assinatura com o teste explicado.',
  [(ob6, '6 · Primeira afirmação'), (ob7, '7 · Acesso às Fotos'), (ob8, '8 · Lembrete diário'), (ob9, '9 · Assinatura')]),
 ('Tela3Hoje.dc.html', 'Esboço 3 · Hoje', 'Tela de abertura (opção A): o mural do dia em cima, o ritual da manhã, o foco do mês e as ações de hoje. Tocar no mural abre em tela cheia.',
  [(hoje, 'Hoje'), (mural_full, 'Mural do dia aberto')]),
 ('Tela4Metas.dc.html', 'Esboço 4 · Metas', 'Prioridades em ordem (arrastar), foco do mês, o plano de cada meta e a folha que aparece ao criar uma meta nova (decisão 22).',
  [(metas, 'Metas'), (meta_det, 'Uma meta e o plano dela'), (sheet, 'Meta nova → gerar murais')]),
 ('Tela5Murais.dc.html', 'Esboço 5 · Murais', 'Todos os murais, com “Gerar novos” sempre à mão, e o passo a passo único para a tela de bloqueio trocar sozinha (decisão 27).',
  [(murais, 'Murais'), (guia, 'Passo a passo da tela de bloqueio')]),
 ('Tela6Ouvir.dc.html', 'Esboço 6 · Ouvir', 'Ritual da manhã, visualizações das metas (3, 7 ou 12 min) e as gerais. No fim, o passo do obstáculo e do plano.',
  [(ouvir, 'Ouvir'), (player, 'Tocando')]),
 ('Tela7Voce.dc.html', 'Esboço 7 · Você, widgets e tela de bloqueio', 'Ajustes e assinatura; os widgets da tela inicial (mural do dia, afirmação, foco do mês) e a tela de bloqueio com o mural do dia.',
  [(voce, 'Você'), (home_w, 'Widgets na tela inicial'), (lock_w, 'Tela de bloqueio')]),
]
c = json.load(open(os.path.join(P, 'canvas.json'), encoding='utf-8'))
y = 2300
for fname, ttl, desc, phones in B:
    w = board(fname, ttl, desc, phones)
    c['boards'][fname] = dict(x=0, y=y, w=w, h=1130, title=ttl)
    y += 1250
c['title'] = 'Lumea · visual e esboços das telas'
open(os.path.join(P, 'canvas.json'), 'w', encoding='utf-8').write(json.dumps(c, ensure_ascii=False, indent=1))
print('ok', [b[0] for b in B])
