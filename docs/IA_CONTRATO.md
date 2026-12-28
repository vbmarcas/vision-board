# Contrato da IA: o que o app pede e o que o servidor devolve

> **Parado desde 11/12/2026 (decisão 36).** A 1.0 não chama IA. Este arquivo continua valendo para duas coisas: o **formato das respostas** (que o motor do app, `docs/PERSONALIZACAO.md`, também segue) e a **lista de subtemas**. As rotas, os cabeçalhos e os limites só voltam se o servidor voltar.

Escrito pelo Gerente em 11/12/2026 (decisão 33). Os dois programadores seguem este arquivo: o do app (`pedidos/PROGRAMADOR.md`) e o do servidor (`pedidos/SERVIDOR.md`). Só o Gerente muda este arquivo. Quem precisar de mudança pede no relato.

## O que a IA faz na 1.0

| Ferramenta | Onde aparece | Plano |
|---|---|---|
| **Transformar em plano** | Onboarding (tela 4) e toda meta nova | Grátis (o grátis já limita a 3 metas) |
| **Murais prontos** | Onboarding (tela 5) e botão GERAR NOVOS da aba Murais | O 1º, no onboarding, é grátis; os demais são do pago |
| **Revisão guiada** | Revisão semanal da meta | Pago |

A IA só escreve texto e escolhe subtemas de imagem. Ela **não desenha imagem** (decisão 11) e **não escreve as visualizações** (decisão 17: são montadas por blocos gravados).

Leitura do Gerente, PROVISÓRIA: o 1º mural do onboarding é grátis porque o grátis inclui 1 mural e a decisão 13 manda a IA montar os murais a partir do onboarding.

## Regras que valem para todas as respostas

- **Linguagem (decisão 26):** neutra e espiritualista, sem religião, sem citar Deus. Nada engessado nem 100% científico.
- **Afirmações:** na 1ª pessoa e no presente, sem promessa mágica ("Meu corpo fica mais forte a cada treino").
- **Cuidado:**
  - sem dieta extrema, sem "antes e depois" e sem número de peso agressivo;
  - sem promessa de dinheiro ou de cura;
  - sem conselho médico, jurídico ou de investimento.
- **Meta perigosa ou ofensiva:** devolve `recusa` com um texto gentil e não monta nada.
- **Idioma:** responde no idioma pedido (`pt-BR` ou `en`).
- **Imagens de fé:** o subtema `spirituality.faith` só pode sair se o texto da pessoa falar de fé, oração ou religião. Leitura do Gerente; a Vanessa ainda confirma.
- **Privacidade (decisão 29):**
  - só o texto das metas e das respostas sai do iPhone, e só depois do consentimento;
  - o servidor **não guarda** o conteúdo e não o escreve em log;
  - log só tem contagem, tempo e código de erro.

## Como o app chama

- `POST` com corpo JSON em `<base>/v1/<ferramenta>`.
- A base fica num arquivo de configuração do app, nunca no código.
- Cabeçalhos:
  - `X-Lumea-Instalacao`: um UUID aleatório criado na instalação. Não é dado pessoal e não vem do aparelho.
  - `X-Lumea-Idioma`: `pt-BR` ou `en`.
  - `X-Lumea-Atestado`: prova do App Attest da Apple de que a chamada vem do app verdadeiro.
    - Formato (11/12, proposta do servidor aprovada pelo Gerente): `v1.<keyId>.<asserção>` nas chamadas seguintes e `v1.<keyId>.<asserção>.<atestado>` na primeira chamada ou quando a chave muda. Tudo em base64.
    - Dados assinados no **atestado**: SHA-256 de `lumea-atestado:<X-Lumea-Instalacao>`.
    - Dados assinados na **asserção**: SHA-256 de `<X-Lumea-Instalacao>
<caminho>
` seguido do corpo, byte a byte. O contador só sobe.
  - `X-Lumea-Assinatura`: a transação assinada do StoreKit (JWS), só nas ferramentas do pago.
- Tempo máximo: 30 s. Depois disso o app usa o plano B.

## Respostas de erro

| Código | Quando | O que o app faz |
|---|---|---|
| 400 | Pedido malformado | Plano B |
| 401 | Atestado inválido | Plano B |
| 402 | Ferramenta do pago sem assinatura válida | Mostra a assinatura |
| 422 | `recusa` da IA | Mostra o texto gentil e deixa editar a meta |
| 429 | Passou do limite do dia | "Tente amanhã" + plano B |
| 5xx / sem internet | Falha | Plano B |

**Plano B (sem IA):** o app monta o plano e as afirmações com a biblioteca fixa de cada área (decisão 29) e os murais com o montador do `LumeaCore`. A pessoa nunca fica travada.

**Limites por instalação, PROVISÓRIOS:**
- 30 chamadas por dia no total;
- no grátis, 1 chamada de `mural` na vida da instalação.
- Teto global do servidor (todas as pessoas juntas), PROVISÓRIO: 3.000 chamadas por dia (`LIMITE_GLOBAL_DIA`). Acima dele, 429 e plano B. Além disso, a conta da Anthropic tem um teto de gasto mensal, que a Vanessa define.

## 1. `POST /v1/plano`

Pedido:
```json
{ "sonho": "quero emagrecer e ter energia para brincar com meus filhos",
  "area": "health_body",
  "prazo": "90d",
  "idioma": "pt-BR" }
```
- `sonho`: de 1 a 500 caracteres.
- `area`: um id de `LifeArea`.
- `prazo`: `90d` ou `ano`.

Resposta 200:
```json
{ "meta": { "texto": "Perder 6 kg com saúde até março", "apelido": "Corpo", "numero": 6, "unidade": "kg", "prazoDias": 90 },
  "habitos": [ { "titulo": "Caminhar 30 minutos", "frequencia": "semanal", "vezesPorPeriodo": 3, "valor": null, "unidade": null } ],
  "tarefas": [ { "titulo": "Marcar consulta com nutricionista", "prazoDias": 14 } ],
  "marcos": [ { "titulo": "Primeiros 2 kg", "aposDias": 30 } ],
  "afirmacoes": [ "Meu corpo fica mais forte e leve a cada dia." ] }
```
Formato:
- `apelido`: nome curto da meta, de 1 a 2 palavras e até 16 caracteres, no idioma pedido (decisão 34). Exemplos: "Japão", "Corpo", "Reserva";
- de 2 a 3 hábitos;
- de 1 a 2 tarefas;
- de 2 a 4 marcos;
- de 3 a 5 afirmações;
- `frequencia`: `diaria`, `semanal` ou `mensal`;
- `numero`, `unidade` e `valor` podem ser `null`.

Resposta 422: `{ "recusa": "texto gentil" }`.

## 2. `POST /v1/mural`

Pedido:
```json
{ "metas": [ { "id": "A1", "area": "health_body", "texto": "Perder 6 kg com saúde até março" } ],
  "focoDoMes": "health_body",
  "quantidade": 3,
  "idioma": "pt-BR" }
```
- `metas`: de 1 a 20.
- `focoDoMes`: pode ser `null`.
- `quantidade`: de 1 a 3. A resposta traz **exatamente** essa quantidade de murais; menos ou mais conta como fora do formato.

Resposta 200:
```json
{ "murais": [ {
    "titulo": "Energia para brincar",
    "layout": 6,
    "metas": ["A1"],
    "subtemas": [ { "id": "health_body.movement", "peso": 2, "palavras": ["caminhada", "parque"] } ],
    "afirmacoes": [ "Eu tenho energia para os momentos que importam." ] } ] }
```
Formato:
- `layout`: 4, 6 ou 9;
- `subtemas`: só ids da lista abaixo, de 2 a 6 por mural, com `peso` de 1 a 3;
- de 3 a 5 afirmações por mural.

O app escolhe as fotos com o `BoardAssembler`, usando os subtemas e o peso. As `palavras` servem para ordenar as fotos dentro do subtema.

## 3. `POST /v1/revisao` (pago)

Pedido:
```json
{ "meta": { "texto": "Perder 6 kg com saúde até março", "area": "health_body" },
  "habitos": [ { "titulo": "Caminhar 30 minutos", "frequencia": "semanal", "vezesPorPeriodo": 3, "cumpridasNaSemana": 1 } ],
  "respostas": { "deuCerto": "...", "travou": "...", "muda": "..." },
  "idioma": "pt-BR" }
```

Resposta 200:
```json
{ "sugestao": "Três caminhadas pesaram nesta semana. Que tal duas, com uma mais longa no sábado?",
  "ajustes": [ { "habito": "Caminhar 30 minutos", "vezesPorPeriodo": 2 } ] }
```
- `habitos` pode vir vazio (meta só com tarefas). Nesse caso `ajustes` vem vazio.
- `ajustes` pode vir vazio.
- A pessoa aceita ou ignora a sugestão. Nada muda sozinho.

## Subtemas de imagem (PROVISÓRIO; a lista que vale é a de `ImageSubthemes.swift`; última cópia em 28/12/2026)

| Área (`LifeArea`) | Subtemas (`<area>.<id>`) |
|---|---|
| `health_body` | `food` alimentação saudável · `movement` atividade física · `rest` descanso e sono · `energy` bem-estar e energia · `gym` academia e treino |
| `finances` | `savings` reserva e organização · `investing` investimentos · `freedom` liberdade · `business` negócio próprio · `car` carro e moto · `purchases` conquistas |
| `career` | `workspace` espaço de trabalho · `stage` palco e reconhecimento · `study` estudo e diploma · `team` equipe e liderança · `office` escritório e reuniões · `tech` tecnologia |
| `love` | `couple` casal · `romance` encontros · `wedding` casamento |
| `travel` | `beach` praia · `mountains` montanha · `cities` cidades · `adventure` aventura · `abroad` passaporte, mala e avião |
| `self_care` | `skincare` pele · `hair` cabelo e unhas · `style` roupa e estilo · `ritual` momento só meu · `selflove` amor-próprio |
| `family` | `children` filhos · `gathering` família reunida · `play` brincar · `care` cuidar de quem amamos · `baby` bebê e gravidez · `dogs` cachorro · `cats` gato · `friends` amigos |
| `home` | `own_home` casa própria · `decor` decoração · `garden` jardim · `order` organização · `renovation` reforma e mudança |
| `studies` | `languages` idiomas · `reading` leitura · `course` curso e faculdade · `exams` provas e concursos |
| `spirituality` | `meditation` meditação · `nature` natureza e silêncio · `gratitude` gratidão · `yoga` yoga · `calm` paz e emoções · `purpose` propósito e ajudar · `faith` fé (só quando a meta fala de fé) |
| `personal_growth` | `reading` leitura · `discipline` rotina e disciplina · `skills` novas habilidades · `confidence` confiança |
| `leisure` | `creativity` arte e criatividade · `music` música · `outdoors` ar livre · `cooking` cozinhar · `dance` dança · `photography` fotografia · `fun` shows, festas e diversão |
