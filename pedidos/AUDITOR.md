# Pedido atual ao Auditor (Lumea)

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 12/12/2026. **1ª passagem de segurança e privacidade (decisão 39).**

## Contexto

- **App:** Lumea, nome de trabalho. É um app iOS nativo (Swift/SwiftUI) com vision board, metas e visualizações em áudio. A dona, Vanessa, é advogada e não programa.
- **Pasta:** `C:\apps\vision-board`. Repositório privado: `vbmarcas/vision-board`.
- **Ler antes:**
  - `DECISOES.md` inteiro, sobretudo a 4 (segredos), a 36 (sem IA na 1.0), a 39 (esta revisão) e a 40 (instalação pelo Mac do namorado);
  - `docs/PERMISSOES_IOS.md` e `docs/copy/TEXTOS_ACESSOS.md`;
  - a skill: `C:\Users\vanes\.claude\skills\app-do-zero\`, sobretudo o que ela diz de dados, privacidade e envio à Apple.
- **Quem mais trabalha agora na mesma pasta:**
  - o Programador, na rodada 4d (assinatura no aparelho, `pedidos/PROGRAMADOR.md`);
  - o Redator, no texto de privacidade (`pedidos/REDATOR.md`).

## Regra principal: você só lê

- Não mude nenhum arquivo do repositório. Não faça commit, push nem `git checkout`, e não rode nada que escreva no GitHub.
- A única coisa que você grava é o relato.
- Pode rodar comandos de leitura: `git log`, `git grep`, `gh api` só para ler, e os testes do Core com uma pasta de compilação sua: `powershell -NoProfile -ExecutionPolicy Bypass -File ..\ferramentas\swift.ps1 test --scratch-path ../.tmp/build-auditor`, de dentro de `Core`.
- Se encontrar um segredo de verdade, **não o copie para o relato**. Diga o arquivo, o commit e o tipo, com os 4 primeiros caracteres no máximo.

## O que revisar

### A1 · Segredos

- Na árvore atual e em **todo o histórico do git**, de todos os ramos, inclusive `app` e `claude/servidor-ia-*`. Procure chaves privadas, `.p8`, `.p12`, certificados, tokens (GitHub, Apple, Cloudflare, ElevenLabs, Anthropic, OpenAI), senhas e e-mails ou dados pessoais.
- O `.gitignore` cobre o que deveria? Inclua o arquivo local da equipe da Apple do item 27 (`App/Config/Equipe.xcconfig.local`).
- `server/` (servidor da IA parado) e `App/ForaDoApp/`: algo ali ainda vai para o app ou guarda segredo?

### A2 · Dados no aparelho

- Onde o app guarda metas, planos, murais e gravações (`App/Lumea/App/Storage.swift`, App Group do widget).
- Proteção de arquivo do iPhone (Data Protection): qual classe está em uso, e qual seria a certa? O widget precisa ler com o iPhone bloqueado?
- O backup do iCloud do aparelho leva esses dados? É isso o que se quer?
- Algum `print` ou registro (log) escreve texto da pessoa?

### A3 · Permissões e regras da Apple

- `Lumea.entitlements`, `LumeaWidget.entitlements` e as chaves de uso do `App/project.yml`. Cada permissão é a mínima necessária? Cada texto de aviso é verdadeiro?
- **Manifesto de privacidade (`PrivacyInfo.xcprivacy`):** existe? A Apple exige razões declaradas para certas funções (UserDefaults, data de arquivo, espaço em disco e outras). Liste quais o app e o widget usam e o que falta declarar.
- Nada que contorne regra da Apple: pagamento fora da Apple, links externos de compra, recursos escondidos.

### A4 · Rede e entradas

- O app faz alguma chamada de rede na 1.0? `AIRuntime.swift` com `LUMEA_IA_BASE` vazio fica de fato desligado?
- Os links `lumea://` (widgets e notificações): um link estranho pode quebrar o app ou abrir algo que não deveria?

### A5 · Loja e assinatura

- StoreKit 2: o app só libera o plano pago com transação verificada pela Apple (`VerificationResult`)?
- As marcas de demonstração (`LUMEA_DEMO`, `PERSONAL`) podem liberar o pago numa versão de loja (Release)?
- Os links de Termos e Privacidade (`StoreConfig.swift`) ainda são provisórios: anote para a rodada 5.

### A6 · Frases de privacidade

- A frase da aba Você ("O texto das suas metas fica só no seu iPhone.") é literalmente verdadeira hoje?
- Se o Redator já tiver entregado `docs/copy/POLITICA_PRIVACIDADE.md` e `docs/copy/PRIVACIDADE_LOJA.md`, confira cada frase contra o código. Se não, deixe para a 2ª passagem.

### A7 · GitHub e contas

- Pelo `gh api`, só leitura: o repositório é privado? Quem tem acesso? Os workflows (`.github/workflows/`) usam permissões mínimas no `GITHUB_TOKEN`? As ações de terceiros estão fixadas por versão? Há algum segredo cadastrado no repositório (só os nomes)?
- O que não dá para ver daqui vira recomendação ao dono, por exemplo a verificação em duas etapas na conta Apple do namorado e na conta GitHub.

## Entrega

- **Grave o relato em `C:\apps\vision-board\.relatos\auditor-1.md`** e diga o caminho completo.
- Comece com 5 linhas em português simples para a Vanessa: está seguro hoje? O que é urgente?
- Depois, uma tabela de achados. Cada achado traz:
  - gravidade: **alta** (precisa corrigir antes de instalar no iPhone dela), **média** (antes de mandar à Apple) ou **baixa** (melhoria);
  - o arquivo e a linha;
  - o que está errado, em uma frase sem jargão;
  - a correção sugerida para o Programador;
  - o custo: pequeno, médio ou grande.
- No fim, a lista do que você não conseguiu verificar e por quê.
- Resposta ao Gerente: "feito" / "travado em X" / "parei em N%: falta X".

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal em lugar nenhum, nem no relato.
- Nada de sugerir correção que contorne regra da Apple.
