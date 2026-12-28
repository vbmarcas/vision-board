# Do app pronto à App Store, passo a passo

Gerente, 28/12/2026 (rodada 9, decisão 55). Para o namorado da Vanessa, que é o titular da conta da Apple, com ela ao lado.

- O app já está programado. O que está aqui só o titular da conta consegue fazer, porque pede a senha dele, dados do banco ou aceite de contrato.
- **Ninguém manda senha, código ou dado de banco pelo chat**, e nada disso vai para o GitHub.
- Os nomes entre parênteses são os do site em inglês. Se algum mudou, vale o que estiver no site.
- Fontes: páginas da Apple lidas em 23/12/2026 (regras de revisão com data de 16/10/2026, assinaturas, apagar conta, TN3194 e requisitos futuros).

## 1. Contrato, impostos e banco (uma vez só; leva alguns dias)

Sem isto a assinatura não vende, nem em teste pelo TestFlight. É o que mais demora: vale começar por aqui.

1. Entre em https://appstoreconnect.apple.com com a conta de desenvolvedor.
2. Abra **Negócios (Business) > Acordos (Agreements)**.
3. Na linha **Apps pagos (Paid Apps)**, abra os termos, leia e aceite. A Apple pode pedir a verificação em duas etapas.
4. Preencha os formulários de **impostos (Tax)**.
5. Cadastre a **conta bancária (Bank Accounts)**. O nome do titular tem de ser igual ao do banco.
6. Espere o acordo ficar **Ativo (Active)**.

## 2. Instalar pelo Xcode e criar a conta de teste

1. Instale no iPhone da Vanessa como sempre (`App/INSTALAR_NO_IPHONE.md`). Na primeira vez, o Xcode registra sozinho o login com a Apple e o espaço no iCloud (`iCloud.com.vbmarcas.lumea`).
2. No app: **Você > Sua conta > Continuar com a Apple**. Crie uma meta e espere aparecer "Tudo guardado no seu iCloud".

## 3. Ligar o iCloud da versão da loja (não pular)

O iCloud tem dois ambientes: o de teste e o de verdade. O app da loja usa o de verdade, que começa vazio, **e sem este passo a conta não guarda nada**.

1. Faça antes o passo 2 com **uma foto sua dentro do app** (Você > Suas fotos), para os dois tipos de registro existirem: `Pacote` e `Foto`.
2. Entre em https://icloud.developer.apple.com e abra o banco `iCloud.com.vbmarcas.lumea`.
3. Escolha **Implantar mudanças do esquema na produção (Deploy Schema Changes)** e confirme.

## 4. Criar o app na loja

Em **Apps > + > Novo app (New App)**:

| Campo | O que pôr |
|---|---|
| Plataforma | iOS |
| Nome | o nome definitivo (até 30 letras). "Lumea" sozinho já está ocupado: precisa de um complemento |
| Idioma principal | Português (Brasil) |
| Identificador (Bundle ID) | `com.vbmarcas.lumea` |
| SKU | `lumea` |

## 5. Criar as duas assinaturas

Em **Monetização > Assinaturas (Subscriptions)**:

1. Crie o grupo **Lumea completo**, com o nome em português e em inglês (Lumea full).
2. Crie as duas. **Os códigos têm de ser exatamente estes**, senão o app não acha os preços:

| | Anual | Mensal |
|---|---|---|
| Código (Product ID) | `com.vbmarcas.lumea.anual` | `com.vbmarcas.lumea.mensal` |
| Duração | 1 ano | 1 mês |
| Brasil | R$ 129,90 | R$ 24,90 |
| Estados Unidos | US$ 39,99 | US$ 7,99 |
| Oferta inicial | **Grátis por 1 semana** (Introductory Offer > Free > 1 week), para quem nunca assinou | nenhuma |
| Nome em português | Anual | Mensal |
| Nome em inglês | Yearly | Monthly |
| Descrição em português | Murais novos todo dia, para todas as metas | igual |
| Descrição em inglês | New boards every day, for all your goals | igual |

3. Na ordem do grupo (Edit Order), deixe a **Anual** em cima.
4. Em cada uma, suba uma foto da tela da assinatura (Review Screenshot).
5. Recomendado: ligue o **prazo de tolerância (Billing Grace Period)** de 16 dias. Quem teve o cartão recusado continua usando enquanto a Apple tenta de novo; o app já mostra o aviso.

## 6. Preencher a ficha

- **Textos, palavras-chave e fotos:** `docs/copy/LOJA_1_0.md`.
- **Categoria:** Estilo de vida; secundária, Produtividade.
- **Privacidade do app:** "Não, não coletamos dados". O motivo de cada resposta está em `docs/copy/PRIVACIDADE_LOJA.md`.
- **Endereço da política e do suporte:** as páginas geradas por `site/gerar_site.py`, depois de publicadas.
- **Classificação etária:** responda a verdade, pergunta por pergunta. O app não tem violência, sexo, apostas, drogas, conversa entre pessoas, conteúdo publicado por usuários, anúncios nem internet aberta. Tem metas de treino, sono e alimentação, sem orientação médica.
- **Países:** começar só com **Brasil e Estados Unidos** (decisão 29). Para vender na União Europeia, a Apple mostra o endereço, o telefone e o e-mail do vendedor na loja.
- **Fotos da loja:** o tamanho obrigatório muda com o tempo. Confira na página de fotos; tirar no iPhone Pro e no Pro Max cobre os dois.

## 7. Conferir e mandar

1. Na pasta do projeto: `python3 App/scripts/pronto_para_loja.py`. Só siga com **0 faltando**.
2. No Xcode, esquema **Lumea no iPhone**: **Product > Archive** e depois **Distribute App > App Store Connect**. O Archive usa a versão da loja, sem as ferramentas de teste.
3. No App Store Connect, aba **TestFlight**, ponha a Vanessa como testadora interna. Ela instala pelo app TestFlight, sem cabo. **Compras no TestFlight não são cobradas.**
4. Teste no TestFlight: criar conta, trocar de aparelho, assinar, cancelar e apagar a conta. É ele que usa o iCloud de verdade (passo 3).
5. Na página da versão, inclua **as duas assinaturas** junto (a primeira assinatura só é revisada com uma versão do app) e cole as notas de `NOTAS_DO_REVISOR.md`.
6. Envie para revisão. Escolha **lançar manualmente**, para vocês decidirem o dia.

## Se a Apple recusar

| O que disserem | O que fazer |
|---|---|
| 5.1.1(v), apagar a conta | O caminho é Você > Sua conta > Apagar conta. Mande um vídeo curto da tela |
| Pedirem para revogar o login da Apple pelo app | A nota técnica TN3194 aceita, para quem não tem servidor, apagar os dados e mostrar o caminho nos Ajustes, que é o que o app faz. Se insistirem, dá para ligar um servidor pequeno só para isso (o repositório já tem um pronto em `server/`, sem uso) |
| 2.1, não acharam a assinatura | Você > cartão da assinatura > Ver os planos |
| 5.2.3 ou menção ao Pinterest | O guia ensina só o "Baixar imagem" do próprio Pinterest e pede imagens próprias ou que a pessoa tenha direito de guardar |

## Para a Vanessa decidir (jurídico)

- **ECA Digital (Lei 15.211/2025).** O app é para adultos e não tem anúncio, compra por sorteio nem contato entre pessoas. Hoje a Apple só bloqueia, no Brasil, apps com classificação 18+. Se vale algum cuidado a mais, é avaliação sua.
- **Política de privacidade:** o texto está em `App/Lumea/Resources/Legal/politica-pt.txt` e `politica-en.txt`. É o mesmo no app e no site. Mudou ali, muda nos dois.
