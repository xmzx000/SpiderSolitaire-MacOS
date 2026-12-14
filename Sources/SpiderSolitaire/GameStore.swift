import AppKit
import AudioToolbox
import Foundation

@MainActor
final class GameStore: ObservableObject {
    private static let savedGameKey = "savedGameState.v1"
    private static let lastDifficultyKey = "lastDifficulty"

    @Published private(set) var columns: [[PlayingCard]] = Array(repeating: [], count: 10)
    @Published private(set) var stock: [PlayingCard] = []
    @Published private(set) var completedRuns: [CardSuit] = []
    @Published private(set) var score = 500
    @Published private(set) var moves = 0
    @Published private(set) var elapsedSeconds = 0
    @Published private(set) var difficulty: Difficulty = .beginner
    @Published var selected: (column: Int, index: Int)?
    @Published var dragging: (column: Int, index: Int)?
    @Published var dragTranslation: CGSize = .zero
    @Published var hint: HintMove?
    @Published private(set) var hintPulse = false
    @Published private(set) var collectionAnimations: [CollectionAnimation] = []
    @Published var message: String? {
        didSet { scheduleMessageDismissal(for: message) }
    }
    @Published var isWon = false
    @Published var isLost = false
    @Published private(set) var isAnimating = false
    @Published private(set) var animationSourceCard: PlayingCard?
    @Published private(set) var suppressLayoutAnimation = false
    @Published private(set) var leaderboardEntries: [LeaderboardEntry]

    @Published var timerEnabled: Bool {
        didSet { defaults.set(timerEnabled, forKey: "timerEnabled") }
    }
    @Published var soundsEnabled: Bool {
        didSet { defaults.set(soundsEnabled, forKey: "soundsEnabled") }
    }
    @Published var animationsEnabled: Bool {
        didSet { defaults.set(animationsEnabled, forKey: "animationsEnabled") }
    }
    @Published var simulationPlacementEnabled: Bool {
        didSet { defaults.set(simulationPlacementEnabled, forKey: "simulationPlacementEnabled") }
    }
    @Published var tableTheme: TableTheme {
        didSet { defaults.set(tableTheme.rawValue, forKey: "tableTheme") }
    }
    @Published var cardBackStyle: CardBackStyle {
        didSet { defaults.set(cardBackStyle.rawValue, forKey: "cardBackStyle") }
    }

    private var undoStack: [GameSnapshot] = []
    private var dealTask: Task<Void, Never>?
    private var hintTask: Task<Void, Never>?
    private var hintCycleMoves: [HintMove] = []
    private var nextHintIndex = 0
    private var animationGeneration = UUID()
    private var hasRecordedCurrentWin = false
    private var messageDismissTask: Task<Void, Never>?
    private var soundCache: [String: SystemSoundID] = [:]
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard, startImmediately: Bool = true) {
        self.defaults = defaults
        timerEnabled = defaults.object(forKey: "timerEnabled") as? Bool ?? true
        soundsEnabled = defaults.object(forKey: "soundsEnabled") as? Bool ?? true
        animationsEnabled = defaults.object(forKey: "animationsEnabled") as? Bool ?? true
        simulationPlacementEnabled = defaults.object(forKey: "simulationPlacementEnabled") as? Bool ?? true
        tableTheme = TableTheme(rawValue: defaults.string(forKey: "tableTheme") ?? "blue") ?? .blue
        cardBackStyle = CardBackStyle(rawValue: defaults.string(forKey: "cardBackStyle") ?? "deepSeaDots") ?? .deepSeaDots
        leaderboardEntries = Self.loadLeaderboard(from: defaults)
        preloadSounds()
        if startImmediately, !restoreSavedGame() {
            let lastDifficulty = Difficulty(
                rawValue: defaults.string(forKey: Self.lastDifficultyKey) ?? Difficulty.beginner.rawValue
            ) ?? .beginner
            newGame(difficulty: lastDifficulty)
        }
    }

    var remainingDeals: Int { (stock.count + 9) / 10 }
    var canUndo: Bool { !undoStack.isEmpty && !isAnimating }

    func newGame(difficulty: Difficulty, animated: Bool = true) {
        clearSavedGame()
        defaults.set(difficulty.rawValue, forKey: Self.lastDifficultyKey)
        dealTask?.cancel()
        hintTask?.cancel()
        dealTask = nil
        hintTask = nil
        hintCycleMoves = []
        nextHintIndex = 0
        animationGeneration = UUID()
        isAnimating = false
        animationSourceCard = nil
        suppressLayoutAnimation = false
        collectionAnimations = []
        hasRecordedCurrentWin = false
        hintPulse = false
        self.difficulty = difficulty
        var deck: [PlayingCard] = []
        let suits = difficulty.suits
        let copiesPerSuit = 8 / suits.count
        for suit in suits {
            for _ in 0..<copiesPerSuit {
                for rank in 1...13 {
                    deck.append(PlayingCard(suit: suit, rank: rank))
                }
            }
        }
        deck.shuffle()
        var initialDeal: [(column: Int, card: PlayingCard)] = []
        for row in 0..<6 {
            for column in 0..<10 where row < (column < 4 ? 6 : 5) {
                var card = deck.removeLast()
                card.isFaceUp = row == (column < 4 ? 5 : 4)
                initialDeal.append((column, card))
            }
        }
        stock = deck
        columns = Array(repeating: [], count: 10)
        completedRuns = []
        score = 500
        moves = 0
        elapsedSeconds = 0
        undoStack = []
        selected = nil
        dragging = nil
        hint = nil
        message = nil
        isWon = false
        isLost = false

        guard animated, animationsEnabled else {
            for item in initialDeal { columns[item.column].append(item.card) }
            return
        }

        isAnimating = true
        dealTask = Task { [weak self] in
            guard let self else { return }
            for (index, item) in initialDeal.enumerated() {
                guard !Task.isCancelled else { return }
                self.animationSourceCard = item.card
                try? await Task<Never, Never>.sleep(nanoseconds: 18_000_000)
                guard !Task.isCancelled else { return }
                self.animationSourceCard = nil
                if index.isMultiple(of: 3) { self.playSound(named: "Morse") }
                self.columns[item.column].append(item.card)
                try? await Task<Never, Never>.sleep(nanoseconds: 36_000_000)
            }
            guard !Task.isCancelled else { return }
            self.animationSourceCard = nil
            self.isAnimating = false
            self.dealTask = nil
            self.playSound(named: "Pop")
        }
    }

    func tick() {
        guard !isWon else { return }
        elapsedSeconds += 1
    }

    func canSelect(column: Int, index: Int) -> Bool {
        guard columns.indices.contains(column), columns[column].indices.contains(index), columns[column][index].isFaceUp else { return false }
        guard index < columns[column].count - 1 else { return true }
        for position in index..<(columns[column].count - 1) {
            let upper = columns[column][position]
            let lower = columns[column][position + 1]
            guard upper.suit == lower.suit, upper.rank == lower.rank + 1 else {
                return false
            }
        }
        return true
    }

    func canMove(from source: Int, cardIndex: Int, to target: Int) -> Bool {
        guard source != target, canSelect(column: source, index: cardIndex), columns.indices.contains(target) else { return false }
        guard let moving = columns[source].dropFirst(cardIndex).first else { return false }
        guard let targetCard = columns[target].last else { return true }
        return targetCard.isFaceUp && targetCard.rank == moving.rank + 1
    }

    @discardableResult
    func move(from source: Int, cardIndex: Int, to target: Int) -> Bool {
        guard !isAnimating else { return false }
        guard canMove(from: source, cardIndex: cardIndex, to: target) else {
            message = "这组牌不能放到这里"
            playSound(named: "Basso")
            return false
        }
        playSound(named: "Tink")
        resetHintCycle()
        saveUndoState()
        let movingCards = Array(columns[source][cardIndex...])
        columns[source].removeSubrange(cardIndex...)
        columns[target].append(contentsOf: movingCards)
        if !columns[source].isEmpty { columns[source][columns[source].count - 1].isFaceUp = true }
        score -= 1
        moves += 1
        selected = nil
        hint = nil
        let startedCollection = removeCompletedRunIfNeeded(in: target)
        if !startedCollection || !animationsEnabled { checkWin() }
        return true
    }

    func tap(column: Int, index: Int) {
        guard !isAnimating else { return }
        message = nil
        if let current = selected {
            if current.column == column && current.index == index {
                selected = nil
            } else if move(from: current.column, cardIndex: current.index, to: column) {
                selected = nil
            } else if canSelect(column: column, index: index) {
                selected = (column, index)
            }
        } else if canSelect(column: column, index: index) {
            selected = (column, index)
        }
    }

    func beginDrag(column: Int, index: Int) {
        guard !isAnimating else { return }
        guard canSelect(column: column, index: index) else { return }
        dragging = (column, index)
        selected = (column, index)
        message = nil
    }

    func updateDrag(_ translation: CGSize) {
        guard dragging != nil else { return }
        dragTranslation = translation
    }

    func endDrag(targetColumn: Int) {
        var moved = false
        if let dragging, dragging.column != targetColumn {
            suppressLayoutAnimation = true
            moved = move(from: dragging.column, cardIndex: dragging.index, to: targetColumn)
        }
        self.dragging = nil
        dragTranslation = .zero
        guard moved else {
            suppressLayoutAnimation = false
            return
        }
        Task { [weak self] in
            try? await Task<Never, Never>.sleep(nanoseconds: 45_000_000)
            self?.suppressLayoutAnimation = false
        }
    }

    func deal() {
        guard !isAnimating, stock.count >= 10 else { return }
        guard columns.allSatisfy({ !$0.isEmpty }) else {
            message = "新一轮发牌前，每一列中都必须有牌"
            playSound(named: "Basso")
            return
        }
        resetHintCycle()
        saveUndoState()
        score -= 1
        moves += 1
        selected = nil
        hint = nil
        isAnimating = true

        guard animationsEnabled else {
            for column in 0..<10 { dealOneCard(to: column) }
            finishDeal()
            return
        }

        dealTask = Task { [weak self] in
            guard let self else { return }
            for column in 0..<10 {
                guard !Task.isCancelled else { return }
                guard let card = self.takeCardForAnimatedDeal() else { return }
                try? await Task<Never, Never>.sleep(nanoseconds: 18_000_000)
                guard !Task.isCancelled else { return }
                self.placeAnimatedDealCard(card, in: column)
                try? await Task<Never, Never>.sleep(nanoseconds: 36_000_000)
            }
            guard !Task.isCancelled else { return }
            self.finishDeal()
        }
    }

    func undo() {
        guard let snapshot = undoStack.popLast() else { return }
        resetHintCycle()
        columns = snapshot.columns
        stock = snapshot.stock
        completedRuns = snapshot.completedRuns
        score = snapshot.score - 10
        moves = snapshot.moves + 1
        selected = nil
        hint = nil
        message = "已撤销上一步（−10 分）"
        isWon = false
        isLost = false
    }

    func showHint() {
        guard !isAnimating else { return }
        hintTask?.cancel()
        hintTask = nil
        hintPulse = false

        let legalMoves = allLegalHintMoves()
        guard !legalMoves.isEmpty else {
            hintCycleMoves = []
            nextHintIndex = 0
            hint = nil
            message = stock.isEmpty ? "当前没有可移动的牌" : "暂时无可移动牌，可以发一轮新牌"
            return
        }

        if legalMoves != hintCycleMoves {
            hintCycleMoves = legalMoves
            nextHintIndex = 0
        }

        hint = hintCycleMoves[nextHintIndex]
        nextHintIndex = (nextHintIndex + 1) % hintCycleMoves.count
        message = nil
        hintTask = Task { [weak self] in
            guard let self else { return }
            try? await Task<Never, Never>.sleep(nanoseconds: 280_000_000)
            guard !Task.isCancelled else { return }
            self.hintPulse = true
            try? await Task<Never, Never>.sleep(nanoseconds: 390_000_000)
            guard !Task.isCancelled else { return }
            self.hintPulse = false
            try? await Task<Never, Never>.sleep(nanoseconds: 160_000_000)
            guard !Task.isCancelled else { return }
            self.hint = nil
            self.hintTask = nil
        }
    }

    private func allLegalHintMoves() -> [HintMove] {
        var moves: [HintMove] = []
        for source in columns.indices {
            for index in columns[source].indices where canSelect(column: source, index: index) {
                for target in columns.indices where canMove(from: source, cardIndex: index, to: target) {
                    moves.append(HintMove(sourceColumn: source, cardIndex: index, targetColumn: target))
                }
            }
        }
        return moves
    }

    private func resetHintCycle() {
        hintTask?.cancel()
        hintTask = nil
        hintCycleMoves = []
        nextHintIndex = 0
        hint = nil
        hintPulse = false
    }

    func formatTime() -> String {
        Self.formatTime(elapsedSeconds)
    }

    static func formatTime(_ elapsedSeconds: Int) -> String {
        let hours = elapsedSeconds / 3600
        let minutes = (elapsedSeconds % 3600) / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    func saveCurrentGameForExit() {
        defaults.set(difficulty.rawValue, forKey: Self.lastDifficultyKey)
        guard !isWon, !isLost else {
            clearSavedGame()
            return
        }

        let state = SavedGameState(
            columns: columns,
            stock: stock,
            completedRuns: completedRuns,
            score: score,
            moves: moves,
            elapsedSeconds: elapsedSeconds,
            difficulty: difficulty
        )
        guard state.columns.count == 10, state.representedCardCount == 104,
              let data = try? JSONEncoder().encode(state) else {
            return
        }
        defaults.set(data, forKey: Self.savedGameKey)
    }

    private func restoreSavedGame() -> Bool {
        guard let data = defaults.data(forKey: Self.savedGameKey),
              let state = try? JSONDecoder().decode(SavedGameState.self, from: data),
              state.columns.count == 10,
              state.completedRuns.count < 8,
              state.representedCardCount == 104 else {
            clearSavedGame()
            return false
        }

        columns = state.columns
        stock = state.stock
        completedRuns = state.completedRuns
        score = state.score
        moves = state.moves
        elapsedSeconds = state.elapsedSeconds
        difficulty = state.difficulty
        defaults.set(state.difficulty.rawValue, forKey: Self.lastDifficultyKey)
        undoStack = []
        selected = nil
        dragging = nil
        dragTranslation = .zero
        hint = nil
        hintPulse = false
        hintCycleMoves = []
        nextHintIndex = 0
        collectionAnimations = []
        message = "已恢复上次牌局"
        isWon = false
        isLost = false
        isAnimating = false
        animationSourceCard = nil
        suppressLayoutAnimation = false
        hasRecordedCurrentWin = false
        return true
    }

    private func clearSavedGame() {
        defaults.removeObject(forKey: Self.savedGameKey)
    }

    private func scheduleMessageDismissal(for value: String?) {
        messageDismissTask?.cancel()
        guard let expectedMessage = value else {
            messageDismissTask = nil
            return
        }

        messageDismissTask = Task { [weak self] in
            try? await Task<Never, Never>.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled, let self, self.message == expectedMessage else { return }
            self.message = nil
        }
    }

    private func saveUndoState() {
        undoStack.append(GameSnapshot(columns: columns, stock: stock, completedRuns: completedRuns, score: score, moves: moves))
        if undoStack.count > 100 { undoStack.removeFirst() }
    }

    private func dealOneCard(to column: Int) {
        guard !stock.isEmpty else { return }
        var card = stock.removeLast()
        card.isFaceUp = true
        playSound(named: "Morse")
        columns[column].append(card)
    }

    private func takeCardForAnimatedDeal() -> PlayingCard? {
        guard var card = stock.last else { return nil }
        card.isFaceUp = true
        animationSourceCard = card
        stock.removeLast()
        return card
    }

    private func placeAnimatedDealCard(_ card: PlayingCard, in column: Int) {
        playSound(named: "Morse")
        animationSourceCard = nil
        columns[column].append(card)
    }

    private func finishDeal() {
        var startedCollection = false
        for column in 0..<10 {
            startedCollection = removeCompletedRunIfNeeded(in: column) || startedCollection
        }
        isAnimating = !collectionAnimations.isEmpty
        dealTask = nil
        playSound(named: "Pop")
        if !startedCollection || !animationsEnabled { checkWin() }
    }

    @discardableResult
    private func removeCompletedRunIfNeeded(in column: Int) -> Bool {
        guard columns[column].count >= 13 else { return false }
        let run = columns[column].suffix(13)
        guard let first = run.first, first.rank == 13, run.last?.rank == 1,
              run.allSatisfy({ $0.isFaceUp && $0.suit == first.suit }),
              zip(run, run.dropFirst()).allSatisfy({ $0.rank == $1.rank + 1 }) else { return false }
        let sourceColumnCards = columns[column]
        let collectedCards = Array(run)
        columns[column].removeLast(13)
        if !columns[column].isEmpty { columns[column][columns[column].count - 1].isFaceUp = true }
        let targetIndex = completedRuns.count
        completedRuns.append(first.suit)
        score += 100

        guard animationsEnabled else {
            playSound(named: "Glass")
            return true
        }

        let collection = CollectionAnimation(
            cards: collectedCards,
            sourceColumn: column,
            sourceColumnCards: sourceColumnCards,
            targetIndex: targetIndex
        )
        collectionAnimations.append(collection)
        isAnimating = true
        let generation = animationGeneration
        Task { [weak self] in
            try? await Task<Never, Never>.sleep(nanoseconds: 25_000_000)
            for movedCount in 1...collectedCards.count {
                guard !Task.isCancelled, let self, self.animationGeneration == generation else { return }
                guard let animationIndex = self.collectionAnimations.firstIndex(where: { $0.id == collection.id }) else { return }
                self.collectionAnimations[animationIndex].movedCardCount = movedCount
                if movedCount.isMultiple(of: 2) || movedCount == 1 {
                    self.playSound(named: "Morse")
                }
                if movedCount < collectedCards.count {
                    try? await Task<Never, Never>.sleep(nanoseconds: 50_000_000)
                }
            }
            try? await Task<Never, Never>.sleep(nanoseconds: 700_000_000)
            guard !Task.isCancelled, let self, self.animationGeneration == generation else { return }
            self.collectionAnimations.removeAll { $0.id == collection.id }
            self.isAnimating = !self.collectionAnimations.isEmpty || self.dealTask != nil
            self.playSound(named: "Glass")
            self.checkWin()
        }
        return true
    }

    private func checkWin() {
        if completedRuns.count == 8 {
            let firstWinCheck = !isWon
            isWon = true
            isLost = false
            message = "恭喜！八组牌已全部收齐"
            if !hasRecordedCurrentWin {
                recordCurrentWin()
                hasRecordedCurrentWin = true
            }
            if firstWinCheck { playSound(named: "Hero") }
        } else if stock.isEmpty && !hasLegalMove {
            isLost = true
            message = "没有可以移动的牌了"
        }
    }

    private func recordCurrentWin() {
        leaderboardEntries.append(
            LeaderboardEntry(
                difficulty: difficulty,
                score: score,
                elapsedSeconds: elapsedSeconds,
                moves: moves
            )
        )

        leaderboardEntries = Difficulty.allCases.flatMap { difficulty in
            leaderboardEntries
                .filter { $0.difficulty == difficulty }
                .sorted(by: Self.ranksBefore)
                .prefix(20)
        }
        if let data = try? JSONEncoder().encode(leaderboardEntries) {
            defaults.set(data, forKey: "leaderboardEntries")
        }
    }

    static func ranksBefore(_ left: LeaderboardEntry, _ right: LeaderboardEntry) -> Bool {
        if left.score != right.score { return left.score > right.score }
        if left.elapsedSeconds != right.elapsedSeconds { return left.elapsedSeconds < right.elapsedSeconds }
        if left.moves != right.moves { return left.moves < right.moves }
        return left.completedAt > right.completedAt
    }

    private static func loadLeaderboard(from defaults: UserDefaults) -> [LeaderboardEntry] {
        guard let data = defaults.data(forKey: "leaderboardEntries"),
              let entries = try? JSONDecoder().decode([LeaderboardEntry].self, from: data) else {
            return []
        }
        return entries
    }

    private var hasLegalMove: Bool {
        for source in columns.indices {
            for index in columns[source].indices where canSelect(column: source, index: index) {
                for target in columns.indices where canMove(from: source, cardIndex: index, to: target) {
                    return true
                }
            }
        }
        return false
    }

    private func preloadSounds() {
        for name in ["Tink", "Morse", "Pop", "Basso", "Glass", "Hero"] {
            let url = URL(fileURLWithPath: "/System/Library/Sounds/\(name).aiff")
            var soundID: SystemSoundID = 0
            if AudioServicesCreateSystemSoundID(url as CFURL, &soundID) == kAudioServicesNoError {
                soundCache[name] = soundID
            }
        }
    }

    private func playSound(named name: String) {
        guard soundsEnabled else { return }
        guard let soundID = soundCache[name] else { return }
        AudioServicesPlaySystemSound(soundID)
    }

#if DEBUG
    func loadStateForTesting(
        columns: [[PlayingCard]],
        stock: [PlayingCard] = [],
        completedRuns: [CardSuit] = [],
        score: Int = 500,
        moves: Int = 0,
        elapsedSeconds: Int = 0,
        difficulty: Difficulty = .beginner
    ) {
        precondition(columns.count == 10)
        self.columns = columns
        self.stock = stock
        self.completedRuns = completedRuns
        self.score = score
        self.moves = moves
        self.elapsedSeconds = elapsedSeconds
        self.difficulty = difficulty
        undoStack = []
        selected = nil
        dragging = nil
        dragTranslation = .zero
        hint = nil
        hintPulse = false
        hintCycleMoves = []
        nextHintIndex = 0
        collectionAnimations = []
        message = nil
        isWon = false
        isLost = false
        isAnimating = false
        animationSourceCard = nil
        suppressLayoutAnimation = false
        hasRecordedCurrentWin = false
    }
#endif
}
