import Foundation

/// Recursos que a versão liga ou desliga, numa chave só (decisão 46).
public enum Recursos {
    /// As visualizações em áudio (aba Ouvir, "Ritual da manhã", "Minha voz", "Visualizar · 3 min" e as
    /// menções a visualização nos textos). **Desligadas na 1.0** (decisão 46): o código e os testes ficam,
    /// e a 1.1 liga de volta trocando só esta linha.
    public static let visualizacoes = false
}
