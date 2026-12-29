#import "PluginViewController.h"
#import "PluginConfig.h"
#import "ShellBridge.h"
#import <libarkui_ios/BridgePlugin.h>
#import <libarkui_ios/MethodData.h>

@interface PluginViewController () <IMethodResult, ShellBridgeDelegate>
@property (nonatomic, strong) ShellBridge *bridge;
@end

@implementation PluginViewController

- (instancetype)initWithInstanceName:(NSString *)instanceName {
    self = [super initWithInstanceName:instanceName];
    if (self) {
        self.bridge = [[ShellBridge alloc] initBridgePlugin:Demo4BridgeName bridgeManager:[self getBridgeManager]];
        self.bridge.methodResult = self;
        self.bridge.callbackDelegate = self;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.extendedLayoutIncludesOpaqueBars = YES;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"调用插件"
                                                                              style:UIBarButtonItemStylePlain
                                                                             target:self
                                                                             action:@selector(callPlugin)];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.navigationController.navigationBarHidden = NO;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.navigationBarHidden = YES;
}

- (void)callPlugin {
    MethodData *method = [[MethodData alloc] initMethodWithName:Demo4ShellCallMethod
                                                      parameter:@[Demo4ShellCallMessage]];
    [self.bridge callMethod:method];
}

- (void)shellBridgeDidReceiveCallback:(NSString *)reply {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([self.callbackDelegate respondsToSelector:@selector(pluginViewControllerDidReceiveCallback:)]) {
            [self.callbackDelegate pluginViewControllerDidReceiveCallback:reply];
        }

        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"插件回调"
                                                                     message:reply
                                                              preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    });
}

- (void)onSuccess:(NSString *)methodName resultValue:(id)resultValue {
    NSLog(@"call %@ succeeded: %@", methodName, resultValue);
}

- (void)onError:(NSString *)methodName errorCode:(ErrorCode)errorCode errorMessage:(NSString *)errorMessage {
    NSLog(@"call %@ failed: %d %@", methodName, errorCode, errorMessage);
}

- (void)onMethodCancel:(NSString *)methodName {
    NSLog(@"call %@ cancelled", methodName);
}

@end
