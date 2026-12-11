# Pedido atual ao Redator (Lumea)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026, à noite. Novo agora: **a biblioteca de personalização**. É o trabalho de texto mais importante do app.

## Contexto

- **App:** Lumea, nome de trabalho. É um app iOS com vision board, metas e visualizações em áudio. As telas já existem e foram aprovadas.
- **Mudança da dona (decisão 36):** o app **não chama IA na hora**. Ela quer que a personalização seja criada agora, na construção. Você escreve, com o seu próprio raciocínio de IA, uma biblioteca grande e bem pensada. O motor do app (o Programador) escolhe e preenche o conteúdo a partir do que a pessoa escreve.
  - Palavras dela: "crie as personalizações sem uso de IA na hora, e sim na criação da inteligencia por tras do app".
- **Ler antes:**
  - `docs/PERSONALIZACAO.md` inteiro: formato, lacunas, quantidades e regras;
  - `DECISOES.md`, sobretudo as 17, 26, 34 e 36;
  - `docs/IA_CONTRATO.md`: as faixas das respostas e a lista de subtemas;
  - `docs/GUIA_ESTILO_VISUALIZACOES.md`: o tom;
  - `docs/copy/FRASE_ESSENCIA.md`;
  - `Core/Sources/LumeaCore/PlanB.swift`: as 5 afirmações provisórias por área. Pode reaproveitar.

## Itens

### R1 · Receitas das 10 áreas

- Um arquivo por área em `conteudo/biblioteca/<area>.json`, no formato de `docs/PERSONALIZACAO.md`. São 8 receitas por área, mais a genérica.
- **Escolha das 8:** os sonhos mais comuns de quem usa vision board naquela área. Exemplos em Finanças: reserva, quitar dívidas, investir, renda extra, abrir negócio, comprar algo grande, aposentadoria, organizar gastos.
- **Hábitos pequenos e possíveis.** Nada de dieta extrema, nada de promessa de dinheiro ou de cura.
- **Afirmações:**
  - na 1ª pessoa e no presente;
  - sem gênero;
  - sem religião;
  - concretas para a receita, nunca genéricas de autoajuda.
- **Fé:** `spirituality.faith` só numa receita cujas palavras falem de fé (decisão 26).
- **Ordem:** Finanças, Saúde e corpo e Viagens primeiro. São as do exemplo das telas. Entregue essas três antes das outras.

### R2 · Lugares

`conteudo/biblioteca/lugares.json`, com cerca de 150 destinos e as preposições certas em PT-BR ("do Japão", "da Itália", "de Portugal", "para a Grécia").

### R3 · Afirmações gerais

`conteudo/biblioteca/afirmacoes.json`, com 30 por área, em PT-BR e EN.

### R4 · Revisão guiada e murais

- `conteudo/biblioteca/revisao.json`: frases por faixa (fraco, médio, forte) e de 3 a 5 sugestões por motivo (tempo, cansaço, esqueci, dinheiro, motivação, saúde, outro).
- `conteudo/biblioteca/murais.json`: modelos de título.

### R5 · Os 40 sonhos de teste

- `conteudo/biblioteca/sonhos_teste.json`, com 40 sonhos escritos como as pessoas escrevem de verdade:
  - com erros, gírias, falta de acento e frases longas ou curtas demais;
  - 30 em PT-BR e 10 em EN;
  - de todas as áreas.
- Cada sonho leva a área escolhida e a receita esperada: `{ "sonho": "...", "area": "...", "idioma": "pt-BR", "receitaEsperada": "finances.reserva" }`.
- Escreva os sonhos **antes** de olhar o quanto a sua biblioteca acerta. O teste existe para pegar buracos nas palavras, e não para confirmar o que já funciona.

### R6 · Amostra para a Vanessa

`docs/copy/AMOSTRA_PERSONALIZACAO.md`: 6 sonhos de exemplo e o plano completo que sai de cada um, em português. É o que a Vanessa vai ler para aprovar o tom.

## Como conferir

- Valide o JSON a cada arquivo, por exemplo com `python -c "import json;json.load(open(...,encoding='utf-8'))"`.
- O Programador está escrevendo um validador no Core, que confere idiomas, faixas, subtemas e lacunas. Quando ele existir, rode-o assim, de dentro da pasta `Core`: `powershell -NoProfile -ExecutionPolicy Bypass -File ..\ferramentas\swift.ps1 test`. Corrija tudo o que ele acusar.
- Só confira a forma do JSON e o texto. Código Swift não é seu.

## Entrega

- Commits pequenos em português na `main` local, só dos seus caminhos (`git commit -- conteudo/ docs/copy/AMOSTRA_PERSONALIZACAO.md`). Use `git -c user.name=Vanessa -c user.email=noreply@users.noreply.github.com commit ...`. **Não faça push.**
- O Programador trabalha na mesma pasta: nunca use `git add -A`, `git stash` ou `git checkout` de arquivos que não são seus.
- Relato curto ao Gerente a cada entrega: R1 (as 3 primeiras áreas), depois R1 (o resto) com R2 e R3, depois R4 a R6. Diga "feito" / "travado em X" e as dúvidas.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nada de marca, personagem, música ou texto protegido. Não copie frases de outros apps nem das vivências do guia de estilo.
- Nenhum dado pessoal no repositório.
