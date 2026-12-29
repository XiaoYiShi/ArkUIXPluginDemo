#import <libarkui_ios/StageViewController.h>

NS_ASSUME_NONNULL_BEGIN

@protocol PluginViewControllerDelegate <NSObject>
- (void)pluginViewControllerDidReceiveCallback:(NSString *)reply;
@end

@interface PluginViewController : StageViewController

@property (nonatomic, weak) id<PluginViewControllerDelegate> callbackDelegate;

@end

NS_ASSUME_NONNULL_END
