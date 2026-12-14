import Foundation

enum CardSuit: String, CaseIterable, Codable, Sendable {
    case spades = "♠"
    case hearts = "♥"
    case clubs = "♣"
    case diamonds = "♦"

    var isRed: Bool { self == .hearts || self == .diamonds }
}

struct PlayingCard: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let suit: CardSuit
    let rank: Int
    var isFaceUp: Bool

    init(id: UUID = UUID(), suit: CardSuit, rank: Int, isFaceUp: Bool = false) {
        self.id = id
        self.suit = suit
        self.rank = rank
        self.isFaceUp = isFaceUp
    }

    var rankText: String {
        switch rank {
        case 1: "A"
        case 11: "J"
        case 12: "Q"
        case 13: "K"
        default: String(rank)
        }
    }
}

enum Difficulty: String, CaseIterable, Codable, Sendable {
    case beginner
    case intermediate
    case advanced

    var title: String {
        switch self {
        case .beginner: "初级：单色"
        case .intermediate: "中级：双色"
        case .advanced: "高级：四色"
        }
    }

    var suits: [CardSuit] {
        switch self {
        case .beginner: [.spades]
        case .intermediate: [.spades, .hearts]
        case .advanced: CardSuit.allCases
        }
    }
}

enum TableTheme: String, CaseIterable, Identifiable, Codable, Sendable {
    case blue, green, red, walnut
    var id: String { rawValue }

    var title: String {
        switch self {
        case .blue: "蓝色牌桌"
        case .green: "绿色牌桌"
        case .red: "红色牌桌"
        case .walnut: "胡桃木"
        }
    }
}

enum CardBackStyle: String, CaseIterable, Identifiable, Codable, Sendable {
    case deepSeaDots
    case emeraldWeb
    case burgundyWeave
    case midnightSilverWeb
    case porcelain
    case royalBlueGold

    var id: String { rawValue }

    var title: String {
        switch self {
        case .deepSeaDots: "深海点阵"
        case .emeraldWeb: "翡翠金蛛网"
        case .burgundyWeave: "勃艮第织纹"
        case .midnightSilverWeb: "午夜银蛛网"
        case .porcelain: "青花瓷纹"
        case .royalBlueGold: "皇家蓝金"
        }
    }
}

struct LeaderboardEntry: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let difficulty: Difficulty
    let score: Int
    let elapsedSeconds: Int
    let moves: Int
    let completedAt: Date

    init(
        id: UUID = UUID(),
        difficulty: Difficulty,
        score: Int,
        elapsedSeconds: Int,
        moves: Int,
        completedAt: Date = Date()
    ) {
        self.id = id
        self.difficulty = difficulty
        self.score = score
        self.elapsedSeconds = elapsedSeconds
        self.moves = moves
        self.completedAt = completedAt
    }
}

struct SavedGameState: Codable, Equatable, Sendable {
    let columns: [[PlayingCard]]
    let stock: [PlayingCard]
    let completedRuns: [CardSuit]
    let score: Int
    let moves: Int
    let elapsedSeconds: Int
    let difficulty: Difficulty

    var representedCardCount: Int {
        columns.reduce(0) { $0 + $1.count } + stock.count + completedRuns.count * 13
    }
}

struct GameSnapshot: Sendable {
    let columns: [[PlayingCard]]
    let stock: [PlayingCard]
    let completedRuns: [CardSuit]
    let score: Int
    let moves: Int
}

struct HintMove: Equatable, Sendable {
    let sourceColumn: Int
    let cardIndex: Int
    let targetColumn: Int
}

struct CollectionAnimation: Identifiable, Equatable, Sendable {
    let id: UUID
    let cards: [PlayingCard]
    let sourceColumn: Int
    let sourceColumnCards: [PlayingCard]
    let targetIndex: Int
    let createdAt: Date
    var movedCardCount: Int

    init(
        cards: [PlayingCard],
        sourceColumn: Int,
        sourceColumnCards: [PlayingCard],
        targetIndex: Int
    ) {
        id = UUID()
        self.cards = cards
        self.sourceColumn = sourceColumn
        self.sourceColumnCards = sourceColumnCards
        self.targetIndex = targetIndex
        createdAt = Date()
        movedCardCount = 0
    }
}
