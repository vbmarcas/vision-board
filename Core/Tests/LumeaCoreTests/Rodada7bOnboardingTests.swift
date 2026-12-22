import XCTest
@testable import LumeaCore

/// Rodada 7b (decisão 49, item 60): a máquina do onboarding novo.
/// A ordem, as condicionais, o voltar que pula, retomar, quem assina e o que é salvo em cada tela.
final class Rodada7bOnboardingTests: XCTestCase {
    /// Quem marcou Espiritualidade, já tentou listas e escreveu o sonho.
    private func fullAnswers() -> OnboardingAnswers {
        OnboardingAnswers(areas: [.finances, .spirituality], faithImages: false, dream: "Viajar para o Japão",
                          obstacles: [.time], tried: [.lists], ownPhotos: true, boardsReady: true)
    }

    // MARK: Ordem e condicionais

    func testOrdemComTodasAsCondicionais() {
        var answers = fullAnswers()
        answers.purchased = true
        XCTAssertEqual(OnboardingPath.screens(answers, isSubscriber: false), [
            .welcome, .areas, .faith, .dream, .today, .breath, .tried, .whyNot, .firstStep, .commitment,
            .photos, .myPhotos, .building, .demo, .result, .offer, .congrats, .nextSteps,
        ])
    }

    func testCondicionaisSomemQuandoNaoFazemSentido() {
        var answers = OnboardingAnswers(areas: [.career], tried: [.nothing])
        let screens = OnboardingPath.screens(answers, isSubscriber: false)
        XCTAssertFalse(screens.contains(.faith), "fé só com Espiritualidade")
        XCTAssertFalse(screens.contains(.whyNot), "\"por que não deu\" só para quem já tentou algo")
        XCTAssertFalse(screens.contains(.firstStep), "sem sonho não há meta nem primeiro passo")
        XCTAssertFalse(screens.contains(.myPhotos), "o álbum só com \"Usar as minhas fotos\"")
        XCTAssertFalse(screens.contains(.congrats), "parabéns só depois de uma compra")
        XCTAssertTrue(screens.contains(.offer))
        // Quem assina não vê a oferta.
        XCTAssertFalse(OnboardingPath.screens(answers, isSubscriber: true).contains(.offer))
        answers.tried = [.journal]
        XCTAssertTrue(OnboardingPath.screens(answers, isSubscriber: false).contains(.whyNot))
        XCTAssertEqual(screens.count, 13)
    }

    func testSonhoSoComEspacosContaComoDepois() {
        let answers = OnboardingAnswers(areas: [.career], dream: "   \n")
        XCTAssertNil(answers.dreamText)
        XCTAssertEqual(OnboardingPath.next(after: .breath, OnboardingAnswers(areas: [.career], tried: [.nothing]), isSubscriber: false), .tried)
        XCTAssertEqual(OnboardingPath.next(after: .tried, answers, isSubscriber: false), .commitment, "sem sonho, sem plano")
        XCTAssertEqual(OnboardingAnswers(dream: "  Ler mais  ").dreamText, "Ler mais")
    }

    func testCaminhoAteOFim() {
        var progress = OnboardingProgress(answers: fullAnswers())
        var visited: [OnboardingScreen] = [progress.current]
        while progress.advance(isSubscriber: false) { visited.append(progress.current) }
        XCTAssertEqual(visited.last, .nextSteps)
        XCTAssertEqual(progress.lastCompleted, .nextSteps)
        XCTAssertFalse(visited.contains(.congrats))
        XCTAssertEqual(visited, OnboardingPath.screens(fullAnswers(), isSubscriber: false))
    }

    func testCompraLevaAoParabens() {
        var progress = OnboardingProgress(answers: fullAnswers(), current: .offer)
        progress.answers.purchased = true
        XCTAssertTrue(progress.advance(isSubscriber: true))
        XCTAssertEqual(progress.current, .congrats)
        XCTAssertTrue(progress.advance(isSubscriber: true))
        XCTAssertEqual(progress.current, .nextSteps)
    }

    func testFecharOuGratisSegueSemParabens() {
        var progress = OnboardingProgress(answers: fullAnswers(), current: .offer)
        XCTAssertTrue(progress.advance(isSubscriber: false))
        XCTAssertEqual(progress.current, .nextSteps)
    }

    func testQuemAssinaPulaAOferta() {
        XCTAssertEqual(OnboardingPath.next(after: .result, fullAnswers(), isSubscriber: true), .nextSteps)
    }

    func testJaTenhoContaVaiDiretoParaOFim() {
        var progress = OnboardingProgress()
        progress.restoredSubscription()
        XCTAssertEqual(progress.current, .nextSteps)
        XCTAssertEqual(progress.lastCompleted, .welcome)
        XCTAssertTrue(progress.answers.restoredAtWelcome)
        XCTAssertEqual(OnboardingPath.next(after: .welcome, progress.answers, isSubscriber: true), .nextSteps)
        // Sem a assinatura confirmada, "Começar" segue o caminho normal.
        XCTAssertEqual(OnboardingPath.next(after: .welcome, progress.answers, isSubscriber: false), .areas)
        // Reabrindo o app, continua no fim, mesmo sem áreas.
        XCTAssertEqual(OnboardingProgress.resume(progress, isSubscriber: true).current, .nextSteps)
        XCTAssertFalse(progress.advance(isSubscriber: true), "depois de \"O que vem a seguir\", acabou")
    }

    // MARK: Voltar

    func testSemVoltarNaAberturaMontandoOfertaEDepois() {
        for screen in [OnboardingScreen.welcome, .building, .offer, .congrats, .nextSteps] {
            XCTAssertFalse(OnboardingPath.canGoBack(screen), "\(screen)")
            XCTAssertNil(OnboardingPath.back(from: screen, fullAnswers(), isSubscriber: false))
        }
        for screen in OnboardingScreen.allCases where ![.welcome, .building, .offer, .congrats, .nextSteps].contains(screen) {
            XCTAssertTrue(OnboardingPath.canGoBack(screen), "\(screen)")
        }
    }

    func testVoltarPulaAsTelasQueSaemSozinhas() {
        let a = fullAnswers()
        XCTAssertEqual(OnboardingPath.back(from: .tried, a, isSubscriber: false), .today, "pula o respiro")
        XCTAssertEqual(OnboardingPath.back(from: .demo, a, isSubscriber: false), .myPhotos, "pula o montando")
        var pack = a
        pack.ownPhotos = false
        XCTAssertEqual(OnboardingPath.back(from: .demo, pack, isSubscriber: false), .photos, "com as fotos do Lumea, sem a tela do álbum")
        XCTAssertEqual(OnboardingPath.back(from: .breath, a, isSubscriber: false), .today)
        XCTAssertEqual(OnboardingPath.back(from: .areas, a, isSubscriber: false), .welcome)
    }

    func testVoltarPulaAsCondicionaisQueNaoApareceram() {
        let a = OnboardingAnswers(areas: [.career], tried: [.nothing], boardsReady: true)
        XCTAssertEqual(OnboardingPath.back(from: .dream, a, isSubscriber: false), .areas, "sem a tela da fé")
        XCTAssertEqual(OnboardingPath.back(from: .commitment, a, isSubscriber: false), .tried,
                       "sem o plano nem o \"por que não deu\"")
        XCTAssertEqual(OnboardingPath.back(from: .result, a, isSubscriber: false), .demo)
        let b = fullAnswers()
        XCTAssertEqual(OnboardingPath.back(from: .dream, b, isSubscriber: false), .faith)
        XCTAssertEqual(OnboardingPath.back(from: .firstStep, b, isSubscriber: false), .whyNot)
        XCTAssertEqual(OnboardingPath.back(from: .photos, b, isSubscriber: false), .commitment)
    }

    func testVoltarDepoisDeTirarEspiritualidade() {
        var progress = OnboardingProgress(answers: fullAnswers(), current: .dream)
        progress.answers.toggleArea(.spirituality)
        XCTAssertTrue(progress.goBack(isSubscriber: false))
        XCTAssertEqual(progress.current, .areas)
    }

    // MARK: Barra de progresso

    func testBarraSoCresceDaTela2ATela12() {
        for answers in [fullAnswers(), OnboardingAnswers(areas: [.career], tried: [.nothing], boardsReady: true)] {
            var last = 0
            for screen in OnboardingPath.screens(answers, isSubscriber: false) {
                guard let position = OnboardingPath.progressPosition(screen) else { continue }
                XCTAssertGreaterThan(position, last, "\(screen)")
                last = position
            }
            XCTAssertEqual(last, OnboardingPath.progressTotal, "termina cheia no resultado")
        }
        for screen in [OnboardingScreen.welcome, .building, .demo, .offer, .congrats, .nextSteps] {
            XCTAssertNil(OnboardingPath.progressPosition(screen), "\(screen) sem barra")
        }
        XCTAssertNotNil(OnboardingPath.progressPosition(.breath), "a barra continua no respiro")
        XCTAssertEqual(OnboardingPath.progress(.result), 1)
        XCTAssertTrue(OnboardingPath.isFullScreen(.building) && OnboardingPath.isFullScreen(.demo))
        XCTAssertTrue(OnboardingPath.advancesAlone(.breath) && OnboardingPath.advancesAlone(.building))
    }

    // MARK: Continuar

    func testContinuarSoComResposta() {
        var a = OnboardingAnswers()
        XCTAssertFalse(OnboardingPath.canContinue(.areas, a))
        XCTAssertFalse(OnboardingPath.canContinue(.faith, a))
        XCTAssertFalse(OnboardingPath.canContinue(.today, a))
        XCTAssertFalse(OnboardingPath.canContinue(.tried, a))
        XCTAssertFalse(OnboardingPath.canContinue(.photos, a))
        XCTAssertFalse(OnboardingPath.canContinue(.myPhotos, a), "sem foto escolhida, só o \"Escolho depois\"")
        a.toggleArea(.love)
        a.ownPhotos = true
        a.photoIDs = [UUID()]
        a.faithImages = true
        a.toggleObstacle(.forget)
        a.toggleTried(.nothing)
        for screen in [OnboardingScreen.areas, .faith, .today, .tried, .dream, .firstStep, .photos, .myPhotos] {
            XCTAssertTrue(OnboardingPath.canContinue(screen, a), "\(screen)")
        }
    }

    // MARK: Respostas

    func testAreasSemTetoEFeSaiSemEspiritualidade() {
        var a = OnboardingAnswers()
        a.toggleArea(.spirituality)
        a.faithImages = true
        a.toggleArea(.travel)
        a.toggleArea(.home)
        a.toggleArea(.love)
        XCTAssertEqual(a.areas, [.spirituality, .travel, .home, .love], "decisão 50: a 4ª também entra")
        XCTAssertEqual(a.mainArea, .spirituality)
        a.toggleArea(.spirituality)
        XCTAssertNil(a.faithImages)
        XCTAssertEqual(a.mainArea, .travel)
    }

    func testNadaAindaNaoVaiJuntoComAsOutras() {
        var a = OnboardingAnswers()
        a.toggleTried(.lists)
        a.toggleTried(.paperBoard)
        XCTAssertTrue(a.showsWhyNot)
        a.toggleTried(.nothing)
        XCTAssertEqual(a.tried, [.nothing])
        XCTAssertFalse(a.showsWhyNot)
        a.toggleTried(.goalApps)
        XCTAssertEqual(a.tried, [.goalApps])
        a.toggleTried(.goalApps)
        XCTAssertEqual(a.tried, [])
    }

    func testOutroEPorQueNaoDeu() {
        var a = OnboardingAnswers()
        a.toggleObstacle(.other)
        a.obstacleOther = "Muito trabalho"
        a.toggleObstacle(.time)
        XCTAssertEqual(a.obstacleOther, "Muito trabalho")
        a.toggleObstacle(.other)
        XCTAssertNil(a.obstacleOther, "desmarcar \"Outro\" apaga o texto")
        // 6b mostra a 1ª marcada na ordem das fichas, não na ordem do toque.
        a.toggleTried(.paperBoard)
        a.toggleTried(.lists)
        XCTAssertEqual(a.whyNotAnswer, .lists)
        a.toggleTried(.nothing)
        XCTAssertNil(a.whyNotAnswer)
    }

    func testSeloEconomize() {
        XCTAssertEqual(SubscriptionSavings.percent(annual: Decimal(string: "129.90")!, monthly: Decimal(string: "24.90")!), 56,
                       "56,5%: arredonda para baixo")
        XCTAssertEqual(SubscriptionSavings.percent(annual: 120, monthly: 20), 50)
        XCTAssertNil(SubscriptionSavings.percent(annual: 240, monthly: 20), "sem economia, sem selo")
        XCTAssertNil(SubscriptionSavings.percent(annual: 100, monthly: 0))
    }

    func testMeuAnoComAsOutrasAreas() {
        let a = OnboardingAnswers(areas: [.finances, .healthAndBody, .travel])
        XCTAssertEqual(a.yearAreas, [.healthAndBody, .travel], "a 1ª área já tem a meta")
        let goals = [Goal(area: .finances, text: "Juntar minha reserva", priorityRank: 1)]
        XCTAssertEqual(BoardGeneration.myYearAreas(goals, extra: a.yearAreas), [.finances, .healthAndBody, .travel])
        XCTAssertEqual(BoardGeneration.myYearAreas(goals), [.finances])
    }

    // MARK: Retomar

    func testRetomarNaTelaCerta() {
        let a = fullAnswers()
        XCTAssertEqual(OnboardingProgress.resume(nil, isSubscriber: false).current, .welcome)
        func resumed(_ screen: OnboardingScreen, _ answers: OnboardingAnswers = OnboardingAnswers(), subscriber: Bool = false)
            -> OnboardingScreen {
            OnboardingProgress.resume(OnboardingProgress(answers: answers, current: screen), isSubscriber: subscriber).current
        }
        XCTAssertEqual(resumed(.today, a), .today)
        XCTAssertEqual(resumed(.breath, a), .tried, "o respiro já passou")
        XCTAssertEqual(resumed(.building, a), .building, "monta de novo")
        XCTAssertEqual(resumed(.congrats, a), .nextSteps)
        XCTAssertEqual(resumed(.dream), .areas, "sem áreas, volta para as áreas")
        var notBuilt = a
        notBuilt.boardsReady = false
        XCTAssertEqual(resumed(.demo, notBuilt), .building, "os murais não ficaram prontos")
        XCTAssertEqual(resumed(.offer, a, subscriber: true), .nextSteps, "quem já assina não vê a oferta")
        var noFaith = a
        noFaith.areas = [.finances]
        XCTAssertEqual(resumed(.faith, noFaith), .dream)
        XCTAssertEqual(resumed(.offer, a), .offer)
        XCTAssertEqual(resumed(.nextSteps, a), .nextSteps)
    }

    /// Rodada 8b: quem parou numa versão antiga continua, com as respostas.
    func testQuemParouEmMaisSonhosSegueNoCompromisso() throws {
        let old = #"{"current":"moreDreams","answers":{"areas":["studies","travel"],"dream":"Aprender inglês","moreAreas":["home"],"boardsReady":true}}"#
        let progress = try JSONDecoder().decode(OnboardingProgress.self, from: Data(old.utf8))
        XCTAssertEqual(progress.current, .commitment)
        XCTAssertEqual(progress.answers.areas, [.studies, .travel])
        XCTAssertEqual(OnboardingProgress.resume(progress, isSubscriber: false).current, .commitment)
        // As fotos vêm depois do compromisso, e só uma vez.
        XCTAssertEqual(OnboardingPath.next(after: .commitment, progress.answers, isSubscriber: false), .photos)
        XCTAssertEqual(OnboardingPath.screens(progress.answers, isSubscriber: false).filter { $0 == .photos }.count, 1)
    }

    // MARK: Salvo na hora

    func testCadaTelaFicaSalvaComAsRespostas() throws {
        var settings = AppSettings()
        var progress = OnboardingProgress()
        let isSubscriber = false
        // Cada "Continuar" grava a resposta e a tela; o que foi salvo volta igual depois de fechar o app.
        let steps: [(OnboardingScreen, (inout OnboardingAnswers) -> Void)] = [
            (.welcome, { _ in }),
            (.areas, { $0.toggleArea(.finances); $0.toggleArea(.spirituality); $0.toggleArea(.career) }),
            (.faith, { $0.faithImages = true }),
            (.dream, { $0.dream = "Juntar minha reserva" }),
            (.today, { $0.toggleObstacle(.time) }),
            (.breath, { _ in }),
            (.tried, { $0.toggleTried(.paperBoard) }),
            (.whyNot, { _ in }),
            (.firstStep, { _ in }),
            (.commitment, { $0.committed = true }),
            (.photos, { $0.ownPhotos = true }),
            (.myPhotos, { $0.photoIDs = [UUID()] }),
            (.building, { $0.goalID = UUID(); $0.boardIDs = [UUID(), UUID()]; $0.boardsReady = true }),
            (.demo, { _ in }),
            (.result, { _ in }),
            (.offer, { _ in }),
        ]
        for (screen, answer) in steps {
            XCTAssertEqual(progress.current, screen)
            answer(&progress.answers)
            settings.save(onboarding: progress)
            progress.advance(isSubscriber: isSubscriber)
            settings.save(onboarding: progress)
            let reopened = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings))
            XCTAssertEqual(reopened.onboarding, progress, "depois de \(screen)")
            XCTAssertEqual(OnboardingProgress.resume(reopened.onboarding, isSubscriber: isSubscriber).current,
                           progress.current == .breath ? .tried : progress.current)
            XCTAssertEqual(reopened.onboarding?.lastCompleted, screen)
        }
        XCTAssertEqual(progress.current, .nextSteps)
        XCTAssertEqual(settings.faithImages, true)
        XCTAssertEqual(settings.yearAreas, [.spirituality, .career])
        settings.finishOnboarding()
        XCTAssertTrue(settings.onboardingDone)
        XCTAssertNil(settings.onboarding)
        XCTAssertEqual(settings.faithImages, true, "as escolhas aplicadas ficam")
    }

    func testFeSoValeComEspiritualidade() {
        var settings = AppSettings()
        var answers = OnboardingAnswers(areas: [.spirituality], faithImages: true)
        settings.save(onboarding: OnboardingProgress(answers: answers, current: .dream))
        XCTAssertEqual(settings.faithImages, true)
        answers.toggleArea(.spirituality)
        answers.toggleArea(.love)
        settings.save(onboarding: OnboardingProgress(answers: answers, current: .dream))
        XCTAssertNil(settings.faithImages, "sem Espiritualidade, decide pelo texto das metas")
    }

    func testDadoAntigoSemOnboardingNovo() throws {
        let old = #"{"aiConsent":false,"onboardingDone":true,"iCloudSync":false}"#
        let settings = try JSONDecoder().decode(AppSettings.self, from: Data(old.utf8))
        XCTAssertTrue(settings.onboardingDone)
        XCTAssertNil(settings.onboarding)
        XCTAssertNil(settings.faithImages)
        XCTAssertEqual(settings.yearAreas, [])
        // Respostas com um campo estranho não perdem o resto.
        let odd = #"{"current":"today","answers":{"areas":["finances"],"obstacles":["semNome"],"dream":"Ler"}}"#
        let progress = try JSONDecoder().decode(OnboardingProgress.self, from: Data(odd.utf8))
        XCTAssertEqual(progress.current, .today)
        XCTAssertEqual(progress.answers.areas, [.finances])
        XCTAssertEqual(progress.answers.dream, "Ler")
        XCTAssertEqual(progress.answers.obstacles, [])
    }

    // MARK: Modo ensaio ("Ver o onboarding de novo (teste)")

    func testModoEnsaioNaoGravaNada() throws {
        // Quem já fez o onboarding, assina e tem escolhas suas.
        var settings = AppSettings()
        settings.onboardingDone = true
        settings.faithImages = false
        settings.yearAreas = [.home]
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys // a ordem das chaves muda de uma vez para outra
        let before = try encoder.encode(settings)
        var progress = OnboardingProgress.rehearsalStart
        XCTAssertTrue(progress.rehearsal)
        var seen: [OnboardingScreen] = []
        let answers: [OnboardingScreen: (inout OnboardingAnswers) -> Void] = [
            .areas: { $0.toggleArea(.spirituality); $0.toggleArea(.travel) },
            .faith: { $0.faithImages = true },
            .dream: { $0.dream = "Conhecer o Japão" },
            .today: { $0.toggleObstacle(.other); $0.obstacleOther = "Trabalho" },
            .tried: { $0.toggleTried(.planner) },
            .photos: { $0.ownPhotos = true },
            .commitment: { $0.committed = true },
        ]
        repeat {
            seen.append(progress.current)
            answers[progress.current]?(&progress.answers)
            settings.save(onboarding: progress)
            if progress.current == .offer { progress.answers.purchased = true }
        } while progress.advance(isSubscriber: true)
        settings.finish(onboarding: progress)
        XCTAssertEqual(try encoder.encode(settings), before, "o ensaio não mexe nos dados dela")
        XCTAssertTrue(seen.contains(.offer), "mostra a oferta mesmo para quem assina")
        XCTAssertTrue(seen.contains(.congrats))
        XCTAssertEqual(seen.last, .nextSteps)
        // Voltar também segue o caminho de quem não assina.
        progress.current = .congrats
        XCTAssertFalse(progress.goBack(isSubscriber: true), "do parabéns não volta")
        // O modo ensaio nunca vai para o arquivo.
        let copy = try JSONDecoder().decode(OnboardingProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertFalse(copy.rehearsal)
        // O onboarding de verdade continua gravando e concluindo.
        var real = AppSettings()
        real.save(onboarding: OnboardingProgress(answers: fullAnswers(), current: .today))
        XCTAssertEqual(real.onboarding?.current, .today)
        real.finish(onboarding: OnboardingProgress())
        XCTAssertTrue(real.onboardingDone)
    }

    // MARK: Fé nos murais (tela 2b)

    func testRespostaDaFeValeMaisQueOTextoDasMetas() {
        let prayer = [Goal(area: .spirituality, text: "Rezar todo dia", priorityRank: 1)]
        let calm = [Goal(area: .spirituality, text: "Meditar todo dia", priorityRank: 1)]
        var catalog = SubthemeCatalog(["spirituality.faith": ["f1"], "spirituality.meditation": ["m1"]])
        XCTAssertTrue(catalog.allowsFaith(for: prayer))
        XCTAssertFalse(catalog.allowsFaith(for: calm))
        catalog.faithChoice = false
        XCTAssertFalse(catalog.allowsFaith(for: prayer), "ela disse que prefere sem")
        catalog.faithChoice = true
        XCTAssertTrue(catalog.allowsFaith(for: calm), "ela pediu imagens de fé")
        let today = DayKey(year: 2026, month: 12, day: 21)!
        let photo = UserPhoto(area: .spirituality, addedOn: today)
        XCTAssertEqual(catalog.withUserPhotos([photo]).faithChoice, true)
        XCTAssertEqual(catalog.withUserPhotos([photo], choice: .onlyMine).faithChoice, true)
    }
}
