# Love2D 实现方案

本文档描述《鬼牌》使用 LÖVE / Love2D 实现时的推荐工程结构、模块职责和首个可玩版本范围。规则文档见 [design.md](./design.md)，UI 流程见 [ui-flow.md](./ui-flow.md)，鬼牌列表见 [ghost.md](./ghost.md)。

## 1. 技术目标

- 引擎：LÖVE 11.x。
- 语言：LuaJIT / Lua 5.1 兼容 Lua。
- 平台：优先 Windows 本机运行，后续再考虑打包。
- 输入：鼠标为主，键盘快捷键为辅。
- 渲染：全部使用 Love2D 绘制，先做清晰可玩的 2D 牌桌，再逐步提升美术。
- 架构重点：规则和表现分离，避免把所有逻辑写进 `main.lua`。

## 2. 推荐目录结构

```text
GhostPoker/
  conf.lua
  main.lua
  src/
    core/
      app.lua
      scene_manager.lua
      event_bus.lua
    scenes/
      main_menu.lua
      setup.lua
      ghost_select.lua
      table.lua
      result.lua
    gameplay/
      game_state.lua
      rules.lua
      deck.lua
      card.lua
      hand_eval.lua
      turn_flow.lua
      scoring.lua
      ghost_effects.lua
      ai.lua
    data/
      cards.lua
      ghost_cards.lua
      tuning.lua
    input/
      mouse.lua
      commands.lua
    ui/
      theme.lua
      layout.lua
      components.lua
      card_view.lua
      hud.lua
      screens.lua
    render/
      table_renderer.lua
      effects.lua
      animations.lua
    assets/
      asset_cache.lua
    debug/
      overlay.lua
  assets/
    fonts/
    images/
    audio/
  tests/
    run.lua
    hand_eval_test.lua
    rules_test.lua
```

首版可以先建立其中的核心文件，不需要一次写满所有模块。

## 3. Love2D 回调分工

### `conf.lua`

- 设置窗口标题、大小、是否可缩放。
- 设置 `t.identity = "ghost_poker"`，为后续存档和设置文件准备稳定目录。
- 设置目标版本，例如 `t.version = "11.5"` 或当前安装版本。

### `main.lua`

只做回调转发：

- `love.load`：初始化 app、加载资源、进入主菜单。
- `love.update(dt)`：转发给当前场景，使用 `dt` 更新动画和状态。
- `love.draw`：转发给当前场景绘制。
- `love.mousepressed` / `love.mousereleased` / `love.mousemoved`：转发输入。
- `love.keypressed`：处理快捷键和调试开关。
- `love.resize`：通知 UI 重新计算布局。

`main.lua` 不直接写牌型规则、鬼牌效果、分数结算或 UI 细节。

## 4. 核心玩法模块

### `gameplay/card.lua`

负责卡牌数据结构。

- 普通牌：点数、花色、副本编号。
- 鬼牌：鬼牌 ID、名称、类型。
- 提供显示名、排序值、是否鬼牌等基础工具。

### `gameplay/deck.lua`

负责牌库、弃牌堆和洗牌。

- 创建两副普通牌。
- 洗入玩家选择的鬼牌。
- 抽牌。
- 处理牌库不足时进入猎杀时刻的信号。
- 弃牌堆管理。

### `gameplay/hand_eval.lua`

负责牌型识别与比较，是最需要测试的模块。

- 识别单牌、对子、三张、顺子、同花、葫芦、炸弹、同花顺、皇室同花顺、五条。
- 支持 A2345 低端顺子。
- 支持鬼牌作为 1 张万能牌。
- 支持同花从大到小逐级比较。
- 返回结构化结果：牌型、比较值、倍率、是否以大欺小、鬼牌声明。

### `gameplay/rules.lua`

负责合法性判断。

- 当前选牌能否打出。
- 是否必须跟首出牌型。
- 是否允许以大欺小。
- 普通情况下不能打出相等牌。
- 特殊效果是否允许并列最大牌。

### `gameplay/turn_flow.lua`

负责局、轮、回合流程。

- 发牌。
- 选鬼完成后开局。
- 上鬼阶段。
- 每名玩家每轮第一次行动摸牌。
- 出牌 / 跳过。
- 连续三名玩家跳过后结算。
- 猎杀时刻扣分。
- 打空和淘汰胜利判定。

### `gameplay/ghost_effects.lua`

负责鬼牌效果。

- 通过事件触发，例如 `onGhostEnter`、`onDrawPhase`、`onBeforePlay`、`onRoundEnd`。
- 不直接绘制 UI。
- 只修改游戏状态或返回待处理选择。
- 复杂选择交给场景和 UI 显示。

## 5. 场景流程

### `scenes/main_menu.lua`

- 开始游戏。
- 规则。
- 鬼牌图鉴。
- 设置。

### `scenes/setup.lua`

- 底分。
- 初始分数。
- 玩家名字和 AI / 本地玩家。

### `scenes/ghost_select.lua`

- 四名玩家轮流隐蔽选择 5 张鬼牌。
- 支持同名鬼牌重复选择。
- 确认后进入发牌。

### `scenes/table.lua`

主游戏场景。

- 绘制牌桌 HUD。
- 管理当前交互状态：上鬼、选牌、声明万能牌、弃牌选择、结算展示。
- 将玩家意图转换为命令交给 `turn_flow` 或 `rules`。

### `scenes/result.lua`

- 展示胜者、胜利方式、最终分数、关键统计。
- 再来一局或返回主菜单。

## 6. UI 与美术落地

首版 UI 可以先用 Love2D 图形 API 绘制，但要从一开始建立主题层，避免变成临时 debug UI。

### `ui/theme.lua`

集中定义：

- 颜色，使用 LÖVE 11.x 的 `0..1` 色值。
- 字体。
- 卡牌尺寸。
- 间距。
- 描边粗细。
- 按钮状态。

### `ui/components.lua`

通用组件：

- 按钮。
- 面板。
- 标签。
- 图标槽位。
- 滚动列表。
- 提示框。

### `ui/card_view.lua`

卡牌绘制：

- 普通牌。
- 鬼牌。
- 背面牌。
- 选中、可出、禁用、悬停状态。
- 鬼牌万能牌声明提示。

### `render/animations.lua`

只处理表现层动画：

- 卡牌移动。
- 分数跳字。
- 鬼牌格发光。
- 猎杀时刻入场。

动画不决定规则结果，只展示已经发生的事件。

## 7. 数据驱动

建议把可调内容集中在 `src/data/`。

### `data/tuning.lua`

- 默认底分。
- 默认初始分数。
- 每名玩家初始手牌数量。
- 每名玩家选鬼数量。
- 牌型倍率。

### `data/ghost_cards.lua`

从 [ghost.md](./ghost.md) 转为 Lua 表。

每张鬼牌建议字段：

- `id`
- `name`
- `kind`
- `trigger`
- `effectText`
- `selfDestructRounds`
- `tags`

具体效果函数不要直接塞进数据表，先用 `id` 映射到 `ghost_effects.lua` 中的处理函数，方便测试和排错。

## 8. 测试策略

即使 LÖVE 游戏本体难以自动化，也应该先给纯 Lua 规则模块做测试。

### 优先测试

- 牌型识别。
- 同牌型比较。
- A2345。
- 鬼牌万能牌声明。
- 以大欺小合法性。
- 普通不能出相等牌。
- 连续跳过结算。
- 猎杀扣分与淘汰。

### 手动冒烟测试

- 启动游戏进入主菜单。
- 新局设置进入选鬼。
- 4 名玩家完成选鬼并发牌。
- 庄家可以上鬼或不上鬼。
- 玩家可以出牌和跳过。
- 连续三名跳过后结算。
- 打空进入胜利结算。
- 牌库耗尽进入猎杀时刻。

## 9. 首个可玩版本范围

### 必须实现

- 本地 4 人座位，至少 1 名真人玩家，其他玩家可先用简单 AI。
- 两副普通牌。
- 基础牌型识别和比较。
- 选鬼阶段。
- 鬼牌作为万能牌。
- 鬼牌格上鬼、替换、弃牌。
- 至少 8-10 张核心鬼牌效果。
- 分数、打空、淘汰、猎杀时刻。
- 主牌桌基本 UI。

### 可以暂缓

- 全部 50 张鬼牌效果。
- 精美插画。
- 音效和音乐。
- 回放日志。
- 高级设置。
- 打包发布。

## 10. 建议开发顺序

1. 搭建 Love2D 工程骨架：`conf.lua`、`main.lua`、场景管理。
2. 实现普通牌数据、牌库、洗牌、发牌。
3. 实现牌型识别与比较，并写测试。
4. 实现基础回合流程：摸牌、出牌、跳过、结算。
5. 实现主牌桌最小 UI。
6. 实现选鬼阶段。
7. 实现鬼牌万能牌。
8. 实现鬼牌格和第一批持续 / 即时效果。
9. 实现猎杀时刻。
10. 加入视觉 polish：卡牌状态、分数动画、猎杀入场、鬼牌格发光。

## 11. 关键风险

- 50 张鬼牌一次性实现会拖慢首版进度，建议先挑核心 8-10 张。
- 牌型比较和鬼牌万能牌容易出边界 bug，必须先测试。
- UI 如果和规则逻辑混在一起，后续会很难维护。
- LÖVE 全 Canvas 绘制 UI，需要自己处理悬停、点击、禁用、响应式布局。
- 中文字体需要准备可商用或可发布字体文件，不能依赖系统默认字体。

