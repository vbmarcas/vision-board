# Pedido atual ao Redator (Lumea)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 12/12/2026. Novo agora: **R7 a R10, as frases de privacidade, os textos da revisão da semana e o rascunho da política de privacidade.**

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

## Feito antes (não refazer)

- **R1 a R6, a biblioteca de personalização:** entregues e em uso no app (rodada 4 do Programador: 40 de 40 sonhos certos). A amostra `docs/copy/AMOSTRA_PERSONALIZACAO.md` está com a Vanessa para aprovar o tom. Se ela pedir mudança, vem num pedido novo.

## Itens (rodada 2 do Redator, 12/12/2026)

A Vanessa pediu: "Faça tudo o que ainda está pendente!". Ela vai testar o app no iPhone em breve (decisão 40), e o Auditor está revisando a segurança e a privacidade (decisão 39).

### R7 · A frase de privacidade da aba Você

- Hoje: "O texto das suas metas fica só no seu iPhone." (PROVISÓRIA, em `App/Lumea/Screens/You.swift`).
- Ela tem de ser **literalmente verdadeira**. Confira no código onde o app guarda as metas (`App/Lumea/App/Storage.swift`, o App Group do widget) e o que vai para fora. Pense no backup do iCloud do próprio iPhone e na sincronização por iCloud, que ainda não está decidida (rodada 5).
- Entregue **duas versões**, PT-BR e EN: uma para o app sem sincronização e outra para quando a sincronização por iCloud existir. Cada uma com no máximo 2 linhas no iPhone SE.

### R8 · Os textos da revisão da semana

- A tela nova da revisão semanal (rodada 4b) usa textos escritos pelo Programador. Leia-os em `App/Lumea/Screens/` e em `App/Lumea/Resources/Localizable.xcstrings`, e as fotos em `docs/esbocos/comparacao/`.
- Revise o tom pelo `docs/GUIA_ESTILO_VISUALIZACOES.md` e pela sua `revisao.json`. Entregue a tabela "texto atual → texto novo", PT-BR e EN, em `docs/copy/TEXTOS_REVISAO_SEMANA.md`. Quem troca no app é o Programador.

### R9 · Rascunho da política de privacidade

- `docs/copy/POLITICA_PRIVACIDADE.md`, em PT-BR e EN, curta e em linguagem simples. A Vanessa é advogada e vai revisar.
- Só o que o app faz de verdade. Leia o código antes:
  - onde ficam os dados;
  - fotos: o app só mexe no próprio álbum "Lumea";
  - lembretes locais;
  - compra pela Apple (StoreKit): o app não vê cartão nem e-mail;
  - nenhuma medição, nenhuma IA, nenhum servidor na 1.0 (decisão 36).
- Deixe marcado com `[PREENCHER]` o que só ela sabe: quem é a responsável, o e-mail de contato e a data.
- Para os termos de uso, recomende no fim se basta o contrato padrão da Apple (EULA) e diga por quê, em 3 linhas.

### R10 · Respostas do rótulo de privacidade da loja

- `docs/copy/PRIVACIDADE_LOJA.md`: as perguntas de privacidade do App Store Connect e a resposta de cada uma, com o motivo tirado do código ("Dados não coletados", se for isso mesmo).
- O Auditor confere essa tabela depois.

## Como conferir


- Valide o JSON a cada arquivo, por exemplo com `python -c "import json;json.load(open(...,encoding='utf-8'))"`.
- O Programador está escrevendo um validador no Core, que confere idiomas, faixas, subtemas e lacunas. Quando ele existir, rode-o assim, de dentro da pasta `Core`: `powershell -NoProfile -ExecutionPolicy Bypass -File ..\ferramentas\swift.ps1 test`. Corrija tudo o que ele acusar.
- Só confira a forma do JSON e o texto. Código Swift não é seu.

## Entrega

- Commits pequenos em português na `main` local, só dos seus caminhos (`git commit -- conteudo/ docs/copy/`). Use `git -c user.name=Vanessa -c user.email=noreply@users.noreply.github.com commit ...`. **Não faça push.**
- O Programador trabalha na mesma pasta: nunca use `git add -A`, `git stash` ou `git checkout` de arquivos que não são seus.
- Relato curto ao Gerente no fim de R7 a R10, gravado em `C:\apps\vision-board\.relatos\redator-rodada2.md`. Diga "feito" / "travado em X" e as dúvidas.
edator-rodada2.md`. Diga "feito" / "travado em X" e as dúvidas.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nada de marca, personagem, música ou texto protegido. Não copie frases de outros apps nem das vivências do guia de estilo.
- Nenhum dado pessoal no repositório.
