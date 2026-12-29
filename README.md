# Demo4

Demo4 练习的是插件接入：鸿蒙原生壳保持原生，跨端页面放在 `plugin` 模块。iOS 宿主也只打开这个共享插件，不打包整个鸿蒙入口应用。

包名是 `com.example.demo4`。插件 Ability 是 `PluginAbility`。iOS 打开插件时使用的实例名是 `com.example.demo4:plugin:PluginAbility`。

## 目录

```text
ArkUIXPluginDemo/
  harmony/          鸿蒙工程
    entry/          原生壳
    plugin/         跨端插件
    .arkui-x/       ArkUI-X 配置和胶水代码
  ios/              iOS 原生宿主
  README.md
```

## 结构

- `entry` 只负责原生首页，按钮会启动 `PluginAbility`。
- `plugin` 是 feature 模块，页面是计数器和待办列表。
- ArkUI-X 只导出 `plugin`，不导出 `entry`。
- iOS 首页是原生页面，点击后用 `PluginViewController` 打开同一套插件页面。
- 壳和插件之间有一次调用、一次回调。鸿蒙用 Ability 传参，iOS 用 Bridge 方法调用。

## 分步提交

每一步只做一件事。对应提交如下。

1. 创建空的鸿蒙壳工程。  
   `Create the empty HarmonyOS shell project.`
2. 给壳工程加上空的 `plugin` feature 模块。  
   `Add an empty plugin feature module to the HarmonyOS shell.`
3. 写原生首页，让壳工程打开插件页。  
   `Make the native shell open the plugin page.`
4. 在插件里写计数器页面。  
   `Add the plugin counter page.`
5. 在插件里写待办列表和详情页。  
   `Add the plugin todo list and detail page.`
6. 加上 ArkUI-X 的 hvigor 插件依赖。  
   `Add the ArkUI-X hvigor plugin dependency.`
7. 根工程和 `plugin` 改成 ArkUI-X 任务，`entry` 继续用原生任务。  
   `Switch the root and plugin builds to ArkUI-X tasks.`
8. 配置只导出 `plugin`。  
   `Export only the plugin module for cross-platform builds.`
9. 补上启动 `PluginAbility` 的 ArkUI-X 胶水代码。  
   `Add the ArkUI-X glue that launches PluginAbility.`
10. 忽略打包产物。  
    `Ignore ArkUI-X packaging outputs.`
11. 给 `plugin` 补上 ArkUI-X 打包需要的 `ohosTest` 目标。  
    `Add the plugin ohosTest target required by ArkUI-X packaging.`
12. 创建只显示原生首页的 iOS 宿主。  
    `Add a native iOS host with the Demo4 home page.`
13. 让 iOS 宿主打开共享插件。  
    `Open the shared plugin from the native iOS host.`

## 本地配置

`harmony/local.properties` 不进仓库，需要自己写：

```properties
nodejs.dir=/Applications/DevEco-Studio.app/Contents/tools/node
arkui-x.dir=/Users/shixiaoyi/Library/ArkUI-X/Sdk
hwsdk.dir=/Applications/DevEco-Studio.app/Contents/sdk
```

路径按本机 SDK 位置修改。

## 鸿蒙运行

在 `ArkUIXPluginDemo/harmony` 编译：

```bash
./hvigorw --stop-daemon
./hvigorw assembleHap --no-daemon
```

模拟器上要分别安装壳包和插件包：

```bash
hdc install -r entry/build/default/outputs/default/entry-default-unsigned.hap
hdc install -r plugin/build/default/outputs/default/plugin-default-unsigned.hap
```

打开应用后，首页是原生壳。点“调用插件”进入插件页，打开时会带上默认字符串参数，页面上会显示“壳工程调用：来自鸿蒙壳的默认参数”。再点“回调壳工程”，会回到壳首页，并显示插件回调内容。

## 导出插件

仍在 `ArkUIXPluginDemo/harmony`：

```bash
/Users/shixiaoyi/Library/ArkUI-X/Sdk/26.0.0/arkui-x/toolchains/bin/ace build ios-framework --debug -s
```

导出结果在 `harmony/.arkui-x/ios/`。里面应有 `plugin` 和 `systemres`，不应有 `entry`。

## iOS 运行

先把插件包和运行时框架同步到 iOS 工程：

```bash
cd ArkUIXPluginDemo/ios
./sync-arkuix.sh
```

再用 Xcode 打开 `ArkUIXPluginDemo/ios/Demo4.xcodeproj`，选 iPhone 模拟器运行。首页是原生壳，点“打开插件页面”时会带上默认字符串参数，插件页会显示“壳工程调用：来自 iOS 壳的默认参数”。再点插件页里的“回调壳工程”，原生壳会弹出回调内容。

`ios/sync-arkuix.sh` 只复制 `plugin` 和 `systemres`。第一次编译前必须先同步，因为 Xcode 会先解析 XCFramework。

## 关键文件

- `harmony/entry/src/main/ets/pages/Index.ets`：原生壳调用插件
- `harmony/entry/src/main/ets/entryability/EntryAbility.ets`：接收插件回调
- `harmony/plugin/src/main/ets/shell/ShellLink.ets`：插件侧调用和回调
- `harmony/plugin/src/main/ets/pages/PluginHome.ets`：插件首页
- `harmony/plugin/src/main/ets/components/MainPage.ets`：计数器、待办列表和回调按钮
- `harmony/plugin/src/main/ets/components/DetailPage.ets`：待办详情
- `harmony/.arkui-x/arkui-x-config.json5`：只导出 `plugin`
- `ios/Demo4/PluginConfig.h`：iOS 侧插件常量
- `ios/Demo4/PluginViewController.m`：iOS 打开插件页，并调用插件方法
- `ios/Demo4/ShellBridge.m`：iOS 接收插件回调
- `ios/sync-arkuix.sh`：同步共享插件包
