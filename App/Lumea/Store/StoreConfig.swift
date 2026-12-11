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

    /// Termos de uso: o contrato padrão da Apple (EULA) até termos próprios existirem. PROVISÓRIO.
    static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    /// Política de privacidade. PROVISÓRIO: endereço reservado de exemplo até o site existir (rodada 5).
    static let privacyURL = URL(string: "https://example.com/lumea/privacidade")!
}
