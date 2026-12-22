import XCTest
import LumeaCore
@testable import Lumea

#if DEBUG || PERSONAL
/// "Começar do zero (teste)" (Você, 22/12): o app volta ao estado de recém-instalado.
@MainActor
final class ComecarDoZeroTests: XCTestCase {
    private let albumKey = "lumea.album.id"

    override func setUp() async throws {
        #if !targetEnvironment(simulator)
        // Este teste apaga as fotos guardadas no app: nunca no iPhone de alguém.
        throw XCTSkip("só no simulador")
        #endif
    }

    override func tearDown() async throws {
        #if targetEnvironment(simulator)
        UserDefaults.standard.removeObject(forKey: albumKey)
        UserDefaults.standard.removeObject(forKey: AppModel.testPlanKey)
        #endif
    }

    func testApagaOQueOAppGuardaEAbreOInicio() async throws {
        let store = try SnapshotStore(inMemory: true)
        let photo = UserPhoto(area: .travel, addedOn: DemoContent.today)
        var snapshot = DemoContent.snapshot(language: .ptBR, onboardingDone: true)
        snapshot.userPhotos = [photo]
        snapshot.linkedAlbum = LinkedAlbum(id: "album", title: "Vision Board", photoCount: 1)
        store.save(snapshot)
        try FileManager.default.createDirectory(at: UserPhotoFiles.folder, withIntermediateDirectories: true)
        try Data("foto".utf8).write(to: UserPhotoFiles.url(photo.id))
        UserDefaults.standard.set("album", forKey: albumKey)
        UserDefaults.standard.set(false, forKey: AppModel.testPlanKey)

        let model = AppModel(snapshot: snapshot, today: DemoContent.today, language: .ptBR, isDemo: false, store: store)
        XCTAssertFalse(model.goals.isEmpty, "antes, há metas")
        await model.startOver()

        XCTAssertFalse(model.snapshot.settings.onboardingDone, "abre o início")
        XCTAssertNil(model.snapshot.settings.onboarding, "sem respostas guardadas")
        XCTAssertTrue(model.snapshot.goals.isEmpty)
        XCTAssertTrue(model.snapshot.boards.isEmpty)
        XCTAssertTrue(model.snapshot.userPhotos.isEmpty)
        XCTAssertNil(model.snapshot.linkedAlbum)
        XCTAssertFalse(FileManager.default.fileExists(atPath: UserPhotoFiles.url(photo.id).path), "a cópia da foto saiu")
        XCTAssertNil(UserDefaults.standard.string(forKey: albumKey), "o guia volta a oferecer criar o álbum")
        XCTAssertFalse(model.fullPlanForTesting, "a chave de teste fica como ela deixou")
        XCTAssertEqual(model.snapshot.settings.photoEngineVersion, PhotoAreaEngine.version,
                       "as fotos novas não passam 2 vezes pelo motor")

        guard case .loaded(let saved) = store.load() else { return XCTFail("gravou o estado novo") }
        XCTAssertTrue(saved.goals.isEmpty, "ao fechar e abrir, continua do zero")
        XCTAssertFalse(saved.settings.onboardingDone)
    }
}
#endif
