# 小小司机

为约4岁儿童设计的 Flutter 离线驾驶游戏。双手竖握手机，像方向盘一样左右转动，控制小车收集金币、躲避软路障。包含草地、海边、糖果三种场景，以及粒子、保护泡泡、原创背景音乐和音效。

## 本机双端打包

在这台 Mac 上双击 [双端打包.command](双端打包.command)，或在 Flutter 项目目录运行 `python3 tools/package_mobile.py`。脚本读取 `pubspec.yaml` 的版本号和构建号，依次构建 Android release 和 iOS Ad Hoc，并核对包名、版本与签名。两个平台都通过后才更新本机 `dist/`，不会上传到分发平台。脚本使用本机已缓存的 Dart 依赖。

- `little-driver-android.apk` 和 `little-driver-ios.ipa` 始终指向最近一次成功打包的版本。
- `little-driver-v1.4.0+6.apk` 和 `little-driver-v1.4.0+6.ipa` 是按版本保存的文件示例。同一版本与构建号再次打包会覆盖对应文件。
- 新版打包前修改 `pubspec.yaml` 中的 `version`，例如 `1.4.1+7`。脚本不会自行修改版本。
- iOS 使用团队 D76FYB6A7W 的自动签名，只能安装到该次 Ad Hoc 描述文件包含的设备。安卓沿用本项目测试签名。

## 开始体验

当前体验版为 1.4.0（构建号 6）。安卓使用 `dist/little-driver-android.apk`，iPhone 使用 `dist/little-driver-ios.ipa`。后者仅支持已加入本次 Ad Hoc 描述文件的设备。

1. 打开「小小司机」，选择场景，点「开车出发」。
2. 竖握手机，上端朝上，屏幕稍向自己倾斜；保持舒服的姿势，点「准备好啦，出发！」完成校准。
3. 倒数3秒后，向左或向右轻轻转动手机。小车自动向前，每局90秒。
4. 收集金币，不小心碰到路障只短暂减速，不会失败。暂停页可重新校准或关闭音乐。
5. 如果手机平放，倾斜方向不稳定，游戏保留上次有效方向；请竖握手机。仅支持手机倾斜控制方向；读取传感器失败时会暂停并提供重试。

设置可独立关闭音乐与音效，选择舒缓或轻快速度；设置和最佳记录保存在设备本机。iPhone采用环境音频，静音开关开启时可能听不到声音，请检查静音开关与媒体音量。

## 工程结构

- `docs/game-design.md`：先于实现完成的产品与技术设计。
- `lib/game/game_model.dart`：独立规则、生成、碰撞、保护、倒计时、倾斜滤波。
- `lib/game/road_painter.dart`：绘本赛道、小车、金币、路障、粒子与方向盘。
- `lib/main.dart`：首页、设置、准备、驾驶、暂停、结算及生命周期。
- `android/.../MainActivity.kt`：SensorManager、SoundPool、MediaPlayer及本机设置。
- `ios/Runner/AppDelegate.swift`：CoreMotion、AVAudioPlayer及本机设置。
- `tools/generate_audio.py`：标准库生成原创WAV声音。
- `tools/generate_icons.swift`：生成小车应用图标。
- `test/game_test.dart`：模型和页面流程验证。

## 开发与构建

本次构建使用 Flutter 3.47.9 所附 Dart 3.13，Android Gradle Plugin 8.11.1、Gradle 8.14.3、Kotlin 2.2.20、JDK 21、Android SDK 35。Android最低API以Flutter默认minSdk配置为准，iOS最低版本以 Xcode 工程配置为准。无第三方运行时插件。

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build ios --release
```

本机 `android/local.properties` 定位 Flutter 和 Android SDK（已忽略）；`android/gradle.properties` 当前设有本机JDK21路径，换机器请删除 `org.gradle.java.home` 或改为自己的JDK21路径。Flutter可能优先使用Android Studio内置JDK25，与本工程Gradle不兼容，可指定Flutter的JDK21配置，或用JDK21直接执行Gradle。

安卓体验包使用debug签名的release构建，便于本地安装，不是商店发布签名。iPhone使用用户指定团队的自动开发签名，未发布到App Store。网络依赖只在构建时下载；游戏运行不需要网络权限。

项目没有 C++ 目标。Android 构建使用 NDK 28.2.13676358 的工具移除预编译引擎库中的调试符号，生成同时支持 arm32、arm64 和 x86_64 的通用体验包。

最低支持 Android 7.0。

## 1.4 画面与动作

恐龙和戴头盔的小猪车手背对镜头，朝前方跑动。两脚交替蹬地、腾空、收腿和落地，两臂相对双腿反向摆动，转弯时头部随方向偏转。恐龙摆尾，小猪的围巾和耳朵随风摆动。飞机逐渐升起、压翼转弯，结束前降低高度。坦克两条履带在转弯时有速度差，炮塔跟随转向。小车车轮贴地，悬挂、旗子、车窗反光和刹车灯各自响应行驶状态。

起伏弯道、道具和角色脚下的路面共用投影。远处有分层云、热气球、飞鸟和山脊，近处可见花丛、围栏、海面波光和彩色糖果。道路上有转动的星形金币、悬浮的道具球和带反光条的路锥。撞碎路锥时，橙白碎片向两侧弹出并下落。

[双角色跑步](docs/qa/v14-runners.gif) · [三个场景](docs/qa/v14-ride.png) · [转向、吃币和飞机变身](docs/qa/v14-drive.gif) · [设计说明](docs/game-design.md)

使用 `flutter analyze` 和 `flutter test` 检查项目。另有两个预览导出测试，使用预设输入驱动游戏本身，动图不含声音。可在这台 Mac 上运行以下命令复现。

```sh
frames=$(mktemp -d)
flutter test --dart-define=RIDE_FRAMES="$frames" tools/render_ride_test.dart tools/render_runners_test.dart
swift tools/encode_motion.swift "$frames"
```

## 版本1点1新增体验

- 透视道路、远山和天空、近大远小的物体、带高光和阴影的玩具车，底部玩具仪表台与可按喇叭的方向盘。
- 轻轻摇摆只作用于车身；家长设置可关闭，不会晃动整个画面。
- 泡泡盾、小磁铁、彩虹星：拾取后进入顶部按钮，点击使用；分别保护8秒、吸金币8秒、双倍金币6秒，每类最多存3个。
- 飞机、坦克、恐龙、小猪车手：碰到相应图案的道具后自动变身10秒，期间撞碎路障，不会再生成或保留其他变身道具；结束回到小车并短暂保护。
- 儿歌器乐版小星星、两只老虎，以及原创欢乐兜风；在家长设置选择，在暂停页也可换歌。录音由本项目重新编排合成，详见assets/audio/README.md。

本次17项测试通过，覆盖4种自动变身、变身期间禁刷、碎块、暂停冻结、道具库存、吸金币、双倍奖励、按钮使用及全部场景造型绘制。

新版交付：dist/little-driver-v1.1.0.apk（同时更新通用文件名little-driver-android.apk）。iOS 1.1已通过上海诚助团队自动签名构建，本次未重新安装到真机；手机上此前安装的是1.0版。造型预览：docs/qa/v11-forms.png。

## 版本1点1点1操作更新

移除左右按钮、道路拖动和触控模式开关。旧版保存的触控设置不再读取，统一使用倾斜控制方向；保留点击使用道具和按方向盘鸣笛。传感器失败时提示重试并暂停驾驶。新版安卓包为dist/little-driver-v1.1.1.apk。

## 版本1点2沉浸反馈

巡航速度提高约15%～17%，起步仍有缓加速；奖励生成更紧凑。五种形态有各自行驶动效及循环声音，叠加场景环境声；连吃金币升调、浮动加分、变身光环、末段提醒和恢复音效。保持倾斜转向、无失败和变身期间禁刷规则。

渲染重绘与HUD刷新分离；音频通道控制去重，暂停和后台停止循环。安卓版为dist/little-driver-v1.2.0.apk。参考来源和技术限制见docs/game-design.md版本1点2。

1.2验证：23项功能测试与静态分析通过，Android release构建通过。帧率一致性为规则模型的自动化验证，并非真机60帧性能承诺。远端origin已确认为https://github.com/zhaoxianxin/flutter_drive_car.git；本次未提交或推送。

iOS本次仅完成无签名编译验证，未安装到真机。效果预览：docs/qa/v12-motion.gif。安卓包已确认版本1.2.0与新增14个WAV资源均已包含。
