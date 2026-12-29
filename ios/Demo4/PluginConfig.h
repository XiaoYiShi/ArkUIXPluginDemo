#import <Foundation/Foundation.h>

static NSString * const Demo4BundleDirectory = @"arkui-x";
static NSString * const Demo4BundleName = @"com.example.demo4";
static NSString * const Demo4PluginModule = @"plugin";
static NSString * const Demo4PluginAbility = @"PluginAbility";
static NSString * const Demo4BridgeName = @"Demo4ShellBridge";
static NSString * const Demo4ShellCallMethod = @"onShellCall";
static NSString * const Demo4ShellCallMessage = @"来自 iOS 壳的默认参数";

static inline NSString * Demo4PluginInstanceName(void) {
    return [NSString stringWithFormat:@"%@:%@:%@", Demo4BundleName, Demo4PluginModule, Demo4PluginAbility];
}
