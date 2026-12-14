import Foundation
import SwiftUI

struct NewGameSheet: View {
    @ObservedObject var game: GameStore
    @Binding var isPresented: Bool
    @State private var selectedDifficulty: Difficulty = .beginner

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.055, green: 0.20, blue: 0.34), Color(red: 0.025, green: 0.105, blue: 0.22)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 13) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13).fill(Color.cyan.opacity(0.13))
                        RoundedRectangle(cornerRadius: 13).stroke(Color.cyan.opacity(0.23), lineWidth: 1)
                        Image(systemName: "sparkles")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(Color.yellow)
                    }
                    .frame(width: 43, height: 43)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("新开一局")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                        Text("选择难度，然后开始发牌")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.66))
                    }

                    Spacer()

                    Button { isPresented = false } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white.opacity(0.66))
                            .frame(width: 30, height: 30)
                            .background(.white.opacity(0.08), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                }
                .padding(.bottom, 22)

                HStack(spacing: 13) {
                    ForEach(Difficulty.allCases, id: \.self) { difficulty in
                        DifficultyChoiceCard(
                            difficulty: difficulty,
                            isSelected: selectedDifficulty == difficulty
                        ) {
                            selectedDifficulty = difficulty
                        }
                    }
                }

                Spacer(minLength: 22)

                HStack(spacing: 10) {
                    Spacer()
                    Button { isPresented = false } label: {
                        Text("取消")
                            .foregroundStyle(.white.opacity(0.78))
                            .frame(width: 86, height: 40)
                            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                            .contentShape(RoundedRectangle(cornerRadius: 12))
                    }
                        .keyboardShortcut(.cancelAction)
                        .buttonStyle(.plain)
                        .focusable(false)

                    Button(action: startSelectedGame) {
                        Text("开始\(difficultyName(selectedDifficulty))游戏")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(red: 0.02, green: 0.17, blue: 0.28))
                            .frame(minWidth: 142, minHeight: 40)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0.56, green: 0.90, blue: 1), Color(red: 0.33, green: 0.76, blue: 0.95)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                in: RoundedRectangle(cornerRadius: 12)
                            )
                            .shadow(color: .cyan.opacity(0.18), radius: 10, y: 5)
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.defaultAction)
                    .focusable(false)
                }
                .padding(.top, 20)
                .overlay(alignment: .top) {
                    Rectangle().fill(.white.opacity(0.09)).frame(height: 1)
                }
            }
            .padding(26)
        }
        .frame(width: 720, height: 460)
        .foregroundStyle(.white)
    }

    private func startSelectedGame() {
        game.newGame(difficulty: selectedDifficulty)
        isPresented = false
    }

    private func difficultyName(_ difficulty: Difficulty) -> String {
        switch difficulty {
        case .beginner: "单色"
        case .intermediate: "双色"
        case .advanced: "四色"
        }
    }
}

private struct DifficultyChoiceCard: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: difficulty == .advanced ? -3 : 1) {
                    ForEach(difficulty.suits, id: \.self) { suit in
                        Text(suit.rawValue)
                            .font(.system(size: difficulty == .advanced ? 31 : 47, weight: .black, design: .serif))
                            .foregroundStyle(suit.isRed ? Color(red: 1, green: 0.38, blue: 0.46) : .white)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 75, alignment: .center)
                .shadow(color: .black.opacity(0.24), radius: 9, y: 5)

                Text(name)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .padding(.top, 8)
                Text(level)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.cyan.opacity(0.86))
                    .padding(.top, 4)
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.63))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 9)
                Spacer(minLength: 0)
            }
            .padding(15)
            .frame(maxWidth: .infinity, minHeight: 202, alignment: .topLeading)
            .background(
                LinearGradient(
                    colors: isSelected
                        ? [Color.cyan.opacity(0.21), Color.blue.opacity(0.10)]
                        : [Color.white.opacity(isHovering ? 0.11 : 0.085), Color.white.opacity(0.035)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 17)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 17)
                    .stroke(
                        isSelected ? Color.cyan.opacity(0.92) : Color.white.opacity(isHovering ? 0.31 : 0.16),
                        lineWidth: isSelected ? 2 : 1
                    )
            }
            .overlay(alignment: .topTrailing) {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .black))
                    .foregroundStyle(Color(red: 0.02, green: 0.17, blue: 0.28))
                    .frame(width: 23, height: 23)
                    .background(Color.cyan.opacity(0.96), in: Circle())
                    .padding(12)
                    .opacity(isSelected ? 1 : 0)
                    .scaleEffect(isSelected ? 1 : 0.72)
            }
            .shadow(color: .black.opacity(isSelected ? 0.26 : 0.12), radius: isSelected ? 14 : 7, y: 7)
            .scaleEffect(isSelected || isHovering ? 1.012 : 1)
            .animation(.easeOut(duration: 0.16), value: isSelected)
            .animation(.easeOut(duration: 0.16), value: isHovering)
        }
        .buttonStyle(.plain)
        .focusable(false)
        .onHover { isHovering = $0 }
    }

    private var name: String {
        switch difficulty {
        case .beginner: "单色"
        case .intermediate: "双色"
        case .advanced: "四色"
        }
    }

    private var level: String {
        switch difficulty {
        case .beginner: "轻松 · 1 种花色"
        case .intermediate: "标准 · 2 种花色"
        case .advanced: "挑战 · 4 种花色"
        }
    }

    private var detail: String {
        switch difficulty {
        case .beginner: "适合熟悉规则，专注连续牌组。"
        case .intermediate: "需要规划同花色序列，难度适中。"
        case .advanced: "完整蜘蛛纸牌规则，适合进阶挑战。"
        }
    }
}

struct SettingsView: View {
    @ObservedObject var game: GameStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            DialogChromeBackground()
            VStack(spacing: 0) {
                DialogHeader(
                    icon: "gearshape.fill",
                    title: "游戏选项",
                    subtitle: "调整游戏体验与牌桌外观",
                    close: dismiss.callAsFunction
                )

                VStack(spacing: 15) {
                    HStack(alignment: .top, spacing: 15) {
                        optionGroup(title: "游戏体验", minHeight: 274) {
                            SettingsToggleRow(
                                icon: "clock.fill",
                                title: "计时器",
                                detail: "显示本局游戏时间",
                                isOn: $game.timerEnabled
                            )
                            SettingsToggleRow(
                                icon: "speaker.wave.2.fill",
                                title: "游戏音效",
                                detail: "移动与发牌反馈声音",
                                isOn: $game.soundsEnabled
                            )
                            SettingsToggleRow(
                                icon: "rectangle.on.rectangle.angled",
                                title: "仿真摆放",
                                detail: "纸牌呈现自然轻微偏转",
                                isOn: $game.simulationPlacementEnabled
                            )
                        }

                        optionGroup(title: "牌桌主题", minHeight: 274) {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(TableTheme.allCases) { theme in
                                    ThemeChoiceButton(
                                        theme: theme,
                                        isSelected: game.tableTheme == theme
                                    ) {
                                        game.tableTheme = theme
                                    }
                                }
                            }
                        }
                    }

                    optionGroup(title: "牌背样式", minHeight: 156) {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 9), count: 6), spacing: 9) {
                            ForEach(CardBackStyle.allCases) { style in
                                CardBackChoiceButton(
                                    style: style,
                                    isSelected: game.cardBackStyle == style
                                ) {
                                    game.cardBackStyle = style
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)

                Spacer(minLength: 0)

                DialogFooter(note: "版本 1.0 (1.0.3) · ©2026 GaoDaWei", actionTitle: "完成") {
                    dismiss()
                }
            }
        }
        .frame(width: 880, height: 670)
        .foregroundStyle(.white)
    }

    private func optionGroup<Content: View>(
        title: String,
        minHeight: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white.opacity(0.88))
            content()
        }
        .padding(17)
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .topLeading)
        .background(
            LinearGradient(
                colors: [.white.opacity(0.075), .white.opacity(0.03)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 17)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 17)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
    }
}

struct QuitConfirmationSheet: View {
    @Binding var isPresented: Bool
    let message: String
    let quit: () -> Void

    var body: some View {
        ZStack {
            DialogChromeBackground()

            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.72))
                    Text("退出蜘蛛纸牌？")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                    Spacer()
                }
                .padding(.horizontal, 22)
                .frame(height: 62)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(.white.opacity(0.09)).frame(height: 1)
                }

                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.66))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    .padding(.horizontal, 22)

                HStack(spacing: 10) {
                    Spacer()

                    Button(action: continuePlaying) {
                        Text("取消")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.78))
                            .frame(width: 84, height: 36)
                            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 9))
                            .overlay {
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(.white.opacity(0.12), lineWidth: 1)
                            }
                            .contentShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.defaultAction)
                    .focusable(false)

                    Button(action: confirmQuit) {
                        Text("退出")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color(red: 1.0, green: 0.76, blue: 0.72))
                            .frame(width: 84, height: 36)
                            .background(Color.red.opacity(0.13), in: RoundedRectangle(cornerRadius: 9))
                            .overlay {
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(Color.red.opacity(0.34), lineWidth: 1)
                            }
                            .contentShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                }
                .padding(.horizontal, 22)
                .frame(height: 60)
                .overlay(alignment: .top) {
                    Rectangle().fill(.white.opacity(0.09)).frame(height: 1)
                }
            }
        }
        .frame(width: 420, height: 206)
        .foregroundStyle(.white)
        .onExitCommand(perform: continuePlaying)
    }

    private func continuePlaying() {
        isPresented = false
    }

    private func confirmQuit() {
        isPresented = false
        quit()
    }
}

private struct CardBackChoiceButton: View {
    let style: CardBackStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 7) {
                CardBackView(style: style)
                    .frame(width: 47, height: 67)
                    .rotationEffect(.degrees(-0.7))
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 3)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Color.cyan, Color(red: 0.02, green: 0.10, blue: 0.21))
                            .offset(x: 5, y: 5)
                            .opacity(isSelected ? 1 : 0)
                    }

                Text(style.title)
                    .font(.system(size: 11, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.80)
            }
            .frame(maxWidth: .infinity, minHeight: 103)
            .padding(.horizontal, 4)
            .background(
                isSelected ? Color.cyan.opacity(0.11) : Color.white.opacity(0.028),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.cyan.opacity(0.92) : .white.opacity(0.10), lineWidth: isSelected ? 2 : 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .focusable(false)
        .accessibilityLabel("牌背样式：\(style.title)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct SettingsToggleRow: View {
    let icon: String
    let title: String
    let detail: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.cyan.opacity(0.88))
                .frame(width: 31, height: 31)
                .background(Color.cyan.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))

            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13, weight: .semibold))
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.52))
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .focusable(false)
        }
        .frame(height: 66)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.white.opacity(0.07)).frame(height: 1)
        }
    }
}

private struct ThemeChoiceButton: View {
    let theme: TableTheme
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 7) {
                LinearGradient(
                    colors: TableBackground(theme: theme).colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(height: 46)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.16), lineWidth: 1)
                }

                HStack {
                    Text(theme.title)
                        .font(.system(size: 12, weight: .medium))
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.cyan)
                        .opacity(isSelected ? 1 : 0)
                }
            }
            .padding(10)
            .background(
                isSelected ? Color.cyan.opacity(0.10) : Color.white.opacity(0.035),
                in: RoundedRectangle(cornerRadius: 13)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .stroke(isSelected ? Color.cyan.opacity(0.90) : .white.opacity(0.12), lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
        .focusable(false)
    }
}

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTopic: HelpTopic = .overview

    var body: some View {
        ZStack {
            DialogChromeBackground()
            VStack(spacing: 0) {
                DialogHeader(
                    icon: "questionmark.circle.fill",
                    title: "玩法指南",
                    subtitle: "了解开局、移动、发牌、完成牌组与计分方式",
                    close: dismiss.callAsFunction
                )

                HStack(spacing: 0) {
                    VStack(spacing: 5) {
                        ForEach(HelpTopic.allCases) { topic in
                            Button {
                                selectedTopic = topic
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: topic.icon)
                                        .frame(width: 20)
                                    Text(topic.title)
                                    Spacer()
                                }
                                .font(.system(size: 13, weight: selectedTopic == topic ? .semibold : .medium))
                                .foregroundStyle(selectedTopic == topic ? .white : .white.opacity(0.63))
                                .padding(.horizontal, 13)
                                .frame(maxWidth: .infinity, minHeight: 43, alignment: .leading)
                                .background(
                                    selectedTopic == topic ? Color.cyan.opacity(0.14) : .clear,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                                .overlay(alignment: .leading) {
                                    if selectedTopic == topic {
                                        Capsule().fill(Color.cyan).frame(width: 3, height: 24)
                                    }
                                }
                                .contentShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                            .focusable(false)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .frame(width: 184)
                    .background(Color.black.opacity(0.10))
                    .overlay(alignment: .trailing) {
                        Rectangle().fill(.white.opacity(0.09)).frame(width: 1)
                    }

                    ScrollView {
                        topicContent
                            .padding(.horizontal, 28)
                            .padding(.vertical, 22)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                DialogFooter(note: "", actionTitle: "完成") {
                    dismiss()
                }
            }
        }
        .frame(width: 840, height: 620)
        .foregroundStyle(.white)
    }

    @ViewBuilder
    private var topicContent: some View {
        switch selectedTopic {
        case .overview:
            HelpArticle(
                title: "游戏目标与开局",
                text: "将八组同花色的 K 到 A 序列全部移出牌桌。开局共发十列牌，每列只有最下面一张正面朝上，其余牌组成右下角的五轮牌库。"
            ) {
                OpeningDealIllustration()
            } details: {
                HelpBullet(icon: "rectangle.stack.fill", text: "十列牌构成主牌桌，四列 6 张，其余六列 5 张。")
                HelpBullet(icon: "checkmark.seal.fill", text: "收齐八组完整序列即获胜；牌库用完且无合法移动时失败。")
            }
        case .move:
            HelpArticle(
                title: "移动规则",
                text: "点按一张牌后再点目标列，或直接拖动。牌只能放到大一级的牌下面；目标牌的花色不限，空列可以接收任意可移动牌或牌组。"
            ) {
                MoveRuleIllustration()
            } details: {
                HelpBullet(icon: "suit.spade.fill", text: "只有同花色、连续递减的牌组才能整摞移动。")
                HelpBullet(icon: "rectangle.dashed", text: "空列是重要周转空间，应谨慎使用。")
            }
        case .deal:
            HelpArticle(
                title: "发新一轮牌",
                text: "点击右下角牌叠，会按从左到右的顺序给十列各发一张正面朝上的牌。牌库一共可以发五轮。"
            ) {
                StockDealIllustration()
            } details: {
                HelpBullet(icon: "exclamationmark.triangle.fill", text: "发牌前十列都必须有牌；出现空列时不能发新牌。")
                HelpBullet(icon: "minus.circle.fill", text: "每发一轮新牌计为一次操作，并扣 1 分。")
            }
        case .complete:
            HelpArticle(
                title: "完成一组 K 到 A",
                text: "在同一列组成同花色 K、Q、J、10…A 后，这十三张牌会自动收拢到左下角。不同花色即使点数连续，也不能完成牌组。"
            ) {
                CompleteRunIllustration()
            } details: {
                HelpBullet(icon: "plus.circle.fill", text: "每完成一组增加 100 分。")
                HelpBullet(icon: "sparkles", text: "八组全部收拢后立即获胜。")
            }
        case .score:
            VStack(alignment: .leading, spacing: 17) {
                Text("计分规则")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                Text("尽量用更少的移动完成游戏。规则沿用原版计分方式。")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.66))
                ScoreRulesTable()
                Text("难度")
                    .font(.system(size: 16, weight: .bold))
                    .padding(.top, 4)
                HStack(spacing: 10) {
                    DifficultyBadge(suits: "♠", title: "单色", detail: "轻松")
                    DifficultyBadge(suits: "♠♥", title: "双色", detail: "标准")
                    DifficultyBadge(suits: "♠♥♣♦", title: "四色", detail: "挑战")
                }
            }
        }
    }
}

struct LeaderboardView: View {
    @ObservedObject var game: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var filter = LeaderboardFilter.all

    private var entries: [LeaderboardEntry] {
        game.leaderboardEntries
            .filter { filter.difficulty == nil || $0.difficulty == filter.difficulty }
            .sorted(by: GameStore.ranksBefore)
    }

    var body: some View {
        ZStack {
            DialogChromeBackground()

            VStack(spacing: 0) {
                DialogHeader(
                    icon: "trophy.fill",
                    title: "本机排行榜",
                    subtitle: "记录每个难度下完成牌局的最佳成绩",
                    close: dismiss.callAsFunction
                )

                HStack(spacing: 8) {
                    ForEach(LeaderboardFilter.allCases) { item in
                        Button {
                            filter = item
                        } label: {
                            Text(item.title)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(filter == item ? Color.white : .white.opacity(0.62))
                                .frame(maxWidth: .infinity, minHeight: 34)
                                .background(
                                    filter == item ? Color.cyan.opacity(0.17) : Color.white.opacity(0.035),
                                    in: RoundedRectangle(cornerRadius: 9)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: 9)
                                        .stroke(filter == item ? Color.cyan.opacity(0.72) : .white.opacity(0.09), lineWidth: 1)
                                }
                                .contentShape(RoundedRectangle(cornerRadius: 9))
                        }
                        .buttonStyle(.plain)
                        .focusable(false)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)

                VStack(spacing: 0) {
                    leaderboardHeader
                    if entries.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "trophy")
                                .font(.system(size: 38, weight: .light))
                                .foregroundStyle(.white.opacity(0.24))
                            Text("还没有完成的牌局")
                                .font(.system(size: 14, weight: .semibold))
                            Text("完成一局后，成绩会自动出现在这里。")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.48))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                                    leaderboardRow(entry, rank: index + 1)
                                }
                            }
                        }
                    }
                }
                .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 15))
                .overlay {
                    RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.11), lineWidth: 1)
                }
                .padding(.horizontal, 24)
                .frame(maxHeight: .infinity)

                DialogFooter(note: "高分优先；同分时用时更短、操作更少者优先", actionTitle: "完成") {
                    dismiss()
                }
            }
        }
        .frame(width: 820, height: 610)
        .foregroundStyle(.white)
    }

    private var leaderboardHeader: some View {
        HStack(spacing: 0) {
            leaderboardCell("名次", width: 68, alignment: .center)
            leaderboardCell("难度", width: 105)
            leaderboardCell("分数", width: 105, alignment: .trailing)
            leaderboardCell("用时", width: 135, alignment: .trailing)
            leaderboardCell("操作", width: 105, alignment: .trailing)
            leaderboardCell("完成时间", width: 170, alignment: .trailing)
        }
        .font(.system(size: 11, weight: .semibold))
        .foregroundStyle(.white.opacity(0.50))
        .padding(.horizontal, 14)
        .frame(height: 39)
        .background(.black.opacity(0.10))
        .overlay(alignment: .bottom) {
            Rectangle().fill(.white.opacity(0.09)).frame(height: 1)
        }
    }

    private func leaderboardRow(_ entry: LeaderboardEntry, rank: Int) -> some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                if rank <= 3 {
                    Image(systemName: "medal.fill")
                        .foregroundStyle(medalColor(rank))
                }
                Text("\(rank)")
                    .monospacedDigit()
            }
            .frame(width: 68, alignment: .center)

            leaderboardCell(difficultyTitle(entry.difficulty), width: 105)
            leaderboardCell("\(entry.score)", width: 105, alignment: .trailing)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(Color.yellow.opacity(0.92))
            leaderboardCell(GameStore.formatTime(entry.elapsedSeconds), width: 135, alignment: .trailing)
                .monospacedDigit()
            leaderboardCell("\(entry.moves)", width: 105, alignment: .trailing)
                .monospacedDigit()
            leaderboardCell(Self.dateFormatter.string(from: entry.completedAt), width: 170, alignment: .trailing)
                .foregroundStyle(.white.opacity(0.52))
        }
        .font(.system(size: 12, weight: .medium))
        .padding(.horizontal, 14)
        .frame(height: 45)
        .background(rank.isMultiple(of: 2) ? Color.white.opacity(0.022) : .clear)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.white.opacity(0.055)).frame(height: 1)
        }
    }

    private func leaderboardCell(
        _ text: String,
        width: CGFloat,
        alignment: Alignment = .leading
    ) -> some View {
        Text(text)
            .lineLimit(1)
            .frame(width: width, alignment: alignment)
    }

    private func difficultyTitle(_ difficulty: Difficulty) -> String {
        switch difficulty {
        case .beginner: "单色"
        case .intermediate: "双色"
        case .advanced: "四色"
        }
    }

    private func medalColor(_ rank: Int) -> Color {
        switch rank {
        case 1: Color(red: 1.0, green: 0.78, blue: 0.30)
        case 2: Color(red: 0.75, green: 0.82, blue: 0.88)
        default: Color(red: 0.78, green: 0.48, blue: 0.25)
        }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter
    }()
}

private enum LeaderboardFilter: String, CaseIterable, Identifiable {
    case all, beginner, intermediate, advanced
    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "全部"
        case .beginner: "单色"
        case .intermediate: "双色"
        case .advanced: "四色"
        }
    }

    var difficulty: Difficulty? {
        switch self {
        case .all: nil
        case .beginner: .beginner
        case .intermediate: .intermediate
        case .advanced: .advanced
        }
    }
}

private enum HelpTopic: String, CaseIterable, Identifiable {
    case overview, move, deal, complete, score
    var id: String { rawValue }
    var title: String {
        switch self {
        case .overview: "游戏目标"
        case .move: "移动规则"
        case .deal: "发牌规则"
        case .complete: "完成牌组"
        case .score: "计分与难度"
        }
    }
    var icon: String {
        switch self {
        case .overview: "sparkles"
        case .move: "hand.draw.fill"
        case .deal: "rectangle.stack.fill"
        case .complete: "checkmark.seal.fill"
        case .score: "star.fill"
        }
    }
}

private struct DialogChromeBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Color(red: 0.055, green: 0.20, blue: 0.34), Color(red: 0.025, green: 0.105, blue: 0.22)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct DialogHeader: View {
    let icon: String
    let title: String
    let subtitle: String
    let close: () -> Void

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Color.yellow)
                .frame(width: 43, height: 43)
                .background(Color.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                .overlay {
                    RoundedRectangle(cornerRadius: 13).stroke(Color.cyan.opacity(0.23), lineWidth: 1)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 22, weight: .bold, design: .rounded))
                Text(subtitle).font(.system(size: 13)).foregroundStyle(.white.opacity(0.64))
            }
            Spacer()
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white.opacity(0.66))
                    .frame(width: 30, height: 30)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .focusable(false)
        }
        .padding(.horizontal, 24)
        .frame(height: 88)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.white.opacity(0.09)).frame(height: 1)
        }
    }
}

private struct DialogFooter: View {
    let note: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        HStack {
            Text(note).font(.system(size: 11)).foregroundStyle(.white.opacity(0.50))
            Spacer()
            Button(action: action) {
                Text(actionTitle)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color(red: 0.02, green: 0.17, blue: 0.28))
                    .frame(width: 96, height: 39)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.56, green: 0.90, blue: 1), Color(red: 0.33, green: 0.76, blue: 0.95)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        in: RoundedRectangle(cornerRadius: 11)
                    )
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.defaultAction)
            .focusable(false)
        }
        .padding(.horizontal, 24)
        .frame(height: 69)
        .overlay(alignment: .top) {
            Rectangle().fill(.white.opacity(0.09)).frame(height: 1)
        }
    }
}

private struct HelpArticle<Illustration: View, Details: View>: View {
    let title: String
    let text: String
    @ViewBuilder let illustration: () -> Illustration
    @ViewBuilder let details: () -> Details

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title).font(.system(size: 21, weight: .bold, design: .rounded))
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.68))
                .fixedSize(horizontal: false, vertical: true)
            illustration()
            VStack(alignment: .leading, spacing: 8) { details() }
        }
    }
}

private struct HelpBullet: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: icon)
                .foregroundStyle(Color.cyan.opacity(0.90))
                .frame(width: 18)
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.66))
        }
    }
}

private struct HelpMiniCard: View {
    let rank: String
    let suit: CardSuit
    var width: CGFloat = 56
    var body: some View {
        RoundedRectangle(cornerRadius: 7)
            .fill(LinearGradient(colors: [.white, Color(white: 0.90)], startPoint: .top, endPoint: .bottom))
            .overlay(alignment: .topLeading) {
                VStack(spacing: -3) {
                    Text(rank)
                    Text(suit.rawValue)
                }
                .font(.system(size: width * 0.24, weight: .bold, design: .serif))
                .foregroundStyle(suit.isRed ? Color.red : Color.black)
                .padding(5)
            }
            .frame(width: width, height: width * 1.43)
            .shadow(color: .black.opacity(0.22), radius: 5, y: 4)
    }
}

private struct HelpIllustrationPanel<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        content()
            .frame(maxWidth: .infinity, minHeight: 172)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.025, green: 0.39, blue: 0.56), Color(red: 0.015, green: 0.22, blue: 0.40)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16).stroke(Color.cyan.opacity(0.16), lineWidth: 1)
            }
    }
}

private struct OpeningDealIllustration: View {
    var body: some View {
        HelpIllustrationPanel {
            VStack(spacing: 14) {
                HStack(alignment: .top, spacing: 7) {
                    ForEach(0..<10, id: \.self) { index in
                        VStack(spacing: -31) {
                            CardBackView().frame(width: 35, height: 50)
                            HelpMiniCard(rank: ["7", "K", "4", "J", "A"][index % 5], suit: .spades, width: 35)
                        }
                    }
                }
                HStack(spacing: 9) {
                    Image(systemName: "arrow.down").foregroundStyle(.cyan)
                    Text("十列牌 · 仅最下面一张正面朝上")
                        .font(.system(size: 12, weight: .semibold))
                    Spacer()
                    ForEach(0..<5, id: \.self) { _ in
                        CardBackView().frame(width: 24, height: 34)
                    }
                    Text("5 轮").font(.system(size: 11)).foregroundStyle(.white.opacity(0.65))
                }
            }
            .padding(17)
        }
    }
}

private struct MoveRuleIllustration: View {
    var body: some View {
        HelpIllustrationPanel {
            HStack(spacing: 27) {
                ZStack(alignment: .top) {
                    HelpMiniCard(rank: "7", suit: .spades)
                    HelpMiniCard(rank: "6", suit: .spades).offset(y: 31)
                    HelpMiniCard(rank: "5", suit: .spades).offset(y: 62)
                }
                .frame(width: 56, height: 143, alignment: .top)
                Image(systemName: "arrow.right")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(Color.cyan)
                ZStack(alignment: .top) {
                    HelpMiniCard(rank: "8", suit: .hearts)
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(Color.cyan, style: StrokeStyle(lineWidth: 2.5, dash: [6, 4]))
                        .frame(width: 56, height: 80)
                        .offset(y: 36)
                }
                .frame(width: 56, height: 143, alignment: .top)
                VStack(alignment: .leading, spacing: 7) {
                    Label("点数必须小 1", systemImage: "checkmark.circle.fill")
                    Label("整摞必须同花色", systemImage: "suit.spade.fill")
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white.opacity(0.78))
            }
            .padding(14)
        }
    }
}

private struct StockDealIllustration: View {
    var body: some View {
        HelpIllustrationPanel {
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(0..<10, id: \.self) { index in
                        VStack(spacing: 4) {
                            Image(systemName: "arrow.down")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Color.cyan)
                            HelpMiniCard(rank: String((index + 3) % 10 + 1), suit: .spades, width: 35)
                        }
                    }
                }
                HStack(spacing: -17) {
                    ForEach(0..<5, id: \.self) { _ in
                        CardBackView().frame(width: 38, height: 54)
                    }
                }
                .overlay(alignment: .trailing) {
                    Text("点击发牌")
                        .font(.system(size: 11, weight: .bold))
                        .padding(.leading, 150)
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .padding(12)
        }
    }
}

private struct CompleteRunIllustration: View {
    private let ranks = ["K", "Q", "J", "10", "9", "8", "7", "6", "5", "4", "3", "2", "A"]
    var body: some View {
        HelpIllustrationPanel {
            HStack(spacing: 6) {
                HStack(spacing: -19) {
                    ForEach(Array(ranks.enumerated()), id: \.offset) { index, rank in
                        HelpMiniCard(rank: rank, suit: .spades, width: 38)
                            .zIndex(Double(ranks.count - index))
                    }
                }
                Image(systemName: "arrow.right")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.cyan)
                CompletedCard(suit: .spades)
                    .frame(width: 58, height: 83)
                    .shadow(color: .cyan.opacity(0.34), radius: 12)
                Image(systemName: "sparkles")
                    .foregroundStyle(Color.yellow)
            }
            .padding(17)
        }
    }
}

private struct ScoreRulesTable: View {
    private let rows = [
        ("开局分数", "500", "star.fill"),
        ("移动或发牌", "−1", "hand.tap.fill"),
        ("撤销一步", "−10", "arrow.uturn.backward"),
        ("完成 K 到 A", "+100", "checkmark.seal.fill")
    ]
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("项目").frame(maxWidth: .infinity, alignment: .leading)
                Text("分数变化").frame(width: 110, alignment: .trailing)
            }
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(.white.opacity(0.60))
            .padding(.horizontal, 15)
            .frame(height: 38)
            .background(.white.opacity(0.06))

            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                HStack(spacing: 10) {
                    Image(systemName: row.2).foregroundStyle(Color.cyan.opacity(0.84)).frame(width: 20)
                    Text(row.0).frame(maxWidth: .infinity, alignment: .leading)
                    Text(row.1)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(row.1.hasPrefix("+") ? Color.green : .white)
                        .frame(width: 110, alignment: .trailing)
                }
                .font(.system(size: 13))
                .padding(.horizontal, 15)
                .frame(height: 47)
                .background(index.isMultiple(of: 2) ? Color.white.opacity(0.025) : .clear)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(.white.opacity(0.07)).frame(height: 1)
                }
            }
        }
        .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))
        .overlay { RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.12), lineWidth: 1) }
    }
}

private struct DifficultyBadge: View {
    let suits: String
    let title: String
    let detail: String
    var body: some View {
        VStack(spacing: 5) {
            Text(suits)
                .font(.system(size: suits.count > 2 ? 23 : 31, weight: .black, design: .serif))
            Text(title).font(.system(size: 13, weight: .bold))
            Text(detail).font(.system(size: 11)).foregroundStyle(Color.cyan.opacity(0.80))
        }
        .frame(maxWidth: .infinity, minHeight: 102)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 13))
        .overlay { RoundedRectangle(cornerRadius: 13).stroke(.white.opacity(0.11), lineWidth: 1) }
    }
}

struct WinOverlay: View {
    let score: Int
    let time: String
    let moves: Int
    let close: () -> Void
    let showLeaderboard: () -> Void
    let newGame: () -> Void

    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 1.0, green: 0.93, blue: 0.62), Color(red: 0.84, green: 0.54, blue: 0.10)],
                                center: .topLeading,
                                startRadius: 2,
                                endRadius: 48
                            )
                        )
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(Color(red: 0.26, green: 0.16, blue: 0.015))
                }
                .frame(width: 60, height: 60)
                .shadow(color: Color.yellow.opacity(0.28), radius: 14)

                Text("恭喜，你赢了！")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                Text("八组纸牌全部收拢，精彩的一局。")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.68))

                HStack(spacing: 0) {
                    resultItem(title: "最终得分", value: "\(score)")
                    resultDivider
                    resultItem(title: "用时", value: time)
                    resultDivider
                    resultItem(title: "操作", value: "\(moves)")
                }
                .padding(.vertical, 13)
                .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.10)).frame(height: 1) }
                .overlay(alignment: .bottom) { Rectangle().fill(.white.opacity(0.10)).frame(height: 1) }

                HStack(spacing: 10) {
                    Button(action: showLeaderboard) {
                        Label("查看排行", systemImage: "chart.bar.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(VictorySecondaryButtonStyle())
                        .focusable(false)

                    Button(action: newGame) {
                        Label("再玩一局", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(VictoryPrimaryButtonStyle())
                        .focusable(false)
                }

                Text("关闭后烟花仍会继续")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.42))
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)
            .padding(.bottom, 20)
            .frame(width: 420)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.035, green: 0.18, blue: 0.30).opacity(0.97), Color(red: 0.025, green: 0.09, blue: 0.16).opacity(0.98)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 24)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color(red: 1.0, green: 0.82, blue: 0.40).opacity(0.48), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.50), radius: 34, y: 18)
            .overlay(alignment: .topTrailing) {
                Button(action: close) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.72))
                        .frame(width: 32, height: 32)
                        .background(.white.opacity(0.08), in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .focusable(false)
                .padding(12)
                .help("关闭胜利结果")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func resultItem(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.58))
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
    }

    private var resultDivider: some View {
        Rectangle()
            .fill(.white.opacity(0.10))
            .frame(width: 1, height: 36)
    }
}

private struct VictoryPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(Color(red: 0.25, green: 0.16, blue: 0.015))
            .frame(height: 42)
            .background(
                LinearGradient(
                    colors: [Color(red: 1.0, green: 0.89, blue: 0.55), Color(red: 0.93, green: 0.69, blue: 0.20)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: 11)
            )
            .opacity(configuration.isPressed ? 0.78 : 1)
    }
}

private struct VictorySecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(.white.opacity(0.92))
            .frame(height: 42)
            .background(.white.opacity(configuration.isPressed ? 0.15 : 0.08), in: RoundedRectangle(cornerRadius: 11))
            .overlay {
                RoundedRectangle(cornerRadius: 11)
                    .stroke(.white.opacity(0.18), lineWidth: 1)
            }
    }
}

struct LostOverlay: View {
    let undoEnabled: Bool
    let undo: () -> Void
    let newGame: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.58).ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "rectangle.stack.badge.minus")
                    .font(.system(size: 54))
                    .foregroundStyle(.orange)
                Text("本局结束").font(.system(size: 36, weight: .black, design: .rounded))
                Text("牌库已用完，并且没有可以移动的牌。")
                    .foregroundStyle(.secondary)
                HStack {
                    Button("撤销一步", action: undo)
                        .disabled(!undoEnabled)
                        .focusable(false)
                    Button("新开一局", action: newGame)
                        .buttonStyle(.borderedProminent)
                        .focusable(false)
                }
                .controlSize(.large)
            }
            .padding(40)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
            .shadow(radius: 30)
        }
    }
}
