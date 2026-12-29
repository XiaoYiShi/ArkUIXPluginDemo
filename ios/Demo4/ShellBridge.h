#import <libarkui_ios/BridgePlugin.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ShellBridgeDelegate <NSObject>
- (void)shellBridgeDidReceiveCallback:(NSString *)reply;
@end

@interface ShellBridge : BridgePlugin

@property (nonatomic, weak) id<ShellBridgeDelegate> callbackDelegate;

@end

NS_ASSUME_NONNULL_END
