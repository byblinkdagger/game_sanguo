# 三国摸鱼传 · 代码结构

## 从入口追踪一次战斗

[main.dart](../lib/main.dart) 初始化 Flutter，加载 SharedPreferences、方向偏好和沉浸模式，创建 LocalStore 并注入 Campaign。应用的依赖关系如下，箭头指向被依赖的模块。

```text
main → app → application → domain → world
        │          ↑          ↑
        ├─ infrastructure ────┤
        └─ ui ────────────────┘
```

|目录|职责|修改位置|
|---|---|---|
|[world](../lib/world)|纯 Dart 世界观、基础数值与静态配置|campaign 存放关卡、时代、地形和塔内守将。generals 存放武将、羁绊、专武与技能文案。equipment 存放套装、品质与天赋。balance 存放计时、价格及基础收益。|
|[domain](../lib/domain)|纯 Dart 玩法状态与规则|GameState 持有存档字段和派生属性。Game 组合 Progression、Rewards、Combat。Builds 处理装备和天赋，Tower 管理塔内状态。|
|[application](../lib/application)|游戏会话|GameSession 持有存档战场的计时器，协调前后台、存档和界面通知。GameStore 是存储接口。|
|[infrastructure](../lib/infrastructure)|存档与设备适配|LocalStore 负责本地读写。save_codec 处理 JSON 与历史版本。GameWindow 封装 SystemChrome 及 Android 的 sanguo/window 通道。|
|[app](../lib/app)|Flutter 应用容器|Campaign 订阅生命周期，决定显示设置、暗屏、画中画、竖屏或横屏。|
|[ui](../lib/ui)|布局、交互和像素渲染|landscape、portrait_idle 组织页面，panels 提供独立面板，battle 负责场景和动画，shared 存放复用控件。|

### 一次操作如何生效

- 在武将页点选英雄只改变 Roster 自己的选中状态。点击升级通过传入的 act 回调执行 Game.train，由会话通知视图并保存。界面不直接使用存档插件。
- GameSession 每秒运行一次 Game.tick。Combat.strike 结算命中，击败敌人后调用 Rewards.finishEnemy。主线伤害和塔内伤害分别保留。恢复前台时，Game.catchUp 用同一套逻辑逐秒模拟。
- 每个 Battlefield 只持有绘制动画的控制器。更换方向会重新创建显示组件，GameSession 和 Game 保持原实例。后台暂停时保存暂停时间，画中画仍可继续结算。
- 现在仍使用单个可变 Game 聚合，UI 在会话通知时读取最新状态。各面板通过回调调用领域方法，未引入第三方状态管理依赖。

## 常见改动

1. **增加关卡**。编辑 [campaign.dart](../lib/world/campaign.dart) 的 stages、eraFor 和 terrainFor。现有阶段以列表下标保存，修改顺序时需要在 SaveCodec 迁移旧序号。新增地形对应的背景与天气在 [scenery.dart](../lib/ui/battle/scenery.dart) 注册。
2. **增加武将**。在 [generals.dart](../lib/world/generals.dart) 末尾追加同序的姓名和技能配置。主动技能在 [combat.dart](../lib/domain/combat.dart) 计算，被动属性在 [state.dart](../lib/domain/state.dart) 计算。同步补齐 portrait 映射、专武图标和 [techniques.dart](../lib/ui/battle/techniques.dart) 特效。复核旧存档数组长度及相关测试。
3. **调经济**。基础价格和收益在 [balance.dart](../lib/world/balance.dart)，掉落合并在 [builds.dart](../lib/domain/builds.dart)。运行 `dart tool/balance.dart` 比较固定种子的三组时长。
4. **增加面板**。在 ui/panels 新建组件，在 navigation.dart 注册 Section，再接入 Landscape 的分发。面板内的筛选、选择等短期状态由组件自己持有。
5. **新增存档字段**。在 [save_codec.dart](../lib/infrastructure/save_codec.dart) 同时补写入和缺省读取，为缺少字段的旧 JSON 添加回归测试。campaign1 的 stats 列表保留原始顺序。方向偏好单独保存在 portraitIdle。

## 验证

- `flutter analyze --no-pub` 检查静态错误。
- `flutter test --no-pub` 包括玩法、存档、横竖屏、画中画和目录依赖边界测试。
- `flutter test --no-pub --update-goldens test/preview.dart` 使用模拟存档生成界面预览，依赖本机 Noto Sans CJK 字体。
- Android 验收可从设置切入竖屏，点选下一名武将，切换爬塔后重启，检查方向和塔进度。恢复横屏后再检查暗屏双击退出、画中画返回。实际转向受设备和系统窗口模式影响。

### 好友挑战的边界

[挑战页面](../lib/ui/challenge_page.dart) 只在玩家点击粘贴时读取剪贴板。开战时新建 [ChallengeBattle](../lib/domain/challenge.dart)，使用自己的队伍、随机序列和计时器，复用 Combat 的伤害计算，覆盖 resolveStrike 跳过常规掉落与推进。胜负确定或页面关闭后停止挑战计时。原 GameSession 继续管理本地存档，挑战不写入其中。

SG1 使用六位种子和两位余数校验。校验用于发现输入错误，战绩文本不参与生成关卡。修改武将编号、抽取顺序或规则前，请检查 [固定样例和重放测试](../test/challenge_test.dart)。如需改变同码生成结果，应升级码前缀并保留旧版解析分支。
