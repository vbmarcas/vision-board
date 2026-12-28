# Rótulo de privacidade da loja (App Store Connect)

Redator, 12/12/2026. **Para o Auditor conferir.** Cada resposta tem o motivo tirado do código lido hoje. Se o código mudar, a tabela muda.

## O que mudou na rodada 9 (28/12/2026, decisão 55): a conta opcional

A resposta continua **"Dados não coletados"**. O motivo, com a conta ligada:

| Dado | Para onde vai | Por que não é "coletado" |
|---|---|---|
| Metas, planos, marcações, murais e escolhas | iCloud da própria pessoa (`CloudKitAccount.swift`, `privateCloudDatabase`, zona `Lumea`) | O banco privado do CloudKit só abre com a conta dela. Nós não temos acesso, e não há servidor nosso |
| Cópias das fotos (até 1600 px, sem localização) | O mesmo lugar, e só com "Guardar também as minhas fotos" ligado | Idem |
| Código da pessoa no "Iniciar Sessão com a Apple" | Só o iPhone dela (`Application Support/Conta/conta.json`) | O app não pede nome nem e-mail (`requestedScopes = []`) e não manda esse código a ninguém |

- **Se um dia houver servidor nosso** (por exemplo, para revogar o login da Apple), esta tabela muda antes.
- Os pontos 2 e 4 da seção 4 abaixo são de antes da conta: o banco do app segue só no iPhone, e quem usa o iCloud é o `CloudKitAccount`.

## Resposta de fato: **"Dados não coletados" (Data Not Collected)**

Pela definição da Apple, "coletar" é enviar dados para fora do aparelho de um jeito que o desenvolvedor ou parceiros possam acessar. Nada do app faz isso.

## 1. Pergunta de entrada

| Pergunta | Resposta | Motivo (código) |
|---|---|---|
| Você ou seus parceiros terceiros coletam dados deste app? | **Não** | `Storage.swift`: banco local (SwiftData), `cloudKitDatabase: .none`. Nenhuma chamada de rede com dados do usuário (ver pontos 3 e 4). |
| URL da política de privacidade | **Obrigatória** | `docs/copy/POLITICA_PRIVACIDADE.md`. Hoje o app aponta para um endereço de exemplo: trocar antes de enviar. |

Respondendo "Não", o resto da seção de tipos de dados fica fechado. Mesmo assim, a tabela abaixo mostra cada tipo, para o Auditor comparar.

## 2. Tipos de dados (todos "não coletados")

| Tipo da Apple | Coletado? | Motivo |
|---|---|---|
| Informações de contato (nome, e-mail, telefone, endereço) | Não | A conta é opcional, usa o login da Apple e não pede nome nem e-mail. |
| Informações de saúde e condicionamento | Não | Existem metas de saúde, mas o texto delas fica no aparelho. Sem HealthKit. |
| Informações financeiras (compra, cartão) | Não | A compra é da Apple (StoreKit). O app só lê se há assinatura ativa (`Transaction.currentEntitlements`). |
| Localização | Não | Sem Core Location. Lugares das metas são só texto. |
| Informações sensíveis | Não | Nada enviado. |
| Contatos | Não | Sem acesso. |
| Conteúdo do usuário: fotos ou vídeos | Não | O app grava os murais num álbum "Lumea" **dentro do aparelho**. Também guarda, dentro do app e no aparelho, uma **cópia reduzida (até 1600 px, sem localização nem outros metadados)** das fotos que a pessoa escolhe no seletor do iPhone (`PhotosPicker`), ou das fotos de um **álbum que a pessoa escolhe** para importar (lido com o acesso às fotos que ela autoriza; o app só lê esse álbum), com a proteção de arquivo do iPhone. Nada é enviado: o app não tem rede para isso e o tipo de dado só é "coletado" se sair do aparelho. A pessoa apaga em Você → Suas fotos, ou apagando o app. |
| Conteúdo do usuário: áudio, mensagens, outro | Não | A 1.0 não grava nem reproduz áudio, e o Info.plist não pede microfone (decisão 46). |
| Histórico de navegação e de pesquisa | Não | Sem navegador nem busca. |
| Identificadores (ID de usuário, ID do aparelho) | Não | O código do login da Apple fica só no iPhone. Sem IDFA, sem ID próprio enviado. |
| Dados de compra | Não | A Apple guarda; o app não recebe o histórico para si. |
| Dados de uso (interações, anúncios) | Não | Sem medição, sem anúncios, sem SDK de terceiros (só Apple e o próprio Core). |
| Dados de diagnóstico (falhas, desempenho) | Não | Sem relatório de falhas próprio. Os relatórios da Apple (TestFlight/Xcode) são dela e só chegam se a pessoa os compartilha. |
| Outros dados | Não | |

## 3. Rastreamento (ATT)

| Pergunta | Resposta | Motivo |
|---|---|---|
| O app rastreia o usuário? | **Não** | Sem anúncios, sem SDK, sem compartilhar dados com corretores. Não declarar `NSUserTrackingUsageDescription` e não chamar `ATTrackingManager`. |

## 4. Pontos que o Auditor deve conferir no código da versão enviada

1. **`AIRuntime.swift`** existe e sabe fazer POST. Hoje ele não é chamado por ninguém (`realClient` não tem uso) e `LUMEA_IA_BASE` está vazio em `Config/Base.xcconfig`. Se esse endereço for preenchido ou o cliente passar a ser usado, a resposta muda. **Sugestão:** o Programador remover o arquivo da 1.0, já que a decisão 36 tirou a IA.
2. **iCloud (rodada 5).** Se o `CloudSync` for ligado, o `cloudKitDatabase: .automatic` leva o banco para o iCloud **da pessoa** (banco privado). O desenvolvedor não acessa. Na regra da Apple, isso segue como "não coletado", mas é o ponto a reler no dia, e a política e a frase da aba Você mudam (`FRASE_PRIVACIDADE.md`, versão B).
3. **Manifesto de privacidade do app (`PrivacyInfo.xcprivacy`).** Não achei nenhum no projeto. O app usa `UserDefaults` (em `PhotoAlbum.swift`), que a Apple trata como API que exige motivo declarado (categoria *UserDefaults*, motivo `CA92.1`). Sem isso o envio pode ser recusado. O manifesto também deve dizer: sem rastreamento e sem dados coletados. Quem cria é o Programador.
4. **Microfone.** Fora da 1.0 (decisão 46): o código fica guardado para a 1.1. Conferir que o Info.plist não tem `NSMicrophoneUsageDescription` e que a aba Ouvir está escondida. Se a voz voltar, rever esta tabela e a política.
5. **Criptografia (exportação).** `ITSAppUsesNonExemptEncryption: false` está no projeto. Coerente: o app só usa a criptografia do sistema.
7. **Cópia das fotos da pessoa (rodada 5a).** Pasta `Application Support/SuasFotos`, JPEG regravado só com os pixels (sem EXIF/GPS), proteção `completeUntilFirstUserAuthentication`, entra no backup do iPhone como o resto. A sugestão de área roda no aparelho (Vision), sem internet. Conferir que nenhuma rota envia essa pasta, e que a frase "nunca sai do aparelho" não aparece nos textos (o backup do iOS pode levá-la). A resposta do rótulo continua **"Dados não coletados"**.
8. **Importação de álbum (R19).** O app pede acesso às fotos para **listar os álbuns** e ler o escolhido. Conferir que ele não lê nem guarda nada fora do álbum escolhido e do álbum "Lumea", e que o álbum ligado só é relido ao abrir o app. A frase do Info.plist está em `TEXTOS_1_0_SEM_AUDIO.md`. O rótulo continua **"Dados não coletados"**.
6. **Fotos.** O app pede leitura e gravação (`.readWrite`) porque o álbum precisa ser criado e achado. Pelo código, só procura e mexe no álbum "Lumea". O texto do aviso diz o mesmo. Conferir que nenhuma consulta lê a biblioteca inteira.

## 4b. Fotos da pessoa: o que dizer, em PT-BR e EN

| | Texto |
|---|---|
| PT-BR | O app guarda no seu iPhone uma cópia reduzida das fotos que você escolhe, sem localização, protegida pelo iPhone. Ela não é enviada a ninguém. Para apagar: Você → Suas fotos, ou apague o app. |
| EN | The app keeps a reduced copy of the photos you choose on your iPhone, without location, protected by your iPhone. It is not sent to anyone. To delete it: You → Your photos, or delete the app. |

Esse texto não vai para o rótulo (o rótulo da loja não pede), mas serve de apoio para o Auditor conferir contra a política.

## 5. Como preencher no site, em ordem

1. App Store Connect → o app → **Privacidade do app** → "Primeiros passos".
2. "Você ou seus parceiros coletam dados deste app?" → **Não, não coletamos dados deste app**.
3. Salvar e **Publicar**. O rótulo mostra "Dados não coletados".
4. Colar a URL da política de privacidade (da `POLITICA_PRIVACIDADE.md`, já publicada).
5. Quem faz isso é o titular da conta (decisão 35). Nada disso passa pelo chat nem entra no repositório.
