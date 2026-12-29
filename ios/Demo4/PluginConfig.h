#import <Foundation/Foundation.h>

static NSString * const Demo4BundleDirectory = @"arkui-x";
static NSString * const Demo4BundleName = @"com.example.demo4";
static NSString * const Demo4PluginModule = @"plugin";
static NSString * const Demo4PluginAbility = @"PluginAbility";

static inline NSString * Demo4PluginInstanceName(void) {
    return [NSString stringWithFormat:@"%@:%@:%@", Demo4BundleName, Demo4PluginModule, Demo4PluginAbility];
}
