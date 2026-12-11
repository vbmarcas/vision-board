# Servidor da IA do Lumea

Um servidor pequeno (Cloudflare Workers, TypeScript) que guarda a chave da IA e atende às três ferramentas da 1.0. O app nunca fala direto com o provedor da IA. O contrato está em [`docs/IA_CONTRATO.md`](../docs/IA_CONTRATO.md).

| Rota | Ferramenta | Plano |
|---|---|---|
| `POST /v1/plano` | Transformar a meta em plano | Grátis |
| `POST /v1/mural` | Murais prontos | 1º grátis; depois, pago |
| `POST /v1/revisao` | Revisão guiada | Pago |

## Rodar os testes (não gasta nada)

No PowerShell, dentro da pasta `server`:

```powershell
npm install
```

```powershell
npm test
```

Os testes usam uma IA falsa e uma "Apple falsa". Nenhum teste automático chama a IA de verdade.

## A chave da IA

A chave **nunca** vai para o repositório nem para o chat (decisão 4).

**No computador (para o `teste-real`):** crie o arquivo `server/.dev.vars` (ele já está no `.gitignore`) com estas linhas, colando a chave criada no console da Anthropic:

```
ANTHROPIC_API_KEY=cole-a-chave-aqui
EXIGIR_ATESTADO=false
```

Depois rode `npm run teste-real`. Ele **gasta centavos de verdade**: faz 3 planos, 1 mural e 1 revisão, e mostra os tokens e o custo estimado por pessoa no onboarding. Sem a chave, ele para logo no começo e avisa.

**Na Cloudflare (produção):** a Vanessa digita a chave quando o comando pedir:

```powershell
npx wrangler login
```

```powershell
npx wrangler secret put ANTHROPIC_API_KEY
```

## Teto de gasto na conta da Anthropic

Além dos limites do servidor, ponha um teto de gasto mensal na própria conta da Anthropic. Assim, nem um erro no servidor passa do valor escolhido:

1. Entre no console da Anthropic (<https://platform.claude.com>) com a conta do Lumea.
2. Abra **Settings → Limits** (o nome do menu pode mudar um pouco).
3. Defina o limite de gasto mensal (*spend limit*) e ligue o aviso por e-mail perto do limite.

Quando o teto da conta é atingido, a IA para de responder, e o app usa o plano B.

## Raízes da Apple (para o App Attest e a assinatura)

O servidor confere o App Attest e a assinatura do StoreKit até as raízes públicas da Apple. Elas já estão no código, em `src/raizes.ts`, e não são segredo:

- **Apple App Attestation Root CA**: baixada do link da documentação do App Attest. A Apple não publica a impressão digital dela.
- **Apple Root CA - G3**: a impressão digital SHA-256 é igual à publicada pela Apple (<https://support.apple.com/en-us/126047>).

O teste `test/raizes.test.ts` trava se alguma delas mudar.

Para trocar uma raiz sem deploy de código, preencha o segredo correspondente. Quando preenchido, ele tem prioridade:

```powershell
Get-Content Apple_App_Attestation_Root_CA.pem -Raw | npx wrangler secret put APPLE_RAIZ_APP_ATTEST
```

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("AppleRootCA-G3.cer")) | npx wrangler secret put APPLE_RAIZ_G3
```

## Limites conhecidos

- **App Attest sem desafio de uso único:** o atestado assina um texto fixo por instalação, e não um desafio novo pedido ao servidor. Na 1.0 isso foi aceito (rodada 1b). Quem copiar o atestado de outra pessoa não consegue usar, porque toda chamada exige uma asserção assinada pela chave do Secure Enclave daquele iPhone, com um contador que só sobe.
- **Assinatura:** uma transação válida copiada de um iPhone para outro continua valendo até vencer. O App Attest reduz esse risco, porque a cópia precisa sair do app verdadeiro.

## Configuração (`wrangler.toml`, sem segredos)

| Variável | Padrão | O que é |
|---|---|---|
| `MODELO` | `claude-opus-5-5` | Modelo da IA; troca sem mexer no código |
| `ESFORCO` | `medium` | Quanto a IA pensa (`low` a `max`); afeta custo e tempo |
| `EXIGIR_ATESTADO` | `true` | App Attest obrigatório. Só `false` desliga (testes locais) |
| `APPLE_APP_ID` | vazio | `<TEAM ID>.<bundle id>` do app |
| `APPLE_BUNDLE_ID` | vazio | bundle id do app |
| `APP_ATTEST_ACEITAR_DESENVOLVIMENTO` | `false` | Aceita chaves do App Attest de desenvolvimento (Xcode) |
| `STOREKIT_AMBIENTES` | `Production,Sandbox` | Sandbox é o do TestFlight e da revisão da Apple |
| `STOREKIT_PRODUTOS` | vazio | Ids dos produtos de assinatura aceitos (vazio = qualquer um do app) |
| `LIMITE_DIA` | `30` | Chamadas por instalação por dia (UTC) |
| `LIMITE_MURAL_GRATIS` | `1` | Murais grátis na vida da instalação |
| `LIMITE_GLOBAL_DIA` | `3000` | Chamadas por dia (UTC) no servidor inteiro, todas as pessoas juntas (PROVISÓRIO) |
| `TEMPO_TOTAL_MS` | `25000` | Tempo do servidor por chamada, com a 2ª tentativa; o app desiste em 30 s |

## Comandos

| Comando | O que faz |
|---|---|
| `npm test` | Testes com a IA falsa |
| `npm run tipos` | Confere os tipos do TypeScript |
| `npm run montar` | Monta o Worker sem publicar (não precisa de conta) |
| `npm run teste-real` | Chama a IA de verdade (precisa de `.dev.vars`) |
| `npm run dev` | Servidor local em `http://localhost:8787` (precisa de `.dev.vars`) |

O deploy (`npx wrangler deploy`) espera a conta da Cloudflare da Vanessa e o OK do Gerente.

## Onde está cada coisa

- `src/servidor.ts`: as rotas, na ordem 400 → 401 → 402 → 429 (instalação) → 429 (teto global) → IA.
- `src/contrato.ts`: formatos do contrato e a lista de subtemas.
- `src/ia.ts`: a IA de verdade (SDK oficial da Anthropic) e a falsa.
- `prompts/*.md`: as instruções da IA (PROVISÓRIO; o Redator revisa o tom).
- `src/limites.ts`: limites por instalação, num Durable Object por instalação, e o teto global, num Durable Object único.
- `src/raizes.ts`: as raízes públicas da Apple.
- `src/atestado.ts` e `src/assinatura.ts`: App Attest e assinatura do StoreKit.
- Log: só rota, código, tempo e tokens. Nunca o texto da pessoa nem o da IA.
