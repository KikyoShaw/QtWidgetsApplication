# KikyoWaveQt

独立 Qt 5.12.11 Quick 封面墙示例，保留解决方案中的全部旧示例。入口为 `qrc:/qml/Main.qml`，界面与 12 张封面通过 `KikyoWaveQt.qrc` 一并部署，不依赖原网页项目的运行时路径。

## 效果预览

![KikyoWaveQt 流动封面墙与拖动倾斜效果](../GIF/35.png)

## 使用说明

使用 Visual Studio 2022、v143 工具集及 Qt VS Tools，Qt 安装项选择 `Qt5.12.11_msvc2017_32`。链接模块为 `core;gui;qml;quick`；QML 使用 QtQuick 2.12，按需使用 QtQuick.Window 2.12、QtGraphicalEffects 1.12，无需 Qt Quick Controls 2 或 Qt Quick 3D。

打开 `../QtWidgetsApplication.sln`，将 `KikyoWaveQt` 设为启动项目。工程平台选择 **Win32**；解决方案的 **x86** 对应 Win32，并参与生成。解决方案的 x64 仅映射到 Win32 活动配置，不参与该配置下的自动生成，未配置 64 位 Qt kit。可选择 Debug 或 Release，输出分别位于 `../Debug/KikyoWaveQt/`、`../Release/KikyoWaveQt/`，中间文件位于 `obj/Win32/`。

工程优先使用 VS 提供的有效 `QtMsBuild`，不可用时回退到当前用户已有的 `%LOCALAPPDATA%/QtMsBuild`；不在本工程复制 Qt/MSBuild 文件。其他电脑需通过 Qt VS Tools 配置自己的 Qt 安装和 QtMsBuild。

功能包括错列透视封面墙、搜索、默认/尝新/熟悉模式、发现与收藏、场景切换、动效开关和速度设置，以及无边框窗口拖动与缩放。未接入音源，播放、进度与音量控件禁用，不生成虚构时长。

- 拖动：平移封面墙并调整空间视角，松手保持朝向；短惯性只作用于内容。
- 滚轮：调整卡片基础边长，默认 280px，范围 120–360px，圆角 8px、间距 12px。
- 点击：所选列居中停滚，列宽放大 1.8 倍，仅目标卡片同时增高；连续转为直立视图，操作结束且空闲 5 秒后恢复原姿态。Esc 或返回按钮可提前退出。
- 键盘：Tab 进入墙面，方向键选择，Enter/Space 聚焦；系统减少动态效果时保留直接操作并关闭自动运动和惯性。

本次仅完成源码与工程接入，未编译、运行或测试，实际效果待用户验收。

如需独立分发，可在匹配的 Qt 5.12.11 32 位命令环境中，从本目录自行执行下列可选命令（以 Release 为例）：

```bat
windeployqt --qmldir qml ..\Release\KikyoWaveQt\KikyoWaveQt.exe
```
