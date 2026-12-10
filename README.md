> [!IMPORTANT]
> **本模块是 LSPosed / Vector 模块（Xposed 框架），不是 Magisk/KernelSU 模块。**
> 必须先在 Vector（或 LSPosed）中启用并勾选作用域 `com.android.incallui` 才会生效。
> 模块本身不需要 root：有 root 只是方便装 Vector；没有 root 但已装 Vector/LSPosed 也能用。

# 通话非全屏（InCall Freeform）

**通过 hook 进 MIUI 系统自带游戏工具箱接听电话的功能，让全局可接听电话时不弹出前台全屏弹窗。**

小米的「游戏工具箱」在游戏进行中接听电话时，不会拉起全屏通话界面，而是用小窗/悬浮样式接听。本模块复用这套能力：把 InCallUI 里「是否游戏模式」的判断固定为真，于是**不管你当时在不在游戏里，接听电话都不会再全屏弹窗**。

> 适用：小米 HyperOS 4 / Android 17（含 Xiaomi 18 Fold 等折叠屏）。需要 LSPosed 或 Vector。

## 原理

游戏工具箱让来电非全屏，靠的是 InCallUI 内部这个判断：

```java
com.android.incallui.util.Utils.isGameMode(Context)  // 返回 boolean
```

游戏进行中它为 true，InCallUI 就走小窗/悬浮样式。本模块直接 hook 该方法、固定返回 `true`，等于**把游戏工具箱的接听方式全局打开**。

**作用域只有 `com.android.incallui`，不修改系统框架、不影响游戏加速本身。**

## 效果

- 来电/接听：小窗样式，不接管全屏
- 双击小窗：放大为全屏通话界面
- 不影响通话功能、通话录音、蓝牙通话

## 安装

1. 安装 `incallfreeform.apk`（Releases 里的附件，或自行构建）
2. 打开 Vector / LSPosed → 模块 → 启用「通话非全屏」
3. 作用域勾选：`com.android.incallui`（电话 / 通讯录与拨号）
4. 结束一次「电话」App 进程，或重启手机，使 hook 生效
5. 让别人打一个电话，接听后观察是否为小窗样式

> 已启用过旧版（包名相同）时，覆盖安装后建议在 Vector 里确认作用域只剩 `com.android.incallui`。

## 验证 / 排查

LSPosed 日志里会出现：

```
InCallFreeform: Utils.isGameMode -> true
```

出现即表示模块在该进程生效。没出现时：

- 确认作用域已勾选 `com.android.incallui`
- 结束「电话」进程后重新来电（hook 只在进程启动时加载）
- 确认 `com.android.incallui` 没有被系统冻结/省电限制

## 关闭 / 卸载

- Vector 里关闭模块 → 重启「电话」进程或重启手机，即恢复系统默认全屏
- 或直接卸载 APK

## 构建

依赖：

- JDK 17
- Android SDK：`build-tools;34.0.0`、`platforms;android-34`
- Xposed API：`api-82.jar`（如 `de.robv.android.xposed:api:82`）

```bash
XPOSED_API=/path/to/api-82.jar ANDROID_HOME=/path/to/android-sdk ./build.sh
# 产物：build/incallfreeform.apk
```

`build.sh` 使用 `aapt` + `javac` + `d8` + `apksigner`，不依赖 Gradle。

## 目录结构

```
app/src/main/
├── AndroidManifest.xml          # xposedmodule / scope 元数据
├── assets/xposed_init           # 入口类
├── java/com/dshgo/incallgame/
│   └── Hook.java                # 唯一 hook：Utils.isGameMode -> true
└── res/values/strings.xml       # 名称、描述、作用域数组
build.sh                         # 命令行构建脚本
```

## 风险说明

- 这是修改系统「游戏模式」判定的 hook，可能随系统更新失效（类名/方法名变化）
- 强制游戏模式后，通话界面样式与小窗行为由 HyperOS 决定，不同机型/版本可能不同
- 仅作用于 InCallUI 进程，不影响其他应用；出问题在 Vector 关闭模块即可恢复

## License

MIT
