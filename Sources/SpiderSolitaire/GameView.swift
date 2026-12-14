import AppKit
import SwiftUI

struct GameView: View {
    @StateObject private var game = GameStore()
    @State private var showNewGame = false
    @State private var showSettings = false
    @State private var showHelp = false
    @State private var showLeaderboard = false
    @State private var showQuitConfirmation = false
    @State private var showWinOverlay = true
    @State private var celebrationStartedAt = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            TableBackground(theme: game.tableTheme)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                statusBar
                BoardView(game: game)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomBar
            }

            if game.isWon {
                VictoryFireworksView(startDate: celebrationStartedAt)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .transition(.opacity)

                if showWinOverlay {
                    WinOverlay(
                        score: game.score,
                        time: game.formatTime(),
                        moves: game.moves,
                        close: {
                            withAnimation(.easeOut(duration: 0.22)) {
                                showWinOverlay = false
                            }
                        },
                        showLeaderboard: { showLeaderboard = true },
                        newGame: { showNewGame = true }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                } else {
                    Button {
                        withAnimation(.easeOut(duration: 0.22)) {
                            showWinOverlay = true
                        }
                    } label: {
                        Label("查看胜利结果", systemImage: "trophy.fill")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color(red: 1.0, green: 0.91, blue: 0.62))
                            .padding(.horizontal, 15)
                            .frame(height: 38)
                            .background(Color(red: 0.025, green: 0.12, blue: 0.21).opacity(0.88), in: Capsule())
                            .overlay(Capsule().stroke(Color(red: 1.0, green: 0.82, blue: 0.34).opacity(0.55)))
                            .shadow(color: .black.opacity(0.28), radius: 12, y: 6)
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, 62)
                    .padding(.trailing, 18)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }

            if game.isLost {
                LostOverlay(undoEnabled: game.canUndo, undo: game.undo) {
                    showNewGame = true
                }
            } else if let message = game.message, !game.isWon {
                messageToast(message)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .preferredColorScheme(.dark)
        .environment(\.cardBackStyle, game.cardBackStyle)
        .sheet(isPresented: $showNewGame) { NewGameSheet(game: game, isPresented: $showNewGame) }
        .sheet(isPresented: $showSettings) { SettingsView(game: game) }
        .sheet(isPresented: $showHelp) { HelpView() }
        .sheet(isPresented: $showLeaderboard) { LeaderboardView(game: game) }
        .sheet(isPresented: $showQuitConfirmation) {
            QuitConfirmationSheet(
                isPresented: $showQuitConfirmation,
                message: game.isWon || game.isLost
                    ? "本局已经结束，下次打开将开始相同难度的新牌局。"
                    : "当前牌局会自动保存，下次打开可以继续。"
            ) {
                game.saveCurrentGameForExit()
                NotificationCenter.default.post(name: .quitGameNow, object: nil)
            }
        }
        .onReceive(timer) { _ in game.tick() }
        .onReceive(NotificationCenter.default.publisher(for: .showNewGame)) { _ in showNewGame = true }
        .onReceive(NotificationCenter.default.publisher(for: .requestQuitConfirmation)) { _ in
            showQuitConfirmation = true
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
            game.saveCurrentGameForExit()
        }
        .onChange(of: game.isWon) { won in
            guard won else {
                showWinOverlay = true
                return
            }
            celebrationStartedAt = Date()
            showWinOverlay = true
        }
        .animation(game.animationsEnabled ? .snappy : nil, value: game.message)
    }

    private func messageToast(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "info.circle.fill").foregroundStyle(.yellow)
            Text(message).fontWeight(.semibold)
            Button { game.message = nil } label: {
                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .focusable(false)
        }
        .padding(.horizontal, 16)
        .frame(height: 42)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.2)))
        .shadow(radius: 12)
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.top, 58)
    }

    private var statusBar: some View {
        HStack(spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(.yellow)
                Text("蜘蛛纸牌")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
            }
            Spacer()
            Label("分数 \(game.score)", systemImage: "star.fill")
            Label("操作 \(game.moves)", systemImage: "hand.tap.fill")
            if game.timerEnabled {
                Label(game.formatTime(), systemImage: "clock.fill")
                    .monospacedDigit()
            }
            Text(game.difficulty.title)
                .foregroundStyle(.white.opacity(0.75))
        }
        .font(.system(size: 14, weight: .bold, design: .rounded))
        .foregroundStyle(.white)
        .padding(.horizontal, 22)
        .frame(height: 48)
        .background(.black.opacity(0.14))
    }

    private var bottomBar: some View {
        HStack(spacing: 8) {
            ToolbarButton(title: "新局", systemImage: "play.fill") { showNewGame = true }
            ToolbarButton(title: "选项", systemImage: "wrench.and.screwdriver.fill") { showSettings = true }
            ToolbarButton(title: "玩法", systemImage: "questionmark.circle.fill") { showHelp = true }
            ToolbarButton(title: "排行", systemImage: "trophy.fill") { showLeaderboard = true }
            Spacer()
            ToolbarButton(title: "撤销", systemImage: "arrow.uturn.backward", isEnabled: game.canUndo) { game.undo() }
            ToolbarButton(title: "提示", systemImage: "lightbulb.fill") { game.showHint() }
        }
        .padding(.horizontal, 14)
        .frame(height: 66)
        .background(
            LinearGradient(colors: [Color(red: 0.54, green: 0.29, blue: 0.13), Color(red: 0.30, green: 0.13, blue: 0.055)], startPoint: .top, endPoint: .bottom)
                .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.22)).frame(height: 1) }
        )
    }

}

struct BoardView: View {
    @ObservedObject var game: GameStore
    @Namespace private var cardNamespace

    var body: some View {
        GeometryReader { proxy in
            let boardWidth = proxy.size.width
            let slotWidth = boardWidth / 10
            let cardWidth = min(92.0, max(62.0, slotWidth - 14))
            let cardHeight = cardWidth * 1.43
            let availableHeight = max(300, proxy.size.height - 34)

            ZStack(alignment: .topLeading) {
                ForEach(0..<10, id: \.self) { column in
                    CardColumnView(
                        game: game,
                        column: column,
                        cardWidth: cardWidth,
                        cardHeight: cardHeight,
                        availableHeight: availableHeight,
                        slotWidth: slotWidth,
                        namespace: cardNamespace,
                        simulationPlacementEnabled: game.simulationPlacementEnabled
                    )
                    .frame(width: slotWidth, height: availableHeight, alignment: .top)
                    .offset(x: CGFloat(column) * slotWidth)
                    .zIndex(columnZIndex(column))
                }

                ForEach(Array(game.completedRuns.enumerated()), id: \.offset) { index, suit in
                    CompletedCard(suit: suit)
                        .frame(width: cardWidth * 0.56, height: cardHeight * 0.56)
                        .opacity(game.collectionAnimations.contains { $0.targetIndex == index } ? 0 : 1)
                        .rotationEffect(completedRotation(index))
                        .position(
                            x: completedTargetX(index, cardWidth: cardWidth),
                            y: completedTargetY(cardHeight: cardHeight, boardHeight: proxy.size.height)
                        )
                        .transaction { transaction in transaction.animation = nil }
                        .zIndex(90 + Double(index))
                }

                ForEach(game.collectionAnimations) { collection in
                    collectionOverlay(
                        collection,
                        boardWidth: boardWidth,
                        cardWidth: cardWidth,
                        cardHeight: cardHeight,
                        boardHeight: proxy.size.height,
                        availableHeight: availableHeight,
                        slotWidth: slotWidth
                    )
                    .zIndex(800)
                }

                stockPile(cardWidth: cardWidth, cardHeight: cardHeight)
                    .position(x: boardWidth - cardWidth * 0.85, y: proxy.size.height - cardHeight * 0.54 - 12)
            }
            .padding(.top, 10)
            .animation(
                game.animationsEnabled && !game.suppressLayoutAnimation
                    ? .spring(response: game.isAnimating ? 0.44 : 0.30, dampingFraction: 0.86)
                    : nil,
                value: game.columns
            )
            .animation(
                game.animationsEnabled ? .easeInOut(duration: 0.40) : nil,
                value: game.stock
            )
            .allowsHitTesting(!game.isAnimating)
        }
        .padding(.horizontal, 8)
    }

    private func collectionOverlay(
        _ collection: CollectionAnimation,
        boardWidth: CGFloat,
        cardWidth: CGFloat,
        cardHeight: CGFloat,
        boardHeight: CGFloat,
        availableHeight: CGFloat,
        slotWidth: CGFloat
    ) -> some View {
        let targetX = completedTargetX(collection.targetIndex, cardWidth: cardWidth)
        let targetY = completedTargetY(cardHeight: cardHeight, boardHeight: boardHeight)
        return SequentialCollectionOverlay(
            collection: collection,
            boardWidth: boardWidth,
            boardHeight: boardHeight,
            cardWidth: cardWidth,
            cardHeight: cardHeight,
            availableHeight: availableHeight,
            slotWidth: slotWidth,
            target: CGPoint(x: targetX, y: targetY),
            targetRotation: completedRotation(collection.targetIndex),
            simulationPlacementEnabled: game.simulationPlacementEnabled,
            animationsEnabled: game.animationsEnabled
        )
    }

    private func completedTargetX(_ index: Int, cardWidth: CGFloat) -> CGFloat {
        cardWidth * 0.48 + CGFloat(index) * cardWidth * 0.18
    }

    private func completedTargetY(cardHeight: CGFloat, boardHeight: CGFloat) -> CGFloat {
        boardHeight - cardHeight * 0.34 - 10
    }

    private func completedRotation(_ index: Int) -> Angle {
        guard game.simulationPlacementEnabled else { return .zero }
        let pattern = [-1.1, 0.7, -0.45, 1.0, -0.8, 0.5, -0.3, 0.85]
        return .degrees(pattern[index % pattern.count])
    }

    private func columnZIndex(_ column: Int) -> Double {
        if game.dragging?.column == column { return 700 }
        if game.hint?.sourceColumn == column { return 600 }
        if game.hint?.targetColumn == column { return 500 }
        return Double(column)
    }

    private func stockPile(cardWidth: CGFloat, cardHeight: CGFloat) -> some View {
        Button(action: game.deal) {
            ZStack(alignment: .trailing) {
                ForEach(0..<max(game.remainingDeals, 1), id: \.self) { index in
                    if game.remainingDeals > 0 {
                        if index == game.remainingDeals - 1, let topCard = game.stock.last {
                            CardBackView()
                                .frame(width: cardWidth, height: cardHeight)
                                .matchedGeometryEffect(id: topCard.id, in: cardNamespace)
                                .rotationEffect(stockRotation(for: index))
                                .offset(y: stockVerticalOffset(for: index))
                                .offset(x: CGFloat(index - game.remainingDeals + 1) * -9)
                        } else {
                            CardBackView()
                                .frame(width: cardWidth, height: cardHeight)
                                .rotationEffect(stockRotation(for: index))
                                .offset(y: stockVerticalOffset(for: index))
                                .offset(x: CGFloat(index - game.remainingDeals + 1) * -9)
                        }
                    }
                }
                if game.remainingDeals == 0 {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.white.opacity(0.28), lineWidth: 2)
                        .frame(width: cardWidth, height: cardHeight)
                        .overlay(Text("发完").foregroundStyle(.white.opacity(0.45)))
                }

                if let sourceCard = game.animationSourceCard {
                    CardBackView()
                        .frame(width: cardWidth, height: cardHeight)
                        .matchedGeometryEffect(id: sourceCard.id, in: cardNamespace)
                        .rotationEffect(game.simulationPlacementEnabled ? .degrees(0.7) : .zero)
                }
            }
            .frame(width: cardWidth + 38, height: cardHeight)
        }
        .buttonStyle(.plain)
        .focusable(false)
        .disabled(game.remainingDeals == 0)
        .help(game.remainingDeals > 0 ? "发一轮新牌（剩余 \(game.remainingDeals) 轮）" : "没有剩余牌")
    }

    private func stockRotation(for index: Int) -> Angle {
        guard game.simulationPlacementEnabled else { return .zero }
        let pattern = [-0.9, 0.55, -0.35, 0.8, -0.6]
        return .degrees(pattern[index % pattern.count])
    }

    private func stockVerticalOffset(for index: Int) -> CGFloat {
        guard game.simulationPlacementEnabled else { return 0 }
        let pattern: [CGFloat] = [1.2, -0.7, 0.5, -1.0, 0.3]
        return pattern[index % pattern.count]
    }
}

private struct SequentialCollectionOverlay: View {
    let collection: CollectionAnimation
    let boardWidth: CGFloat
    let boardHeight: CGFloat
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    let availableHeight: CGFloat
    let slotWidth: CGFloat
    let target: CGPoint
    let targetRotation: Angle
    let simulationPlacementEnabled: Bool
    let animationsEnabled: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(collection.cards.enumerated()), id: \.element.id) { index, card in
                let sequenceIndex = collection.cards.count - 1 - index
                let hasMoved = sequenceIndex < collection.movedCardCount
                let destinationOffset = CGFloat(sequenceIndex - (collection.cards.count - 1))

                PlayingCardView(
                    card: card,
                    highlighted: false,
                    animationsEnabled: animationsEnabled
                )
                .frame(width: cardWidth, height: cardHeight)
                .scaleEffect(hasMoved ? 0.56 : 1)
                .rotationEffect(
                    hasMoved
                        ? destinationRotation(sequenceIndex: sequenceIndex)
                        : naturalRotation(for: card)
                )
                .position(
                    x: hasMoved
                        ? target.x + destinationOffset * 0.35
                        : sourceX(for: card),
                    y: hasMoved
                        ? target.y + destinationOffset * 0.10
                        : sourceY(forCollectionIndex: index, card: card)
                )
                .zIndex(hasMoved ? 1_000 + Double(sequenceIndex) : Double(index))
                .shadow(
                    color: .black.opacity(hasMoved ? 0.32 : 0.08),
                    radius: hasMoved ? 8 : 2,
                    y: hasMoved ? 5 : 1
                )
                .animation(
                    animationsEnabled ? .easeInOut(duration: 0.24) : nil,
                    value: collection.movedCardCount
                )
            }

            if collection.movedCardCount == collection.cards.count {
                CompletionBurstView(startDate: collection.createdAt.addingTimeInterval(0.88))
                    .frame(width: cardWidth * 1.5, height: cardWidth * 1.5)
                    .position(x: target.x, y: target.y)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: boardWidth, height: boardHeight, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    private func sourceX(for card: PlayingCard) -> CGFloat {
        CGFloat(collection.sourceColumn) * slotWidth + slotWidth / 2 + naturalXOffset(for: card)
    }

    private func sourceY(forCollectionIndex index: Int, card: PlayingCard) -> CGFloat {
        let runStartIndex = collection.sourceColumnCards.count - collection.cards.count
        let originalIndex = runStartIndex + index
        return cardHeight / 2
            + yOffset(for: originalIndex, cards: collection.sourceColumnCards)
            + naturalYOffset(for: card)
    }

    private func yOffset(for index: Int, cards: [PlayingCard]) -> CGFloat {
        let faceDownStep = max(13, cardHeight * 0.13)
        let preferredFaceUpStep = max(27, cardHeight * 0.28)
        let desired = cards.enumerated().dropLast().reduce(CGFloat.zero) { result, pair in
            result + (pair.element.isFaceUp ? preferredFaceUpStep : faceDownStep)
        }
        let scale = desired + cardHeight > availableHeight
            ? max(0.55, (availableHeight - cardHeight) / max(desired, 1))
            : 1
        return cards.prefix(index).reduce(CGFloat.zero) { result, card in
            result + (card.isFaceUp ? preferredFaceUpStep : faceDownStep) * scale
        }
    }

    private func destinationRotation(sequenceIndex: Int) -> Angle {
        guard sequenceIndex < collection.cards.count - 1 else { return targetRotation }
        return .degrees(Double(sequenceIndex - 6) * 0.12)
    }

    private func naturalRotation(for card: PlayingCard) -> Angle {
        guard simulationPlacementEnabled else { return .zero }
        let bytes = uuidBytes(card.id)
        let normalized = (Double(bytes[0]) - 127.5) / 127.5
        return .degrees(normalized * 1.45)
    }

    private func naturalXOffset(for card: PlayingCard) -> CGFloat {
        guard simulationPlacementEnabled else { return 0 }
        let bytes = uuidBytes(card.id)
        return CGFloat((Double(bytes[1]) - 127.5) / 127.5 * 2.2)
    }

    private func naturalYOffset(for card: PlayingCard) -> CGFloat {
        guard simulationPlacementEnabled else { return 0 }
        let bytes = uuidBytes(card.id)
        return CGFloat((Double(bytes[2]) - 127.5) / 127.5 * 0.8)
    }

    private func uuidBytes(_ id: UUID) -> [UInt8] {
        withUnsafeBytes(of: id.uuid) { Array($0) }
    }
}

struct CardColumnView: View {
    @ObservedObject var game: GameStore
    let column: Int
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    let availableHeight: CGFloat
    let slotWidth: CGFloat
    let namespace: Namespace.ID
    let simulationPlacementEnabled: Bool

    var body: some View {
        ZStack(alignment: .top) {
            if game.columns[column].isEmpty {
                RoundedRectangle(cornerRadius: 9)
                    .fill(.black.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9)
                            .stroke(.white.opacity(0.30), lineWidth: 2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(Color.cyan.opacity(0.12), lineWidth: 1)
                            .padding(3)
                    )
                    .frame(width: cardWidth, height: cardHeight)
            }

            if let hint = game.hint,
               hint.targetColumn == column,
               game.columns.indices.contains(hint.sourceColumn),
               game.columns[hint.sourceColumn].indices.contains(hint.cardIndex) {
                RoundedRectangle(cornerRadius: 9)
                    .fill(Color.cyan.opacity(game.hintPulse ? 0.10 : 0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9)
                            .stroke(
                                Color.cyan.opacity(game.hintPulse ? 0.98 : 0.72),
                                style: StrokeStyle(lineWidth: 3, dash: [8, 5])
                            )
                    )
                    .frame(width: cardWidth, height: cardHeight)
                    .offset(y: hintTargetYOffset(hint))
                    .scaleEffect(game.hintPulse ? 1.025 : 1)
                    .shadow(color: .cyan.opacity(game.hintPulse ? 0.48 : 0.22), radius: 10)
                    .animation(
                        game.animationsEnabled ? .easeInOut(duration: 0.24) : nil,
                        value: game.hintPulse
                    )
                    .allowsHitTesting(false)
                    .zIndex(450)
                    .accessibilityLabel("提示目标位置")
            }

            if let hint = game.hint,
               hint.sourceColumn == column,
               game.hintPulse,
               game.columns[column].indices.contains(hint.cardIndex) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.black.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.cyan.opacity(0.72), lineWidth: 2.5)
                    )
                    .frame(width: cardWidth, height: cardHeight)
                    .offset(y: yOffset(for: hint.cardIndex))
                    .zIndex(0.5)
            }

            ForEach(Array(game.columns[column].enumerated()), id: \.element.id) { index, card in
                let isMoving = game.dragging?.column == column && index >= (game.dragging?.index ?? .max)
                let isSelected = game.selected?.column == column && index >= (game.selected?.index ?? .max)
                let isHinted = game.hint?.sourceColumn == column && index >= (game.hint?.cardIndex ?? .max)

                PlayingCardView(
                    card: card,
                    highlighted: isSelected || (isHinted && game.hintPulse),
                    animationsEnabled: game.animationsEnabled
                )
                    .frame(width: cardWidth, height: cardHeight)
                    .offset(y: yOffset(for: index))
                    .offset(x: naturalXOffset(for: card))
                    .offset(y: naturalYOffset(for: card))
                    .rotationEffect(naturalRotation(for: card))
                    .offset(hintTranslation(for: index))
                    .offset(isMoving ? game.dragTranslation : .zero)
                    .matchedGeometryEffect(id: card.id, in: namespace)
                    .zIndex(isMoving || (isHinted && game.hintPulse) ? 500 + Double(index) : Double(index))
                    .shadow(
                        color: isHinted && game.hintPulse
                            ? .cyan.opacity(0.40)
                            : (isMoving || isSelected ? .black.opacity(0.32) : .clear),
                        radius: isMoving ? 10 : (isHinted ? 9 : 5),
                        x: 0,
                        y: isMoving ? 6 : 3
                    )
                    .animation(
                        game.animationsEnabled ? .spring(response: 0.28, dampingFraction: 0.62) : nil,
                        value: game.hintPulse
                    )
            }

            // Only the exposed strip of each overlapped card receives input. This
            // prevents the bottom card's full rectangle from stealing a tap meant
            // for the beginning of a movable same-suit run.
            ForEach(Array(game.columns[column].enumerated()), id: \.element.id) { index, card in
                Color.clear
                    .frame(width: cardWidth, height: hitHeight(for: index))
                    .contentShape(Rectangle())
                    .offset(y: yOffset(for: index))
                    .offset(x: naturalXOffset(for: card))
                    .rotationEffect(naturalRotation(for: card))
                    .zIndex(1_000 + Double(index))
                    .accessibilityLabel("\(card.rankText)\(card.suit.rawValue)")
                    .onTapGesture { game.tap(column: column, index: index) }
                    .gesture(cardDragGesture(index: index))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func hitHeight(for index: Int) -> CGFloat {
        guard index < game.columns[column].count - 1 else { return cardHeight }
        return max(12, yOffset(for: index + 1) - yOffset(for: index))
    }

    private func naturalRotation(for card: PlayingCard) -> Angle {
        guard simulationPlacementEnabled else { return .zero }
        let bytes = uuidBytes(card.id)
        let normalized = (Double(bytes[0]) - 127.5) / 127.5
        return .degrees(normalized * 1.45)
    }

    private func naturalXOffset(for card: PlayingCard) -> CGFloat {
        guard simulationPlacementEnabled else { return 0 }
        let bytes = uuidBytes(card.id)
        return CGFloat((Double(bytes[1]) - 127.5) / 127.5 * 2.2)
    }

    private func naturalYOffset(for card: PlayingCard) -> CGFloat {
        guard simulationPlacementEnabled else { return 0 }
        let bytes = uuidBytes(card.id)
        return CGFloat((Double(bytes[2]) - 127.5) / 127.5 * 0.8)
    }

    private func uuidBytes(_ id: UUID) -> [UInt8] {
        withUnsafeBytes(of: id.uuid) { Array($0) }
    }

    private func cardDragGesture(index: Int) -> some Gesture {
        DragGesture(minimumDistance: 5)
            .onChanged { value in
                if game.dragging == nil { game.beginDrag(column: column, index: index) }
                game.updateDrag(value.translation)
            }
            .onEnded { value in
                let rawTarget = CGFloat(column) + value.translation.width / slotWidth
                let target = min(9, max(0, Int(rawTarget.rounded())))
                game.endDrag(targetColumn: target)
            }
    }

    private func yOffset(for index: Int) -> CGFloat {
        yOffset(for: index, cards: game.columns[column])
    }

    private func yOffset(for index: Int, cards: [PlayingCard]) -> CGFloat {
        guard !cards.isEmpty else { return 0 }
        let faceDownStep = max(13, cardHeight * 0.13)
        let preferredFaceUpStep = max(27, cardHeight * 0.28)
        let desired = cards.enumerated().dropLast().reduce(CGFloat.zero) { result, pair in
            result + (pair.element.isFaceUp ? preferredFaceUpStep : faceDownStep)
        }
        let scale = desired + cardHeight > availableHeight ? max(0.55, (availableHeight - cardHeight) / max(desired, 1)) : 1
        return cards.prefix(index).reduce(CGFloat.zero) { result, card in
            result + (card.isFaceUp ? preferredFaceUpStep : faceDownStep) * scale
        }
    }

    private func hintTargetYOffset(_ hint: HintMove) -> CGFloat {
        let movingCards = Array(game.columns[hint.sourceColumn][hint.cardIndex...])
        let futureCards = game.columns[hint.targetColumn] + movingCards
        return yOffset(for: game.columns[hint.targetColumn].count, cards: futureCards)
    }

    private func hintTranslation(for index: Int) -> CGSize {
        guard game.hintPulse,
              let hint = game.hint,
              hint.sourceColumn == column,
              index >= hint.cardIndex else { return .zero }

        let movingCards = Array(game.columns[hint.sourceColumn][hint.cardIndex...])
        let futureCards = game.columns[hint.targetColumn] + movingCards
        let relativeIndex = index - hint.cardIndex
        let targetIndex = game.columns[hint.targetColumn].count + relativeIndex
        let sourceY = yOffset(for: index, cards: game.columns[hint.sourceColumn])
        let targetY = yOffset(for: targetIndex, cards: futureCards)
        return CGSize(
            width: CGFloat(hint.targetColumn - hint.sourceColumn) * slotWidth,
            height: targetY - sourceY
        )
    }
}
