# Frase de privacidade da aba Você (R7)

Redator, 12/12/2026. **PROVISÓRIA até a Vanessa aprovar.** Onde entra: linha "Privacidade" em `App/Lumea/Screens/You.swift` (fonte 12, ao lado do ícone, no iPhone SE cabem uns 70 caracteres em 2 linhas).

> **28/12/2026 (rodada 9):** as duas versões estão no app. A aba Você mostra a A sem conta e a B com a conta ligada.

## O que o código fazia em 12/12/2026

| Fato | Onde está no código |
|---|---|
| As metas, o plano e as marcações ficam num banco do iPhone (SwiftData), dentro da pasta do app. | `Storage.swift` |
| A sincronização por iCloud está desligada (`CloudSync.isAvailable = false`, `cloudKitDatabase: .none`). | `Storage.swift` |
| Uma cópia do mesmo retrato vai para a pasta do App Group, só para o widget ler. Fica no mesmo aparelho. | `SharedStore.swift` |
| Nenhuma parte do app que guarda ou usa as metas chama a internet. O cliente de rede que existe (`AIRuntime.swift`) não é usado e o endereço está vazio. | `AIRuntime.swift`, `Base.xcconfig` |
| A compra passa pela Apple (StoreKit). O app não manda as metas. | `StoreService.swift` |
| O backup do próprio iPhone (iCloud ou computador) pode levar uma cópia dos dados do app. Quem liga e controla é a pessoa, nos Ajustes dela. | comportamento do iOS |

**Por isso a frase de hoje não é literalmente verdadeira:** "fica **só** no seu iPhone" esquece o backup do iOS. A palavra "só" sai. E "O texto das suas metas" fica estreito demais: o plano e as marcações também ficam no aparelho. Uso "Suas metas".

## Versão A: app sem sincronização (a da 1.0)

| | Frase | Letras |
|---|---|---|
| PT-BR | Suas metas ficam no seu iPhone. O app não as envia para lugar nenhum. | 69 |
| EN | Your goals stay on your iPhone. The app doesn't send them anywhere. | 67 |

Por que é verdadeira: o banco é local; nada manda as metas para fora; o backup do iPhone é do próprio sistema e não é o app que envia.

## Versão B: quando a sincronização por iCloud existir e estiver ligada

| | Frase | Letras |
|---|---|---|
| PT-BR | Suas metas ficam no seu iPhone e no seu iCloud. Nós não as recebemos. | 69 |
| EN | Your goals live on your iPhone and your iCloud. We don't receive them. | 70 |

Condições para ser verdadeira:
1. A sincronização usa só o iCloud da própria pessoa (banco privado do CloudKit), sem servidor nosso e sem painel em que a gente veja os dados.
2. A frase só aparece quando a sincronização está ligada. Com ela desligada, vale a versão A.
3. Eu evitei "só você vê": o iCloud é da Apple, e a frase não pode prometer o que a Apple controla.

## Não usar

- "Só no seu iPhone" / "nunca sai do aparelho": falso com backup ligado e, na versão B, falso com iCloud.
- "Criptografado" / "seguro": o app não faz criptografia própria. A proteção é a do iPhone.
- "Sem internet": o app usa a internet para a compra e pode usar para o iCloud.

## Dúvidas para o Gerente

- Se o Programador voltar a usar o cliente de rede de IA numa versão futura, as duas frases deixam de valer. Vale um teste que falhe se o endereço do `.xcconfig` não estiver vazio na 1.0.
- Confirmar no build se `retrato.json` do App Group guarda texto das metas (guarda, pelo `SharedStore.swift`). Está coberto pela frase: continua no aparelho.
