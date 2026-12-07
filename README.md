# QtWidgetsApplication

Qt Widgets / Qt Quick 练手合集，包含 **38 个独立示例工程**，覆盖控件、窗口、绘制动画、聊天、图片处理与可视化交互。

[功能索引](#功能索引) · [构建与运行](#构建与运行) · [效果展示](#效果展示) · [相关项目](#相关项目)

## 功能索引

### 基础控件

| 示例 | 功能 | 预览 |
| --- | --- | --- |
| [ColorPicker](ColorPicker/) | 取色、透明度、HEX/RGBA 联动 | [效果](#colorpicker) |
| [ButtonBase](ButtonBase/) | 自绘开关与滑动动画 | [说明](#buttonbase) |
| [LineEdit](LineEdit/) | 输入校验、密码与账号补全 | [效果](#lineedit) |
| [ComboBox](ComboBox/) | 账号下拉、头像展示与删除 | [效果](#combobox) |
| [rollingBox](rollingBox/) | 日期联动与滚动选择 | [效果](#rollingbox) |
| [Verification](Verification/) | 图形验证码 | [效果](#verification) |
| [slidepuzzlewidget](slidepuzzlewidget/) | 滑块拼图验证 | [效果](#slidepuzzlewidget) |

### 窗口与桌面

| 示例 | 功能 | 预览 |
| --- | --- | --- |
| [ScreenCapture](ScreenCapture/) | 区域截图、标注、复制与保存 | [效果](#screencapture) |
| [frameLessScale](frameLessScale/) | 无边框拖动与八方向缩放 | [效果](#framelessscale) |
| [DockWin](DockWin/) | 面板停靠、浮动与标签合并 | [效果](#dockwin) |
| [floatingWin](floatingWin/) | 贴边隐藏与展开 | [效果](#floatingwin) |
| [moveWidget](moveWidget/) | 子控件往返移动 | [效果](#movewidget) |
| [DragObject](DragObject/) | QWidget 鼠标拖动封装 | [效果](#dragobject) |
| [SysteamTrayTest](SysteamTrayTest/) | 系统托盘与窗口隐藏 | [效果](#systeamtraytest) |
| [notify](notify/) | 桌面通知队列与补位动画 | [效果](#notify) |
| [Clock](Clock/) | 中文环形时钟 | [效果](#clock) |

### 聊天与资料

| 示例 | 功能 | 预览 |
| --- | --- | --- |
| [chatMessageWidget](chatMessageWidget/) | 多会话与消息气泡 | [效果](#chatmessagewidget) |
| [chatBubbe](chatBubbe/) | QTextBrowser 气泡样式 | [说明](#chatbubbe) |
| [changeUserInfo](changeUserInfo/) | 个人资料与本地图片选择 | [效果](#changeuserinfo) |

### 绘制与动画

| 示例 | 功能 | 预览 |
| --- | --- | --- |
| [paintEvent](paintEvent/) | 自定义绘制与文字描边 | [效果](#paintevent) |
| [clickedAnimation](clickedAnimation/) | 点击水波与图标动画 | [效果](#clickedanimation) |
| [animation](animation/) | 位移、旋转、透明度与组合动画 | [效果](#animation) |
| [GraphicsEffect](GraphicsEffect/) | 模糊、着色与阴影 | [效果](#graphicseffect) |
| [progress](progress/) | 多种进度条 | [效果](#progress) |
| [Lrc](Lrc/) | 歌词渐变高亮 | [效果](#lrc) |

### 展示与交互

| 示例 | 功能 | 预览 |
| --- | --- | --- |
| [Danmaku](Danmaku/) | 多通道弹幕与实时设置 | [效果](#danmaku) |
| [marqueeLabel](marqueeLabel/) | 富文本跑马灯 | [效果](#marqueelabel) |
| [carouselLabel](carouselLabel/) | 带说明的图片轮播 | [效果](#carousellabel) |
| [banner](banner/) | 自动轮播与手动切换 | [效果](#banner) |
| [suspensionSlide](suspensionSlide/) | 覆盖式滚动条 | [效果](#suspensionslide) |
| [SmoothScrollBarTest](SmoothScrollBarTest/) | 滚轮平滑滚动 | [效果](#smoothscrollbartest) |
| [NodeEditor](NodeEditor/) | 节点拖动连线、画布缩放与 JSON 存取 | [效果](#nodeeditor) |
| [ImageCropper](ImageCropper/) | 图片缩放、比例裁剪与预览 | [效果](#imagecropper) |
| [GalleryWidget](GalleryWidget/) | 卡片分列与动画重排 | [效果](#gallerywidget) |
| [KikyoWaveQt](KikyoWaveQt/) | 流动封面墙、拖动透视与点击聚焦 | [效果](#kikyowaveqt) |
| [IconPanel](IconPanel/) | 图标字体面板 | [效果](#iconpanel) |

### 语言与网页

| 示例 | 功能 | 预览 |
| --- | --- | --- |
| [pinyin](pinyin/) | 汉字拼音首字母提取 | [效果](#pinyin) |
| [JsWithCpp](JsWithCpp/) | WebEngine 与 C++ 双向通信 | [效果](#jswithcpp) |

## 构建与运行

- **环境**：Windows、Visual Studio 2022、v143、Qt VS Tools、Windows SDK。
- **Qt**：工程使用 `Qt5.12.11_msvc2017_32`。可在 Qt VS Tools 中注册该安装项，或选择本机匹配套件。
- **模块**：普通示例使用 Widgets；`KikyoWaveQt` 使用 QML、Quick、QtGraphicalEffects；`JsWithCpp` 需 WebEngine 和 WebChannel。

1. 打开 [QtWidgetsApplication.sln](QtWidgetsApplication.sln)。
2. 选择 `Debug / x86`，将需要的示例设为启动项目后生成运行；性能体验建议使用 `Release / x86`。
3. SDK 或 Qt 路径缺失时，在 VS 中安装或重定向对应配置。解决方案的 x64 选项不代表已配置完整的 64 位 Qt 套件。

`Clock` 启动全屏，按 `Esc` 退出。`JsWithCpp`、`changeUserInfo` 的调试工作目录建议设为 `$(ProjectDir)`。`KikyoWaveQt` 为界面原型，暂未接入音源，详情见其 [README](KikyoWaveQt/README.md)。

Qt Creator 可打开 [slidepuzzlewidget.pro](slidepuzzlewidget/slidepuzzlewidget.pro)；仓库没有统一的顶层 qmake / CMake 工程。

## 效果展示

### KikyoWaveQt

![KikyoWaveQt 流动封面墙与拖动倾斜效果](GIF/35.png)

### rollingBox

![rollingBox 日期滚动选择](GIF/rollingBox.gif)

### frameLessScale

![frameLessScale 无边框窗口缩放](GIF/20.gif)

### marqueeLabel

![marqueeLabel 跑马灯](GIF/23.gif)

### carouselLabel

![carouselLabel 图片轮播](GIF/16.gif)

### DockWin

![DockWin 面板停靠](GIF/14.gif)

### chatMessageWidget

![chatMessageWidget 聊天界面](GIF/15.gif)

### floatingWin

![floatingWin 贴边隐藏](GIF/19.gif)

### moveWidget

![moveWidget 子控件移动](GIF/24.gif)

### LineEdit

![LineEdit 输入框](GIF/22.gif)

### JsWithCpp

![JsWithCpp 网页与 Qt 通信](GIF/21.gif)

### paintEvent

![paintEvent 自定义绘制](GIF/25.gif)

### clickedAnimation

![clickedAnimation 点击动画](GIF/17.gif)

### SysteamTrayTest

![SysteamTrayTest 系统托盘](GIF/26.gif)

### DragObject

![DragObject 控件拖动](GIF/18.gif)

### progress

![progress 进度条](GIF/6.gif)

### changeUserInfo

![changeUserInfo 个人资料](GIF/4.gif)

### animation

![animation 属性动画](GIF/7.gif)

### pinyin

![pinyin 拼音首字母](GIF/11.gif)

### GraphicsEffect

![GraphicsEffect 图形效果](GIF/2.gif)

### suspensionSlide

![suspensionSlide 覆盖式滚动条](GIF/9.gif)

### Lrc

![Lrc 歌词高亮](GIF/1.gif)

### Clock

![Clock 中文环形时钟](GIF/13.gif)

### banner

![banner 图片轮播](GIF/5.gif)

### Verification

![Verification 图形验证码](GIF/3.gif)

### IconPanel

![IconPanel 图标字体面板](GIF/12.gif)

### slidepuzzlewidget

![slidepuzzlewidget 滑块拼图](GIF/10.gif)

### GalleryWidget

![GalleryWidget 图片卡片长廊](GIF/8.gif)

### SmoothScrollBarTest

![SmoothScrollBarTest 平滑滚动](GIF/27.gif)

### ComboBox

![ComboBox 账号下拉框](GIF/28.gif)

### notify

![notify 桌面通知队列](GIF/29.gif)

### Danmaku

![Danmaku 多通道弹幕](GIF/34.png)

### ScreenCapture

![ScreenCapture 区域截图与标注](GIF/33.png)

### NodeEditor

![NodeEditor 节点编辑与连线](GIF/32.png)

### ImageCropper

![ImageCropper 图片裁剪与预览](GIF/31.png)

### ColorPicker

![ColorPicker 取色器](GIF/30.png)

### ButtonBase

无独立效果图，可查看 [SwitchButtonBase](ButtonBase/SwitchButtonBase.h) 和 [SwitchButton](ButtonBase/SwitchButton.h)。

### chatBubbe

无独立效果图，样式见 [chatBubbe.ui](chatBubbe/chatBubbe.ui)。

## 相关项目

| 项目 | 说明 |
| --- | --- |
| [QCefBrowser](https://github.com/KikyoShaw/QCefBrowser) | Qt 集成 CEF 浏览器 |
| [vlcPlayer](https://github.com/KikyoShaw/vlcPlayer) | 基于 VLC 的 Qt 播放器 |
| [ffmpegPlayer](https://github.com/KikyoShaw/ffmpegPlayer) | 基于 FFmpeg 的 Qt 播放器 |
| [MuPDF-Qt](https://github.com/KikyoShaw/MuPDF-Qt) | 基于 MuPDF 的 PDF 阅读器 |
| [OFDEditor](https://github.com/KikyoShaw/OFDEditor) | OFD 文档阅读器 |
| [QtNotepadPlusPlus](https://github.com/KikyoShaw/QtNotepadPlusPlus) | Qt 文本编辑器 |
| [QRcode-Qt](https://github.com/KikyoShaw/QRcode-Qt) | Qt 二维码生成示例 |

## 许可证

[Apache License 2.0](LICENSE)。复用时请同时保留源码中的第三方许可声明。
