import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const BUNDLE_NAME = 'com.example.demo4';
const PLUGIN_MODULE = 'plugin';
const PLUGIN_ABILITY = 'PluginAbility';

@Entry
@Component
struct Index {
  build() {
    Column() {
      Text('Demo4 原生壳')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 12 })

      Text('跨端页面放在 plugin 模块')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ bottom: 32 })

      Button('打开插件页面')
        .width('70%')
        .height(44)
        .onClick(() => {
          this.openPlugin();
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FFFFFF')
  }

  private openPlugin(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    context.startAbility({
      bundleName: BUNDLE_NAME,
      moduleName: PLUGIN_MODULE,
      abilityName: PLUGIN_ABILITY
    }).then(() => {
      hilog.info(DOMAIN, 'Demo4', 'start PluginAbility succeeded');
    }).catch((err: Error) => {
      hilog.error(DOMAIN, 'Demo4', 'start PluginAbility failed: %{public}s', JSON.stringify(err));
    });
  }
}
