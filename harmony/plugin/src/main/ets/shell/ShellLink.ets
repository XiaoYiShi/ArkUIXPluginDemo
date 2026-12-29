import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import bridge from '@arkui-x.bridge';

const DOMAIN = 0x0000;
const BUNDLE_NAME = 'com.example.demo4';
const ENTRY_MODULE = 'entry';
const ENTRY_ABILITY = 'EntryAbility';

export const BRIDGE_NAME = 'Demo4ShellBridge';
export const SHELL_CALL_METHOD = 'onShellCall';
export const PLUGIN_CALLBACK_METHOD = 'onPluginCallback';
export const SHELL_MESSAGE_KEY = 'shellMessage';
export const PLUGIN_REPLY_KEY = 'pluginReply';
export const DEFAULT_SHELL_MESSAGE = '默认参数';

let bridgeImpl: bridge.BridgeObject | null = null;

export function saveShellMessage(message: string): void {
  AppStorage.setOrCreate(SHELL_MESSAGE_KEY, message);
}

export function readShellMessage(): string {
  const cached = AppStorage.get<string>(SHELL_MESSAGE_KEY);
  return cached && cached.length > 0 ? cached : DEFAULT_SHELL_MESSAGE;
}

export function setupPluginBridge(): void {
  try {
    bridgeImpl = bridge.createBridge(BRIDGE_NAME);
    bridgeImpl.registerMethod({
      name: SHELL_CALL_METHOD,
      method: (message: string): string => {
        saveShellMessage(message);
        hilog.info(DOMAIN, 'Demo4', 'plugin received shell call: %{public}s', message);
        return '插件已收到调用';
      }
    });
    hilog.info(DOMAIN, 'Demo4', 'plugin bridge ready');
  } catch (err) {
    bridgeImpl = null;
    hilog.info(DOMAIN, 'Demo4', 'plugin bridge unavailable: %{public}s', JSON.stringify(err));
  }
}

export function callbackToShell(reply: string, context: common.UIAbilityContext): void {
  if (bridgeImpl) {
    bridgeImpl.callMethod(PLUGIN_CALLBACK_METHOD, reply).then(() => {
      hilog.info(DOMAIN, 'Demo4', 'plugin callback to iOS shell succeeded');
    }).catch((err: Error) => {
      hilog.error(DOMAIN, 'Demo4', 'plugin callback to iOS shell failed: %{public}s', JSON.stringify(err));
    });
    return;
  }

  context.startAbility({
    bundleName: BUNDLE_NAME,
    moduleName: ENTRY_MODULE,
    abilityName: ENTRY_ABILITY,
    parameters: {
      pluginReply: reply
    }
  }).then(() => {
    hilog.info(DOMAIN, 'Demo4', 'plugin callback to HarmonyOS shell succeeded');
  }).catch((err: Error) => {
    hilog.error(DOMAIN, 'Demo4', 'plugin callback to HarmonyOS shell failed: %{public}s', JSON.stringify(err));
  });
}
