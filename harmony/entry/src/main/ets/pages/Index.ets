import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const BUNDLE_NAME = 'com.example.demo4';
const PLUGIN_MODULE = 'plugin';
const PLUGIN_ABILITY = 'PluginAbility';
const SHELL_MESSAGE = '来自鸿蒙壳的默认参数';

@Entry
@Component
struct Index {
  @StorageLink('pluginReply') callbackText: string = '还没有收到插件回调';

  build() {
    Column() {
      Text('Demo4 原生壳')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 12 })

      Text('跨端页面放在 plugin 模块')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ bottom: 16 })

      Text(this.callbackText)
        .fontSize(14)
        .fontColor('#1976D2')
        .margin({ bottom: 32 })

      Button('调用插件')
        .width('70%')
        .height(44)
        .onClick(() => {
          this.callPlugin();
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FFFFFF')
  }

  private callPlugin(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    context.startAbility({
      bundleName: BUNDLE_NAME,
      moduleName: PLUGIN_MODULE,
      abilityName: PLUGIN_ABILITY,
      parameters: {
        shellMessage: SHELL_MESSAGE
      }
    }).then(() => {
      hilog.info(DOMAIN, 'Demo4', 'call PluginAbility succeeded');
    }).catch((err: Error) => {
      hilog.error(DOMAIN, 'Demo4', 'call PluginAbility failed: %{public}s', JSON.stringify(err));
    });
  }
}
