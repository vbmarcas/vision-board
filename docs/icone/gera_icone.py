import pathlib
P=pathlib.Path(__file__).parent
DEFS='''<defs>
<linearGradient id="verde" x1="0" y1="0" x2="0.35" y2="1"><stop offset="0" stop-color="#4F7359"/><stop offset="1" stop-color="#2F4A38"/></linearGradient>
<linearGradient id="nevoa" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FAFAF6"/><stop offset="1" stop-color="#E6EADF"/></linearGradient>
<linearGradient id="ceu" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#CFDDD9"/><stop offset="0.55" stop-color="#F3E3C6"/><stop offset="1" stop-color="#F0CF9B"/></linearGradient>
<linearGradient id="ceu2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#C4D6D3"/><stop offset="0.6" stop-color="#F2E1C2"/><stop offset="1" stop-color="#EDC68B"/></linearGradient>
<radialGradient id="sol" cx="0.5" cy="0.45" r="0.6"><stop offset="0" stop-color="#FFF6DF"/><stop offset="0.55" stop-color="#F6CF87"/><stop offset="1" stop-color="#E9B25F"/></radialGradient>
<radialGradient id="brilho" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#FFF3D6" stop-opacity="0.95"/><stop offset="1" stop-color="#FFF3D6" stop-opacity="0"/></radialGradient>
</defs>'''
def tile(x,y,w,h,r,fill): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"/>'
def paisagem(x,y,w,h,r,id_):
    # sol nascendo atrás de dois morros, recortado no quadro
    cx=x+w*0.5; cy=y+h*0.52; R=w*0.2
    return f'''<clipPath id="{id_}"><rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}"/></clipPath><g clip-path="url(#{id_})">
<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="url(#ceu2)"/>
<circle cx="{cx}" cy="{cy}" r="{R*2.3}" fill="url(#brilho)"/><circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#sol)"/>
<path d="M{x-20} {y+h*0.74} C{x+w*0.2} {y+h*0.52},{x+w*0.36} {y+h*0.56},{x+w*0.56} {y+h*0.7} S{x+w*0.9} {y+h*0.78},{x+w+20} {y+h*0.6} V{y+h+20} H{x-20}Z" fill="#7C9A83"/>
<path d="M{x-20} {y+h*0.9} C{x+w*0.25} {y+h*0.78},{x+w*0.45} {y+h*0.86},{x+w*0.65} {y+h*0.83} S{x+w*0.92} {y+h*0.7},{x+w+20} {y+h*0.76} V{y+h+20} H{x-20}Z" fill="#557A61"/></g>'''
def svg(corpo): return f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">{DEFS}{corpo}</svg>'
# A: mosaico do app (um quadro grande e cinco pequenos) com o sol nascendo no grande
g=26; m=132; T=1024-2*m; c=(T-2*g)/3; big=2*c+g; r=54; rs=40
A='<rect width="1024" height="1024" fill="url(#verde)"/>'+paisagem(m,m,big,big,r,'a1')
x3=m+2*(c+g); y3=m+2*(c+g)
A+=tile(x3,m,c,c,rs,'#EDEFE7')+tile(x3,m+c+g,c,c,rs,'#A9C0B0')+tile(m,y3,c,c,rs,'#8FB0B8')+tile(m+c+g,y3,c,c,rs,'#F0D3A3')+tile(x3,y3,c,c,rs,'#EDEFE7')
# B: só o horizonte, em tela cheia
B=paisagem(0,0,1024,1024,0,'b1')
# C: mosaico 2x2 claro, com o sol atravessando os quadros
m2=150; g2=30; q=(1024-2*m2-g2)/2
C='<rect width="1024" height="1024" fill="url(#nevoa)"/>'
cx,cy=m2+q+g2/2, m2+q+g2/2
for i,(col,row,cor) in enumerate([(0,0,'#5B7F66'),(1,0,'#3D5C45'),(0,1,'#8FB0B8'),(1,1,'#7C9A83')]):
    x=m2+col*(q+g2); y=m2+row*(q+g2)
    C+=f'<clipPath id="c{i}"><rect x="{x}" y="{y}" width="{q}" height="{q}" rx="64"/></clipPath><g clip-path="url(#c{i})"><rect x="{x}" y="{y}" width="{q}" height="{q}" fill="{cor}"/><circle cx="{cx}" cy="{cy}" r="196" fill="url(#sol)"/></g>'
m2=158; g2=28; q=(1024-2*m2-g2)/2
D='<rect width="1024" height="1024" fill="url(#verde)"/>'
cx,cy=m2+q+g2/2, m2+q+g2/2
for i,(col,row,cor) in enumerate([(0,0,'#EEF1E8'),(1,0,'#B4CABB'),(0,1,'#9DBCC4'),(1,1,'#EEF1E8')]):
    x=m2+col*(q+g2); y=m2+row*(q+g2)
    D+=f'<clipPath id="d{i}"><rect x="{x}" y="{y}" width="{q}" height="{q}" rx="66"/></clipPath><g clip-path="url(#d{i})"><rect x="{x}" y="{y}" width="{q}" height="{q}" fill="{cor}"/><circle cx="{cx}" cy="{cy}" r="204" fill="url(#sol)"/></g>'
for n,corpo in dict(A=A,B=B,C=C,D=D).items():
    (P/f'{n}.html').write_text(f'<!doctype html><style>html,body{{margin:0;background:#fff}}svg{{display:block}}</style>{svg(corpo)}',encoding='utf-8')
