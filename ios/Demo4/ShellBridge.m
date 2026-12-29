#import "ShellBridge.h"

@implementation ShellBridge

- (NSString *)onPluginCallback:(id)message {
    NSString *reply = @"插件没有返回数据";
    if ([message isKindOfClass:[NSString class]] && [(NSString *)message length] > 0) {
        reply = (NSString *)message;
    } else if (message) {
        reply = [NSString stringWithFormat:@"%@", message];
    }

    if ([self.callbackDelegate respondsToSelector:@selector(shellBridgeDidReceiveCallback:)]) {
        [self.callbackDelegate shellBridgeDidReceiveCallback:reply];
    }
    return @"iOS 壳已收到回调";
}

@end
