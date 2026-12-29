import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

const DOMAIN = 0x0000;
const PLUGIN_REPLY_KEY = 'pluginReply';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'Demo4', 'EntryAbility onCreate');
    AppStorage.setOrCreate(PLUGIN_REPLY_KEY, '还没有收到插件回调');
    this.savePluginReply(want);
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'Demo4', 'EntryAbility onNewWant');
    this.savePluginReply(want);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'Demo4', 'EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'Demo4', 'EntryAbility onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'Demo4', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'Demo4', 'Succeeded in loading the content.');
    });

    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'Demo4', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'Demo4', 'EntryAbility onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'Demo4', 'EntryAbility onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'Demo4', 'EntryAbility onBackground');
  }

  private savePluginReply(want: Want): void {
    const parameters = want.parameters;
    if (parameters && parameters[PLUGIN_REPLY_KEY]) {
      AppStorage.setOrCreate(PLUGIN_REPLY_KEY, `插件回调：${parameters[PLUGIN_REPLY_KEY]}`);
    }
  }
}
