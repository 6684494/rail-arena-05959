# 轨道拳馆 · 来源与使用说明

轨道上的对战规则、机甲与城市绘图、示范输入、控制器、验收断言均为本题自制。复用作者自制的纸面绘图工具、Godot 场景配置和测试启动框架，按本题单独制作碰撞和急刹测试。captures/ 的六幅图像取自本题原生视口。

本题使用 AI 辅助设计、实现和测试。代码生成的画面、游戏数据、规则和测试专为本题制作。仅有虚构内容，不含生产数据、个人资料、可用凭证、外购贴图、第三方角色或音频。设备字体和测试工具不随包分发。

Godot 4.4.1 标准版为外部运行环境。使用者可从 [Godot 官方存档](https://godotengine.org/download/archive/4.4.1-stable/) 获取相应版本。引擎依照其 [MIT 许可与第三方通知](https://godotengine.org/license/)，本包不分发引擎二进制。

正式交付时，在有权许可的范围内，授权委托方复制、保存和运行本题自制的需求、源代码、程序绘图、验收代码、评分表和开发记录，供 AI 模型训练、评测以及改写加工。本次交付的自制内容还包括回放战报、慢放控制、原生截图以及复测记录。外部引擎、Node.js 及工具各自适用原许可。

| 内容 | 可追溯位置 | 依据 |
|---|---|---|
| 原始委托、环境与评分规则 | brief.md、environment.md、playtest.md | 本题撰写，使用上述自制授权 |
| 自制场景与绘图工具 | 两个工程的 paper.gd、arena.gd、main.tscn、project.godot | 通过 GDScript 绘制，未导入外部图片或字体文件 |
| 战斗、演练和控制器 | 两个工程的 rules.gd、main.gd | 自制规则与虚构输入，起始工程保留空接口 |
| 测试、证据和说明 | verify.gd、verify.cjs、review.gd、evidence.txt、iterations.md、README.md、captures/ | 自制断言、实跑记录和游戏视口原图 |
| 测试运行器 | [Node.js 发行目录](https://nodejs.org/dist/)、[Node.js 许可](https://github.com/nodejs/node/blob/main/LICENSE) | 仅使用内置模块，包中没有 Node.js 二进制、npm 依赖或第三方引擎 |
