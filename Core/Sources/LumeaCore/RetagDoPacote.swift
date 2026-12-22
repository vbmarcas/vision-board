import Foundation

/// Item 72a (decisões 51 e 52): fotos do pacote que mudam de área. 14 vão para Estudos; as paisagens e as 3 da
/// "mulher de chapéu olhando o mar" vão para Viagens.
///
/// A lista é a de `ferramentas/siglip/retag_pacote.json` (Programador do servidor da IA); o teste
/// `PacoteRealTests.testRetagIgualAoArquivoDoClassificador` confere que as duas são iguais. O `manifest.json`
/// (do Pesquisador) não muda: a troca vale ao carregar o pacote. Quando o manifest já trouxer a área nova, a
/// linha daqui não muda nada.
public enum PackRetag {
    /// id da foto → (área, subtema completo).
    public static let photos: [String: (area: String, subtheme: String)] = [
        "career.study-01": ("studies", "studies.course"),
        "career.study-02": ("studies", "studies.course"),
        "career.study-03": ("studies", "studies.course"),
        "career.study-04": ("studies", "studies.course"),
        "career.study-05": ("studies", "studies.course"),
        "career.study-06": ("studies", "studies.course"),
        "career.workspace-05": ("studies", "studies.reading"),
        "career.workspace-06": ("studies", "studies.reading"),
        "personal_growth.reading-02": ("studies", "studies.reading"),
        "personal_growth.reading-04": ("studies", "studies.reading"),
        "personal_growth.reading-05": ("studies", "studies.reading"),
        "personal_growth.reading-06": ("studies", "studies.reading"),
        "personal_growth.reading-01": ("studies", "studies.reading"),
        "personal_growth.reading-03": ("studies", "studies.reading"),
        "spirituality.nature-01": ("travel", "travel.beach"),
        "spirituality.nature-03": ("travel", "travel.mountains"),
        "spirituality.nature-04": ("travel", "travel.mountains"),
        "spirituality.nature-06": ("travel", "travel.beach"),
        "spirituality.meditation-02": ("travel", "travel.beach"),
        "health_body.movement-02": ("travel", "travel.beach"),
        "health_body.movement-04": ("travel", "travel.adventure"),
        "health_body.energy-04": ("travel", "travel.beach"),
        "finances.freedom-04": ("travel", "travel.adventure"),
        "finances.investing-06": ("travel", "travel.adventure"),
        "love.couple-03": ("travel", "travel.beach"),
        "leisure.friends-06": ("travel", "travel.beach"),
        "leisure.outdoors-06": ("travel", "travel.beach"),
        "finances.freedom-01": ("travel", "travel.beach"),
        "finances.freedom-02": ("travel", "travel.beach"),
        "finances.freedom-03": ("travel", "travel.beach"),
        // Rodada 8b (decisão 54): as aquarelas saíram de "Novas habilidades". Um mural de inglês vinha com elas.
        "personal_growth.skills-01": ("leisure", "leisure.creativity"),
        "personal_growth.skills-02": ("leisure", "leisure.creativity"),
        "personal_growth.skills-03": ("leisure", "leisure.creativity"),
        "personal_growth.skills-04": ("leisure", "leisure.creativity"),
        "personal_growth.skills-05": ("leisure", "leisure.creativity"),
        "personal_growth.skills-06": ("leisure", "leisure.creativity"),
    ]

    /// Os itens do manifest com a área e o subtema novos.
    public static func apply(_ items: [ImagePackItem]) -> [ImagePackItem] {
        items.map { item in
            guard let new = photos[item.id] else { return item }
            var item = item
            item.area = new.area
            item.subtema = new.subtheme
            return item
        }
    }
}
