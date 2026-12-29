import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

const DOMAIN = 0x0000;

export default class PluginAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'Demo4', 'PluginAbility onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'Demo4', 'PluginAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/PluginHome', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'Demo4', 'Failed to load PluginHome: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'Demo4', 'PluginHome loaded');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'Demo4', 'PluginAbility onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'Demo4', 'PluginAbility onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'Demo4', 'PluginAbility onBackground');
  }
}
