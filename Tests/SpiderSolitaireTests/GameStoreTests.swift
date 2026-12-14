import XCTest
@testable import SpiderSolitaire

@MainActor
final class GameStoreTests: XCTestCase {
    func testSimulationPlacementIsEnabledByDefault() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)

        let game = GameStore(defaults: defaults, startImmediately: false)

        XCTAssertTrue(game.simulationPlacementEnabled)
        XCTAssertEqual(game.cardBackStyle, .deepSeaDots)
    }

    func testCardBackStylePersists() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)

        let game = GameStore(defaults: defaults, startImmediately: false)
        game.cardBackStyle = .emeraldWeb

        let restoredGame = GameStore(defaults: defaults, startImmediately: false)
        XCTAssertEqual(restoredGame.cardBackStyle, .emeraldWeb)
    }

    func testNewGameDealsCorrectCounts() {
        let game = GameStore(defaults: UserDefaults(suiteName: #function)!, startImmediately: false)
        game.newGame(difficulty: .advanced, animated: false)

        XCTAssertEqual(game.columns.count, 10)
        XCTAssertEqual(game.columns.map(\.count), [6, 6, 6, 6, 5, 5, 5, 5, 5, 5])
        XCTAssertEqual(game.stock.count, 50)
        XCTAssertEqual(game.columns.flatMap { $0 }.filter(\.isFaceUp).count, 10)
        XCTAssertEqual(game.columns.flatMap { $0 }.count + game.stock.count, 104)
    }

    func testDifficultyDeckSuitCounts() {
        for difficulty in Difficulty.allCases {
            let game = GameStore(defaults: UserDefaults(suiteName: #function + difficulty.rawValue)!, startImmediately: false)
            game.newGame(difficulty: difficulty, animated: false)
            let allCards = game.columns.flatMap { $0 } + game.stock
            XCTAssertEqual(Set(allCards.map(\.suit)), Set(difficulty.suits))
            XCTAssertEqual(allCards.count, 104)
        }
    }

    func testSameSuitDescendingRunMovesAsAWhole() {
        let game = GameStore(defaults: UserDefaults(suiteName: #function)!, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = [
            PlayingCard(suit: .spades, rank: 6, isFaceUp: true),
            PlayingCard(suit: .spades, rank: 5, isFaceUp: true),
            PlayingCard(suit: .spades, rank: 4, isFaceUp: true)
        ]
        columns[1] = [PlayingCard(suit: .hearts, rank: 7, isFaceUp: true)]
        game.loadStateForTesting(columns: columns)

        XCTAssertTrue(game.canSelect(column: 0, index: 0))
        XCTAssertTrue(game.canMove(from: 0, cardIndex: 0, to: 1))
        XCTAssertTrue(game.move(from: 0, cardIndex: 0, to: 1))
        XCTAssertTrue(game.columns[0].isEmpty)
        XCTAssertEqual(game.columns[1].map(\.rank), [7, 6, 5, 4])
        XCTAssertEqual(game.score, 499)
        XCTAssertEqual(game.moves, 1)
    }

    func testMixedSuitRunCannotMoveAsAWhole() {
        let game = GameStore(defaults: UserDefaults(suiteName: #function)!, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = [
            PlayingCard(suit: .spades, rank: 6, isFaceUp: true),
            PlayingCard(suit: .hearts, rank: 5, isFaceUp: true)
        ]
        columns[1] = [PlayingCard(suit: .clubs, rank: 7, isFaceUp: true)]
        game.loadStateForTesting(columns: columns)

        XCTAssertFalse(game.canSelect(column: 0, index: 0))
        XCTAssertFalse(game.canMove(from: 0, cardIndex: 0, to: 1))
        XCTAssertTrue(game.canSelect(column: 0, index: 1))
    }

    func testDealAddsOneCardToEveryColumn() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.set(false, forKey: "animationsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        game.newGame(difficulty: .beginner, animated: false)
        let originalCounts = game.columns.map(\.count)

        game.deal()

        XCTAssertEqual(game.columns.map(\.count), originalCounts.map { $0 + 1 })
        XCTAssertEqual(game.stock.count, 40)
        XCTAssertEqual(game.remainingDeals, 4)
        XCTAssertEqual(game.score, 499)
        XCTAssertEqual(game.moves, 1)
        XCTAssertFalse(game.isAnimating)
    }

    func testCompleteKingToAceRunIsCollectedAndScoresOneHundredPoints() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.set(false, forKey: "animationsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = (2...13).reversed().map {
            PlayingCard(suit: .spades, rank: $0, isFaceUp: true)
        }
        columns[1] = [PlayingCard(suit: .spades, rank: 1, isFaceUp: true)]
        game.loadStateForTesting(columns: columns)

        XCTAssertTrue(game.move(from: 1, cardIndex: 0, to: 0))
        XCTAssertTrue(game.columns[0].isEmpty)
        XCTAssertTrue(game.columns[1].isEmpty)
        XCTAssertEqual(game.completedRuns, [.spades])
        XCTAssertEqual(game.score, 599)
        XCTAssertEqual(game.moves, 1)
    }

    func testWinningGameIsSavedToLeaderboardAndRestored() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(false, forKey: "animationsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = (2...13).reversed().map {
            PlayingCard(suit: .hearts, rank: $0, isFaceUp: true)
        }
        columns[1] = [PlayingCard(suit: .hearts, rank: 1, isFaceUp: true)]
        game.loadStateForTesting(
            columns: columns,
            completedRuns: Array(repeating: .spades, count: 7),
            score: 700,
            moves: 12,
            elapsedSeconds: 125,
            difficulty: .intermediate
        )

        XCTAssertTrue(game.move(from: 1, cardIndex: 0, to: 0))
        XCTAssertTrue(game.isWon)
        XCTAssertEqual(game.leaderboardEntries.count, 1)
        XCTAssertEqual(game.leaderboardEntries[0].difficulty, .intermediate)
        XCTAssertEqual(game.leaderboardEntries[0].score, 799)
        XCTAssertEqual(game.leaderboardEntries[0].moves, 13)
        XCTAssertEqual(game.leaderboardEntries[0].elapsedSeconds, 125)

        let restoredGame = GameStore(defaults: defaults, startImmediately: false)
        XCTAssertEqual(restoredGame.leaderboardEntries, game.leaderboardEntries)
    }

    func testHiddenTimerStillTracksLeaderboardTime() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(false, forKey: "timerEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)

        game.tick()

        XCTAssertEqual(game.elapsedSeconds, 1)
    }

    func testUnfinishedGameIsSavedAndRestored() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(false, forKey: "animationsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        game.newGame(difficulty: .advanced, animated: false)
        game.tick()
        game.tick()
        game.saveCurrentGameForExit()

        let restoredGame = GameStore(defaults: defaults, startImmediately: true)

        XCTAssertEqual(restoredGame.columns, game.columns)
        XCTAssertEqual(restoredGame.stock, game.stock)
        XCTAssertEqual(restoredGame.completedRuns, game.completedRuns)
        XCTAssertEqual(restoredGame.score, game.score)
        XCTAssertEqual(restoredGame.moves, game.moves)
        XCTAssertEqual(restoredGame.elapsedSeconds, 2)
        XCTAssertEqual(restoredGame.difficulty, .advanced)
        XCTAssertEqual(restoredGame.message, "已恢复上次牌局")
    }

    func testWonGameIsNotRestoredOnNextLaunch() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(false, forKey: "animationsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = (2...13).reversed().map {
            PlayingCard(suit: .spades, rank: $0, isFaceUp: true)
        }
        columns[1] = [PlayingCard(suit: .spades, rank: 1, isFaceUp: true)]
        game.loadStateForTesting(
            columns: columns,
            completedRuns: Array(repeating: .spades, count: 7),
            difficulty: .advanced
        )
        XCTAssertTrue(game.move(from: 1, cardIndex: 0, to: 0))
        XCTAssertTrue(game.isWon)
        game.saveCurrentGameForExit()

        let nextGame = GameStore(defaults: defaults, startImmediately: true)

        XCTAssertFalse(nextGame.isWon)
        XCTAssertTrue(nextGame.completedRuns.isEmpty)
        XCTAssertEqual(nextGame.difficulty, .advanced)
        XCTAssertEqual(nextGame.columns.map(\.count), [6, 6, 6, 6, 5, 5, 5, 5, 5, 5])
        XCTAssertEqual(nextGame.stock.count, 50)
    }

    func testMessageAutomaticallyDismisses() async {
        let game = GameStore(defaults: UserDefaults(suiteName: #function)!, startImmediately: false)
        game.message = "测试提示"

        try? await Task<Never, Never>.sleep(nanoseconds: 3_150_000_000)

        XCTAssertNil(game.message)
    }

    func testCompletedRunAnimatesCardsSequentially() async {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(true, forKey: "animationsEnabled")
        defaults.set(false, forKey: "soundsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = (2...13).reversed().map {
            PlayingCard(suit: .spades, rank: $0, isFaceUp: true)
        }
        columns[1] = [PlayingCard(suit: .spades, rank: 1, isFaceUp: true)]
        game.loadStateForTesting(
            columns: columns,
            completedRuns: Array(repeating: .spades, count: 7)
        )

        XCTAssertTrue(game.move(from: 1, cardIndex: 0, to: 0))
        XCTAssertEqual(game.collectionAnimations.first?.movedCardCount, 0)

        try? await Task<Never, Never>.sleep(nanoseconds: 180_000_000)

        let partialCount = game.collectionAnimations.first?.movedCardCount ?? 0
        XCTAssertGreaterThan(partialCount, 1)
        XCTAssertLessThan(partialCount, 13)

        try? await Task<Never, Never>.sleep(nanoseconds: 1_250_000_000)

        XCTAssertTrue(game.collectionAnimations.isEmpty)
        XCTAssertTrue(game.isWon)
    }

    func testHintsCycleThroughEveryLegalMoveAndRestart() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(false, forKey: "soundsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = [PlayingCard(suit: .spades, rank: 6, isFaceUp: true)]
        columns[1] = [PlayingCard(suit: .hearts, rank: 7, isFaceUp: true)]
        columns[2] = [PlayingCard(suit: .clubs, rank: 7, isFaceUp: true)]
        for column in 3..<10 {
            columns[column] = [PlayingCard(suit: .diamonds, rank: 13, isFaceUp: true)]
        }
        game.loadStateForTesting(columns: columns)

        game.showHint()
        XCTAssertEqual(game.hint, HintMove(sourceColumn: 0, cardIndex: 0, targetColumn: 1))

        game.showHint()
        XCTAssertEqual(game.hint, HintMove(sourceColumn: 0, cardIndex: 0, targetColumn: 2))

        game.showHint()
        XCTAssertEqual(game.hint, HintMove(sourceColumn: 0, cardIndex: 0, targetColumn: 1))
    }

    func testHintCycleRestartsAfterBoardChanges() {
        let suiteName = "SpiderSolitaireTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defaults.set(false, forKey: "soundsEnabled")
        let game = GameStore(defaults: defaults, startImmediately: false)
        var columns = Array(repeating: [PlayingCard](), count: 10)
        columns[0] = [PlayingCard(suit: .spades, rank: 6, isFaceUp: true)]
        columns[1] = [PlayingCard(suit: .hearts, rank: 7, isFaceUp: true)]
        columns[2] = [PlayingCard(suit: .clubs, rank: 7, isFaceUp: true)]
        for column in 3..<10 {
            columns[column] = [PlayingCard(suit: .diamonds, rank: 13, isFaceUp: true)]
        }
        game.loadStateForTesting(columns: columns)

        game.showHint()
        game.showHint()
        XCTAssertTrue(game.move(from: 0, cardIndex: 0, to: 1))

        game.showHint()
        XCTAssertEqual(game.hint, HintMove(sourceColumn: 1, cardIndex: 1, targetColumn: 0))
    }
}
