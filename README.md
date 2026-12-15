# 蜘蛛纸牌（macOS）

蜘蛛纸牌是一款使用 Swift 和 SwiftUI 开发的原生 macOS 纸牌游戏。你可以从单色练习开始，逐步挑战双色和四色牌局。游戏会在正常退出时保存未完成的牌局，下次打开即可接着玩。

支持 macOS 12 及以上版本，适用于搭载 Intel 处理器或 Apple 芯片的 Mac。

**[下载最新版（DMG / ZIP）](https://github.com/xmzx000/SpiderSolitaire-MacOS/releases/latest)** · 打开 DMG，将「蜘蛛纸牌」拖入「应用程序」文件夹即可安装。

![中级双色牌局，蓝色牌桌上排列着十列黑桃和红心纸牌](docs/screenshots/gameplay.jpg)

## 玩法

每局使用两副牌，共 104 张，分为 10 列。将同一花色的牌从 K 到 A 依次排好，游戏会自动将整组牌收至左下角。收齐 8 组即可获胜。

- **移牌**：点击或拖动纸牌，将它放到点数大 1 的牌上，也可以移到空列。同花色且点数连续递减的牌可以整组移动。
- **发牌**：点击右下角的牌堆，给每列补一张牌。每局可以补牌 5 轮，发牌前需要先填满所有空列。
- **提示**：连续点击“提示”，可依次查看当前所有合法移动。提示框会标出目标位置。
- **计分**：每局从 500 分开始。每次移牌或发牌扣 1 分，每收齐一组加 100 分。撤销时退回操作前的分数，再扣 10 分。

| 新开一局 · 选择难度 | 玩法指南 · 查看图解 |
| :---: | :---: |
| [![单色、双色和四色难度选择](docs/screenshots/new-game.jpg)](docs/screenshots/new-game.jpg) | [![玩法指南中的开局发牌图解](docs/screenshots/help.jpg)](docs/screenshots/help.jpg) |

## 个性化与战绩

可在“选项”中搭配 4 种牌桌主题和 6 款牌背，切换音效和计时器显示。默认开启的“仿真摆放”会让纸牌带有轻微的倾斜和错位。

获胜后可以关闭成绩弹窗，继续欣赏烟花。排行榜按难度分别保留本机最佳的 20 局成绩，得分相同时优先比较用时，再比较操作次数。

## 从源码运行

开发需要支持 Swift 6 的 Xcode 16 或更高版本。用 Xcode 打开 [Package.swift](Package.swift)，选择 `SpiderSolitaire` 运行，或在项目根目录执行以下命令。

```bash
swift run SpiderSolitaire
```

运行单元测试：

```bash
swift test
```

## 构建与打包

执行 [build-app.sh](build-app.sh) 可在项目根目录生成通用版应用，包含 `arm64` 和 `x86_64` 两种架构。

```bash
./build-app.sh
open 蜘蛛纸牌.app
```

如需制作安装包，运行 [make-release.sh](make-release.sh)。脚本会重新构建应用，并在 `Release/` 目录生成 DMG、ZIP 和 SHA-256 校验文件。
