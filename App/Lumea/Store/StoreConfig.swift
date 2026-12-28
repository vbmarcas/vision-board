import Foundation

/// Loja e links legais, num lugar só (item 16).
///
/// PROVISÓRIO: identificadores, preços (no arquivo Lumea.storekit) e links valem até a conta da Apple
/// e o site existirem. Trocar aqui e no App Store Connect; nenhuma outra parte do app tem esses valores.
enum StoreConfig {
    /// R$ 129,90 por ano, com 7 dias grátis (PROVISÓRIO).
    static let annualID = "com.vbmarcas.lumea.anual"
    /// R$ 24,90 por mês, sem teste grátis (PROVISÓRIO).
    static let monthlyID = "com.vbmarcas.lumea.mensal"
    static let productIDs = [annualID, monthlyID]

    /// Termos de uso: o contrato padrão da Apple (EULA), que a loja aceita sem outro no lugar.
    /// A política de privacidade abre dentro do app (`PrivacyPolicyView`); o endereço público dela vai na ficha da loja.
    static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    /// "Gerenciar seus apps com Iniciar Sessão com a Apple": a página da Apple, no idioma de quem abre.
    static let appleSignInHelpURL = URL(string: "https://support.apple.com/102571")!
}
