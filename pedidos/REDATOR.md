# Pedido atual ao Redator (Lumea)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 15/12/2026. Novo agora: **R14 a R17: a privacidade da cópia das fotos, os ajustes do roteiro-piloto, as variantes das 10 áreas e o roteiro em inglês.**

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

- **R11 a R13 (rodada 3):** entregues em 14/12/2026 (guia das fotos, roteiro-piloto e textos da 4e). Relato: `.relatos/redator-rodada3.md`. Os textos da 4e foram aprovados pela decisão 45 e o Programador os aplica na rodada 5b.
- **R7 a R10 (rodada 2):** entregues em 12/12/2026 (frase de privacidade, textos da revisão da semana, rascunho da política e do rótulo da loja).
- **R1 a R6, a biblioteca de personalização:** entregues e em uso no app (rodada 4 do Programador: 40 de 40 sonhos certos). A amostra `docs/copy/AMOSTRA_PERSONALIZACAO.md` está com a Vanessa para aprovar o tom. Se ela pedir mudança, vem num pedido novo.

## Itens (rodada 4 do Redator, 15/12/2026)

A Vanessa aprovou as fotos e pediu para seguir com tudo o que está pendente. Ela disse: "Só me peça aqui o que realmente for essencial e você não puder decidir" (decisão 45). O Gerente respondeu por ela as perguntas do R12. As respostas estão na decisão 45.

### R14 · Privacidade: a cópia das fotos da pessoa

- Desde a rodada 5a, o app guarda no próprio iPhone uma cópia das fotos que a pessoa escolhe.
  - A cópia não tem localização nem outros metadados.
  - Fica protegida pelo iPhone e nunca sai do aparelho.
  - A galeria dela não é alterada.
- Ponha isso, em PT-BR e EN, em `docs/copy/PRIVACIDADE_LOJA.md` (o rótulo da loja continua "Não coleta") e em `docs/copy/POLITICA_PRIVACIDADE.md`. Diga também como apagar: tirar a foto em Você → Suas fotos ou apagar o app.

### R15 · Roteiro-piloto: ajustes da decisão 45

- O tom fica como está: acolhedor, de "você", sem religião.
- O B3 ("futuro eu") fica. Acrescente, no começo dele, uma saída gentil de 1 ou 2 frases para quem não estiver bem no dia, sem culpa. Por exemplo: se hoje pesar, só ficar com a respiração.
- Bastam 5 afirmações curtas por variante.
- Troque a seção "Para a Vanessa aprovar" por "Decidido (decisão 45)".

### R16 · Variantes de B4 e B5 para as 10 áreas

- Hoje existem as variantes s (saúde), f (finanças) e g (geral). Escreva B4 e B5 também para:
  - carreira, amor, família, casa, viagens, desenvolvimento pessoal, lazer e espiritualidade;
  - espiritualidade numa versão neutra (sem religião) e numa versão de fé para quem marcou fé, seguindo a regra da Fé do app.
- Mesma duração (cerca de 1:10 cada), mesmo tom, mesmas proibições (sem cura, sem promessa de dinheiro, sem culpa).
- Atualize a tabela de montagem: área da meta de foco → variante.

### R17 · Versão em inglês do roteiro

- O roteiro inteiro em EN natural, com os blocos fixos e todas as variantes: `docs/copy/ROTEIRO_PILOTO_7MIN_EN.md`. Não é tradução palavra por palavra: é o mesmo efeito em inglês.
- Mantenha a duração de cada bloco perto da versão em PT e marque a estimativa.

Faça na ordem R15 → R16 → R17 → R14. O Gerente vai gravar a amostra de voz a partir do R15.

## Como conferir


- Valide o JSON a cada arquivo, por exemplo com `python -c "import json;json.load(open(...,encoding='utf-8'))"`.
- O Programador está escrevendo um validador no Core, que confere idiomas, faixas, subtemas e lacunas. Quando ele existir, rode-o assim, de dentro da pasta `Core`: `powershell -NoProfile -ExecutionPolicy Bypass -File ..\ferramentas\swift.ps1 test`. Corrija tudo o que ele acusar.
- Só confira a forma do JSON e o texto. Código Swift não é seu.

## Entrega

- Commits pequenos em português na `main` local, só dos seus caminhos (`git commit -- conteudo/ docs/copy/`). Use `git -c user.name=Vanessa -c user.email=noreply@users.noreply.github.com commit ...`. **Não faça push.**
- O Programador trabalha na mesma pasta: nunca use `git add -A`, `git stash` ou `git checkout` de arquivos que não são seus.
- Relato curto ao Gerente no fim de R14 a R17, gravado em `C:\apps\vision-board\.relatos\redator-rodada4.md`. Diga "feito" ou "travado em X", e as dúvidas.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nada de marca, personagem, música ou texto protegido. Não copie frases de outros apps nem das vivências do guia de estilo.
- Nenhum dado pessoal no repositório.
