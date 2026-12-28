# Instalar o Lumea no iPhone da Vanessa

Guia para instalar o app no iPhone da Vanessa pelo seu Mac, com cabo, usando a sua conta paga de desenvolvedor da Apple (decisão 40).
- Não precisa saber programar: é só seguir um passo de cada vez.
- A primeira vez leva cerca de 1 hora, quase toda esperando o Xcode baixar. As próximas levam uns 5 minutos.
- Nada daqui gasta dinheiro. A assinatura que aparece dentro do app é de teste: nenhuma cobrança de verdade.

## 1. O que instalar no Mac (só na primeira vez)

1. Abra a App Store do Mac, procure **Xcode** e instale. É grátis e grande (cerca de 10 GB). Se a App Store disser que o macOS é antigo demais, atualize o macOS primeiro (Ajustes do Sistema > Geral > Atualização de Software).
2. Abra o Xcode uma vez. Aceite os termos e deixe ele terminar de instalar os componentes. Se ele perguntar quais plataformas baixar, marque **iOS**.
3. Abra o **Terminal** (Spotlight: aperte ⌘ + espaço, digite "Terminal" e aperte Enter).
4. Instale o Homebrew, se ainda não tiver: entre em https://brew.sh, copie o comando da página, cole no Terminal e aperte Enter. Ele pede a senha do Mac.
5. No Terminal, rode: `brew install xcodegen`

## 2. Entrar com a sua conta da Apple no Xcode (só na primeira vez)

1. No Xcode, abra o menu **Xcode > Ajustes** (Settings).
2. Vá na aba **Contas** (Accounts).
3. Clique no **+** embaixo, escolha **Apple ID** e entre com a conta da Apple que tem a assinatura paga de desenvolvedor.
4. Confira: na lista de equipes (Team) deve aparecer o seu nome **sem** a palavra "Personal Team". Se só aparecer "Personal Team", essa conta não é a paga.
5. Ache o **código da equipe** (Team ID): entre em https://developer.apple.com, clique em **Conta** (Account) e depois em **Detalhes da assinatura** (Membership details). São 10 letras e números, como ABCDE12345. Deixe anotado.

## 3. Baixar o código do app

O código fica num repositório privado do GitHub. Escolha um dos dois jeitos.

**Jeito A, mais simples: a Vanessa manda o zip.**
1. A Vanessa entra no repositório no GitHub, clica em **Code > Download ZIP** e manda o arquivo para você.
2. Dê dois cliques no zip para abrir. Vai aparecer uma pasta (por exemplo `vision-board-main`).
3. Arraste essa pasta para a sua pasta pessoal ou para a Mesa (Desktop).

**Jeito B: a Vanessa convida você no GitHub.**
1. Você precisa de uma conta no GitHub (grátis, em https://github.com).
2. A Vanessa abre o repositório, vai em **Settings > Collaborators > Add people** e convida você.
3. Aceite o convite que chega no seu e-mail.
4. Instale o **GitHub Desktop** (https://desktop.github.com), entre com a sua conta e escolha **Clone a repository**, depois o repositório `vision-board`.

## 4. Rodar o script de preparação

1. No Terminal, digite `cd ` (com um espaço no fim), arraste a pasta do projeto do Finder para dentro do Terminal e aperte Enter.
2. Rode: `bash App/scripts/preparar_mac.sh`
3. Se ele disser que falta alguma coisa, faça o que ele mostra e rode o script de novo. Ele não instala nada sozinho.
4. Quando ele pedir o **código da equipe**, cole o código do passo 2 e aperte Enter. Ele guarda o código num arquivo só seu (`App/Config/Equipe.xcconfig.local`), que não vai para o GitHub.
5. No fim, o script abre o projeto no Xcode.

## 5. Preparar o iPhone da Vanessa (só na primeira vez)

1. Ligue o iPhone no Mac com o cabo.
2. Desbloqueie o iPhone. Se aparecer **"Confiar neste computador?"**, toque em **Confiar** e digite o código do iPhone.
3. No iPhone, abra **Ajustes > Privacidade e Segurança > Modo de Desenvolvedor** (fica lá embaixo da tela). Se a opção ainda não aparecer, faça primeiro o passo 6 uma vez: o Xcode faz ela aparecer.
4. Ligue o **Modo de Desenvolvedor**. O iPhone pede para reiniciar: toque em **Reiniciar**.
5. Depois que ele religar, desbloqueie e toque em **Ativar** no aviso. Digite o código do iPhone.

## 6. Instalar o app

1. No Xcode, no alto da janela, clique no nome do esquema (ao lado do ▶) e escolha **Lumea no iPhone**.
2. Logo ao lado, clique no aparelho e escolha o **iPhone da Vanessa** (fica em "iOS Device", com o nome dela).
3. Na primeira vez, o Xcode prepara o iPhone ("Preparing…", "Copying shared cache…"). Isso pode levar de 5 a 15 minutos: espere terminar, com o iPhone desbloqueado e no cabo.
4. Aperte o **▶** (Run), ou ⌘ + R.
5. Se o Mac pedir a senha para o "codesign" usar a chave, digite a senha **do Mac** e clique em **Sempre permitir**. Ele pode pedir mais de uma vez.
6. O app abre sozinho no iPhone. A Vanessa vê o Lumea como uma pessoa nova: boas-vindas, primeira meta e plano.
7. Pode tirar o cabo. O app fica no iPhone e abre normalmente pelo ícone, sem o Mac.

## 7. Erros mais comuns

**"The app identifier "com.vbmarcas.lumea" cannot be registered to your development team"** (identificador já em uso)
1. Abra o arquivo `App/Config/Equipe.xcconfig.local` com o TextEdit (botão direito > Abrir com > TextEdit).
2. Nas duas últimas linhas, apague as duas barras `//` do começo.
3. Nas duas linhas, troque `vbmarcas` pelo mesmo nome seu (só letras minúsculas e números, por exemplo `joaosilva`).
4. Salve, feche o Xcode e rode o script de novo (`bash App/scripts/preparar_mac.sh`). Depois aperte ▶.

**"Device is not registered" / "No profiles for … were found"** (aparelho não registrado)
1. Confira se o iPhone está no cabo, desbloqueado e escolhido no alto do Xcode.
2. Clique no nome do projeto (Lumea, no alto da coluna da esquerda), escolha o alvo **Lumea** e a aba **Signing & Capabilities**.
3. Se aparecer um botão **Register Device** ou **Try Again**, clique nele.
4. Confira se o campo **Team** mostra a sua equipe paga (não "Personal Team").
5. Aperte ▶ de novo.

**"App Groups" ou "group.com.vbmarcas.lumea" em vermelho**
1. Na mesma aba **Signing & Capabilities** do alvo **Lumea**, em **App Groups**, clique na setinha de atualizar (↻) ou em **Try Again**.
2. Faça o mesmo no alvo **LumeaWidget**.
3. Se continuar vermelho: no site developer.apple.com, em **Certificates, Identifiers & Profiles > Identifiers**, escolha **App Groups** no menu da direita, clique no **+** e crie o grupo com o nome que aparece no Xcode (`group.com.vbmarcas.lumea`, ou o seu, se você trocou). Volte ao Xcode e aperte ▶.

**"iCloud" ou "Sign in with Apple" em vermelho, ou "Provisioning profile doesn't include the iCloud / applesignin…"** (a conta do app, desde a rodada 9)
1. Na aba **Signing & Capabilities** do alvo **Lumea**, confira se **Sign in with Apple** e **iCloud** aparecem, com **CloudKit** marcado.
2. Em iCloud, se o espaço `iCloud.com.vbmarcas.lumea` estiver em vermelho, clique em ↻. Se não resolver, clique no **+** e crie com esse nome (ou o seu, se você trocou o identificador). Aperte ▶.
3. O Xcode só registra isso se a sua conta for a titular ou de administrador na equipe.
4. **Não deu mesmo? Instale sem a parte da conta:** abra `App/Config/Equipe.xcconfig.local` e, no fim, cole as duas linhas abaixo. Salve e rode o script de novo. A linha "Sua conta" some em Você, e o resto funciona igual.
   ```
   LUMEA_ENTITLEMENTS = Lumea/LumeaSemConta.entitlements
   LUMEA_ICLOUD =
   ```

**"Untrusted Developer" / "Desenvolvedor não confiável"** (no iPhone, ao abrir o app)
1. No iPhone, abra **Ajustes > Geral > VPN e Gerenciamento de Dispositivos**.
2. Toque no seu nome (em "App de Desenvolvedor") e em **Confiar**.
3. Abra o app de novo.

**"Developer Mode disabled"** (Modo de Desenvolvedor desligado)
1. Faça o passo 5 (itens 3 a 5): ligar o Modo de Desenvolvedor e reiniciar o iPhone.

**"iOS … is not supported by this version of Xcode"** / "Failed to prepare device" (iOS mais novo que o Xcode)
1. Atualize o Xcode pela App Store (aba Atualizações).
2. Se a App Store pedir, atualize antes o macOS.
3. Abra o Xcode, espere ele preparar o iPhone de novo e aperte ▶.

**"Signing for "Lumea" requires a development team"**
1. Rode o script de novo (`bash App/scripts/preparar_mac.sh`) e cole o código da equipe quando ele pedir.

**O iPhone está bloqueado ("device is locked")**
1. Desbloqueie o iPhone e aperte ▶ de novo.

## 8. Instalar uma versão nova

1. Pegue o código novo:
   - **Jeito A (zip):** a Vanessa manda o zip novo. Abra e use a pasta nova. Na primeira vez nessa pasta, o script vai pedir de novo o código da equipe.
   - **Jeito B (GitHub Desktop):** abra o GitHub Desktop e clique em **Fetch origin** e depois em **Pull origin**.
2. Rode o script de novo: `bash App/scripts/preparar_mac.sh`
3. No Xcode, escolha **Lumea no iPhone** e o iPhone da Vanessa e aperte ▶.
4. O app novo entra por cima do antigo. As metas e os murais que a Vanessa já criou continuam lá.
5. Para testar o início de novo, não apague o app: ele só voltaria pelo Mac. No Lumea, abra **Você > Ferramentas de teste > Começar do zero (teste)**. Ele apaga as metas, os murais e as fotos que estão no app e abre como no primeiro dia. As fotos do iPhone não mudam.

## 9. Quanto tempo o app dura no iPhone

- Com a conta paga, o app instalado assim funciona por **até 1 ano**.
- Quando vencer, o app para de abrir. Basta ligar o iPhone no Mac e fazer o passo 6 de novo: os dados continuam lá.
- Se você instalar uma versão nova antes disso (passo 8), o prazo de 1 ano recomeça.

## Para quem programa (detalhes)

- **Instalar pelo Terminal:** na primeira vez da rodada 9, use `xcodebuild … -allowProvisioningUpdates`. Sem isso, o Xcode não registra o login com a Apple nem o iCloud, e a montagem para com erro de perfil.
- **Conta (rodada 9):** login com a Apple e iCloud ficam em `App/Lumea/Lumea.entitlements`; o nome do espaço vem de `LUMEA_ICLOUD` (`Assinatura.xcconfig`). No simulador (Debug, sem assinatura) ele é vazio e a conta não aparece. Na loja, o esquema do CloudKit precisa ir para a produção: `docs/loja/PASSO_A_PASSO.md`, passo 3.
- **Assinatura:** aberto pelo Xcode, vale a loja de teste local. Aberto pelo ícone, a versão de teste mostra os preços previstos e faz uma compra de mentira. As situações (teste grátis, cancelada, pagamento com problema) ficam em Você > Ferramentas de teste.
- **Fotos das telas:** `bash App/scripts/fotos_das_telas.sh` abre as telas novas no simulador, com dados de demonstração, e guarda uma foto de cada uma em `telas/` (fora do git). O topo do script diz como mandar para o Gerente num ramo só delas.
- O esquema **Lumea no iPhone** roda na configuração **Personal** (otimizada), com a loja de teste `Lumea.storekit` e sem os dados de demonstração. A demonstração liga marcando o argumento `-demo` em Product > Scheme > Edit Scheme > Run > Arguments.
- A assinatura automática fica em `App/Config/Assinatura.xcconfig` (Personal e Release). O Debug continua sem assinatura, para o simulador e o Mac do GitHub.
- A equipe e, se preciso, o identificador vêm de `App/Config/Equipe.xcconfig.local`. O modelo é `App/Config/Equipe.xcconfig.exemplo`. O `.local` fica fora do git (`**/*.xcconfig.local`).
