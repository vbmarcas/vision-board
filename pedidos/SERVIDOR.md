# Pedido atual ao Programador do servidor (IA)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.

Atualizado: 11/12/2026. Rodada 1 do servidor.

## Contexto

- **App:** Lumea (decisão 28), um app iOS de vision board, metas e visualizações.
- **Seu trabalho:** o servidor pequeno que guarda a chave da IA e atende às três ferramentas da 1.0. O app nunca fala direto com o provedor da IA.
- **Regra da dona:** "As chaves de API deverão ficar protegidas no backend."
- **Ler antes:**
  - `DECISOES.md`, sobretudo da 26 à 33;
  - **`docs/IA_CONTRATO.md`**: o contrato. O programador do app segue o mesmo arquivo, em paralelo;
  - `docs/GUIA_ESTILO_VISUALIZACOES.md` §7, só o tom;
  - `docs/ESTRUTURA_DO_APP.md`, nas partes "A IA ajuda a montar o plano" e "Murais prontos";
  - a skill do método: `C:\Users\vanes\.claude\skills\app-do-zero\references\desenvolvimento.md`;
  - **a skill `claude-api`** (chame com a ferramenta Skill) **antes de escrever qualquer chamada à IA**. Não escreva a chamada de memória.

Dono: "quero fazer com a IA, mesmo que demore mais para desenvolver" (11/12/2026).

## Tecnologia (padrão do Gerente)

- **Cloudflare Workers em TypeScript.** O plano grátis cobre o começo, e a chave fica como segredo do Worker.
- **IA: Claude, pelo SDK oficial da Anthropic** (`@anthropic-ai/sdk`).
  - O modelo vem de uma variável `MODELO`. O padrão é o que a skill `claude-api` recomendar.
  - Saída em JSON validada contra o formato do contrato.
- **Testes:** Vitest, rodando no Windows (Node 24 instalado), com a IA **falsa**. Nenhum teste automático gasta dinheiro.

## Itens

### S1 · Projeto `server/`

- `package.json`, `tsconfig.json`, `wrangler.toml` (sem segredo nenhum) e `server/README.md` curto: como rodar os testes e como a Vanessa põe a chave.
- **Chave local** só em `server/.dev.vars`, que já está no `.gitignore`.
- **Chave de produção:** `wrangler secret put`, digitada pela Vanessa. Nunca no chat, nunca no código.

### S2 · As três rotas do contrato

- `POST /v1/plano`, `/v1/mural` e `/v1/revisao`.
- Validação da entrada (tamanhos e ids da lista de subtemas).
- **Validação da saída da IA:** saída fora do formato tenta de novo 1 vez. Se falhar de novo, devolve 503 e o app usa o plano B.
- Os códigos de erro seguem a tabela do contrato.

### S3 · Instruções da IA

- Em arquivos próprios: `server/prompts/plano.md`, `mural.md` e `revisao.md`.
- Seguem as "Regras que valem para todas as respostas" do contrato:
  - linguagem neutra e espiritualista;
  - afirmações na 1ª pessoa e no presente;
  - os cuidados de saúde e de dinheiro;
  - a `recusa`;
  - o subtema `faith` só quando a meta falar de fé.
- **Respostas em PT-BR e EN** conforme o pedido. Marque PROVISÓRIO: o Redator revisa o tom depois.

### S4 · Proteções

- **Limites por instalação** conforme o contrato:
  - 30 chamadas por dia;
  - 1 `mural` na vida da instalação no grátis.
  - Escolha onde contar (Durable Object ou KV) e explique no relato.
- **App Attest:** verifica o atestado e a asserção da Apple no `X-Lumea-Atestado`.
  - Escreva atrás de uma chave `EXIGIR_ATESTADO`, ligada em produção e desligada nos testes locais.
  - Se travar, relate "travado em App Attest" e entregue o resto.
- **Assinatura:** verifica a transação assinada do StoreKit (JWS, cadeia de certificados da Apple) no `X-Lumea-Assinatura`.
  - Vale para `/v1/revisao` e para os murais depois do 1º.
  - Assinatura em período de teste conta como paga.
- **Nada do conteúdo em log:** só a rota, o código, o tempo e os tokens gastos.

### S5 · Testes e custo

- Testes com a IA falsa para:
  - formatos de entrada e de saída;
  - cada código de erro (400, 401, 402, 422, 429, 503);
  - idioma;
  - recusa;
  - o subtema `faith` bloqueado sem menção de fé;
  - o limite diário.
- **Script `npm run teste-real`:**
  - só roda com chave em `.dev.vars`;
  - faz 3 metas de exemplo + 1 mural + 1 revisão;
  - mostra os tokens e o **custo estimado por pessoa no onboarding** (3 planos + 1 mural).
  - Não rode sem a chave: a Vanessa cria a conta depois. Deixe pronto.

## Prova e relato

- Rode `npm test` e cole o resumo.
- Mostre exemplos de resposta da IA falsa para as 3 rotas.
- Diga o que ficou "só com conta real": deploy, teste-real e atestado verdadeiro.
- **Commits** pequenos em português, no seu ramo. Sem push: o Gerente revisa e junta na main.
- **Resposta ao Gerente:** "feito" / "travado em X" / "parei em N%: falta X", com as dúvidas.

## Teto desta rodada

Itens S1 a S5 e parar. Não faça deploy: ele precisa da conta Cloudflare da Vanessa, que ainda não existe.

## Não mexer

- Tudo fora de `server/`. O app (`App/`, `Core/`) é de outro programador. `docs/`, `DECISOES.md`, `DIARIO.md` e `pedidos/` são do Gerente.
- **Mudança no contrato:** peça no relato e não mude por conta própria.

## Esperando a dona

1. Criar a conta na Anthropic (console) e a chave da IA, colocada por ela.
2. Criar a conta na Cloudflare.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
