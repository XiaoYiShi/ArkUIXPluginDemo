# 插件 Ability、页面栈和桥接边界

这份笔记整理 Demo4 后面讨论过的生命周期和交互边界。当前仓库代码仍停在上次提交：鸿蒙壳用 `startAbility` 打开 `PluginAbility`，iOS 用 `PluginViewController` 打开同一套插件页。下面既对照这份 Demo，也记下以后接入时容易踩到的边界。

包名是 `com.example.demo4`。插件导出入口是 `PluginAbility`。iOS 实例名是 `com.example.demo4:plugin:PluginAbility`。

## 1. 当前 Demo 实际怎么跳

鸿蒙壳首页调用插件时，启动的是新的 Ability：

```text
EntryAbility
  -> startAbility(PluginAbility)
  -> PluginHome / MainPage
  -> Navigation 进入 DetailPage
```

所以鸿蒙上点“调用插件”会像跳到另一个任务。feature 模块的页面不能被另一个 HAP 直接用 Navigation 打开，跨 HAP 的官方跳转就是 `startAbility`。

iOS 宿主没有鸿蒙 Ability 任务栈。打开插件时，是在原生 `UINavigationController` 上 push 一个容器：

```text
UINavigationController
  ├── HomeViewController
  └── PluginViewController    绑定 PluginAbility
        └── ArkUI Navigation
              ├── MainPage
              └── DetailPage
```

插件里从列表进详情，走的是 ArkUI `Navigation`，不会再新建一个 iOS 页面，也不会再初始化一个 Ability。

## 2. 两层页面栈

iOS 上始终有两层栈，职责分开：

| 栈 | 谁管理 | 压入什么 |
|---|---|---|
| 原生栈 | `UINavigationController` | 原生首页、插件容器 `PluginViewController` |
| 插件栈 | ArkUI `Navigation` | 插件列表、详情等跨端页面 |

推荐边界：

1. iOS 原生栈只负责“进插件 / 出插件”。
2. 插件内部再跳页，继续用 ArkUI `Navigation`。
3. 只有需要独立生命周期、独立容器时，才再开一个 Ability。

插件内部 push 多层页面，不会每次都初始化新 Ability。Ability 对应的是容器，不是每一页 ArkUI 页面。

## 3. Ability 导出入口

给 iOS 用的 UI 插件，鸿蒙侧仍要保留带 `UIAbility` 的 HAP。HAR 可以放共享 UI，但不能单独作为 ArkUI-X 的跨端启动模块。

`PluginAbility` 在这条链路里是加载入口和生命周期适配器。业务调用走 Bridge，不靠 Ability 本身当接口。

多个 UI 入口时，插件式接入通常仍用同一个 Ability，打开参数决定首屏。鸿蒙壳如果以后改成同 Ability 内 Navigation，可以不再为打开插件启动新 Ability；iOS 导出仍需要这个 Ability 入口。

## 4. 生命周期怎么同步

同步对象是 **Ability 和 `StageViewController` 容器**。页面显示、隐藏走 ArkUI 页面生命周期。

`StageViewController` 是 Ability 在 iOS 上的生命周期入口。框架把容器事件映射到 Ability：

| iOS 容器事件 | Ability / 窗口 |
|---|---|
| `viewDidLoad` | `onCreate`，并进入前台 |
| `viewWillAppear` | `onForeground` |
| `viewDidDisappear` | `onBackground` |
| 控制器释放 | `onDestroy` |

应用前后台由宿主转给当前 Ability。当前 Demo 在 `AppDelegate` 里调用：

- `applicationDidBecomeActive` -> `callCurrentAbilityOnForeground`
- `applicationDidEnterBackground` -> `callCurrentAbilityOnBackground`

ArkUI-X 6.1 以后，Ability 的 `onForeground` / `onBackground` 可以自动触发。这份 Demo 仍保留了显式转发。

详情页显示、隐藏时，走 `NavDestination` 的 `onShown` / `onHidden`。这时 Ability 仍在前台，因为容器还在屏幕上。从详情回到列表，只是 ArkUI 栈弹出。

整插件返回 iOS 首页时，`PluginViewController` 离开导航栈，Ability 先后台，控制器释放后再 `onDestroy`。

页面生命周期和应用前后台也要分开看。App 切前后台，不会代替 NavDestination 的显示回调。

## 5. 返回手势

容器外的 iOS 返回，和插件内的 ArkUI 返回，会抢同一条手势。官方分流接口是 `StageViewController.processBackPress`：

- 返回 `true`：插件内部还有上级页，框架已经把 ArkUI 栈弹回去，iOS 容器留在当前页
- 返回 `false`：插件已经回到根页，这时才允许 iOS 弹出整个 `PluginViewController`

侧滑要接到 `UINavigationController.interactivePopGestureRecognizer`：

```objc
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    if (gestureRecognizer == self.navigationController.interactivePopGestureRecognizer) {
        if ([self processBackPress]) {
            return NO;
        }
        return YES;
    }
    return YES;
}
```

导航栏返回按钮也走同一判断：先调 `processBackPress`，返回 `false` 时再 `popViewController`。

当前 Demo 还没接这层判断。插件页开着 iOS 导航栏，详情页标题栏是隐藏的，所以左上角返回和侧滑会直接离开整个插件。

官方示例是在手势开始时立刻调用 `processBackPress`，插件内返回通常是直接切页，交互式跟手动画会弱一些。

## 6. iOS 连续 push 多个 PluginViewController

框架允许这样做。`initWithInstanceName:` 收到的是 `bundle:module:ability`，内部会再拼自增 `instanceId`：

```text
com.example.demo4:plugin:PluginAbility:0
com.example.demo4:plugin:PluginAbility:1
```

每个容器都有自己的窗口、页面和 Ability 生命周期。原生栈本身也支持这样压栈。

当前 Demo 每次打开都新建容器：

```objc
PluginViewController *page = [[PluginViewController alloc] initWithInstanceName:Demo4PluginInstanceName()];
[self.navigationController pushViewController:page animated:YES];
```

`PluginAbility` 没写 `launchType`，鸿蒙默认是单实例。ArkUI 自己 `startAbility` 时，宿主应先走 `handleSingleton`。iOS 壳如果手动 `new` 再 `push`，会绕过这层复用。

按当前初始化方式叠多层，会碰到这些边界：

- 每个 `PluginViewController` 都创建同名 `Demo4ShellBridge`，后一份会覆盖前一份
- 待办、计数、壳参数放在进程级 `AppStorage`，多实例会互相改
- 每个容器都是一套完整运行时
- 每一层都要自己处理 `processBackPress`

页面能出来，调用、回调和插件状态会互相抢。

## 7. 单例 Ability 和一份桥

对“壳里挂一个跨端插件”这种接法，更稳的边界是：

- `PluginAbility` 做成单例
- 进程里只留一份 Bridge
- 插件内部页面继续用 Navigation
- iOS 再次打开时复用已有 `PluginViewController`

这和 Flutter 引擎复用是同一类思路：一份运行时，一份通道，页面在内部跳。

鸿蒙单例约定：

- 第一次打开：`onCreate` -> `onWindowStageCreate` -> `onForeground`
- 实例还活着时再打开：只走 `onNewWant`，然后 `onForeground`
- 容器释放后：`onBackground` -> `onWindowStageDestroy` -> `onDestroy`

参数入口要同时写在 `onCreate` 和 `onNewWant`。Bridge 只在首次创建。

iOS 打开插件时：

1. 栈里已有 `PluginViewController`：复用它，更新参数
2. 栈里还没有：才创建并 push
3. Bridge 只创建一次
4. 插件自己 `startAbility` 再拉起同一 Ability 时，先问 `handleSingleton`

`handleSingleton` 返回 `YES`，表示已经复用成功，宿主不要再新建容器。

单例能收掉的问题：

- 同名 Bridge 被后一个容器覆盖
- 多个容器抢同一组 `AppStorage`
- 重复拉起 Ability
- 多层容器各自接返回手势

和 Flutter 还有一处差别。Flutter Engine 可以在页面 pop 后继续留在进程里。ArkUI-X 的 Ability 生命周期跟 `StageViewController` 绑在一起。`PluginViewController` 被弹出并释放后，Ability 会 `onDestroy`。下次再打开，会重新创建。这仍然是单例，只是同一时刻只有一份；页面关掉后不会自动常驻。

如果希望关掉插件页之后状态还在，需要宿主把这个 `PluginViewController` 留住，下次再 push 同一个实例。那是更接近 Flutter 引擎保活的做法，和 `launchType: singleton` 不是同一层。

单例覆盖不到的场景：

```text
首页 -> 插件页 A -> 原生页 -> 插件页 B
```

如果返回时 A 还要保持自己的列表和详情栈，就超出单例能力，需要多实例 Ability，并把桥和状态按实例拆开。

## 8. Ability 不复用时的桥

Ability 不复用、iOS 按参数 push 不同类型页面时，可以按页面类型各建一座桥。前提是桥名不同，并且同一种类型同一时刻栈上只有一份。

```text
待办页  -> TodoPageBridge
设置页  -> SettingsPageBridge
```

不同名字可以同时存在。同名再注册会把上一份拆掉。

同一种类型又 push 了好几层，并且 Ability 也创建了好几份，只要还共用一个桥名，桥就会被覆盖：

```text
push 待办页 A  -> 注册 TodoPageBridge，当前桥属于 A
push 待办页 B  -> 同名再注册，A 的桥被拆掉
push 待办页 C  -> 同名再注册，B 的桥被拆掉
```

这时壳调用只会打到 C。A、B 还在栈下面，页面可能还在，但桥已经不在登记表里。返回 B 后，B 的桥不会自动重新挂回去。

同类型也要叠多层时，桥名必须升到实例级，例如 `TodoPageBridge_A`。新版 Bridge 不再绑 `instanceId`，这个实例 key 要由打开参数自己带进去，iOS 和 ArkTS 用同一个名字建桥。

页面销毁时，如果栈里已经没有这种类型或这个实例，应注销对应桥。

桥按类型或实例拆开之后，状态也要跟着拆。全局 `AppStorage` 不拆的话，桥虽然分开了，列表和回调仍会串。

## 9. 为什么 Ability 能重建，桥不能同名重建

Ability 的身份是实例。每次创建 `StageViewController`，框架都会发新的 `instanceId`。每个实例有自己的窗口、页面和生命周期。

桥的身份是名字。查找时用的是 `bridgeName + methodName`，没有 Ability 实例号。进程里的登记表是 `名字 -> 桥对象`。

所以：

- Ability 可以建好几份，旧实例还能留在栈里
- 桥也可以再建，但必须换名字
- 同名桥在进程里只能留一座

早期 Bridge 接口带过 `instanceId`，并且和 `StageViewController` 绑定。后来官方把 Bridge 改成应用级通道，方便壳工程在任意原生页调用。代价就是同名桥全局只能有一座。

这和 Flutter MethodChannel 按通道名查找是一类规则。Ability 更像可以创建多份的页面容器，Bridge 更像全局通道。

## 10. 以后改代码时可以按这张表检查

| 动作 | 应该发生的事 |
|---|---|
| 第一次打开插件 | 新建容器，`onCreate`，创建 Bridge |
| 单例且实例还在时再打开 | 复用容器，更新参数，不新建 Ability |
| 插件内进详情 | 只动 ArkUI 栈 |
| 从插件根页返回首页 | 弹出容器，Ability 销毁 |
| 返回首页后再打开 | 重新创建一份 Ability |
| 壳调用插件 / 插件回调壳 | 单例时走同一份 Bridge |
| 不同类型页面同时在栈上 | 每种类型一座不同名的桥 |
| 同类型页面叠多层且 Ability 不复用 | 每个实例一座桥，状态也按实例隔离 |
| 插件内返回 / iOS 返回 | 先 `processBackPress`，根页再弹容器 |

当前 Demo 够用，是因为首页通常只打开一次插件，栈上通常只有一个 `PluginViewController`。这些边界是给以后页面变多、栈变深时用的。
