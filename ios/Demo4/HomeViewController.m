#import "HomeViewController.h"
#import "PluginConfig.h"
#import "PluginViewController.h"
#import <libarkui_ios/WantParams.h>

@interface HomeViewController ()
@property (nonatomic, strong) UILabel *callbackLabel;
@end

@implementation HomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];

    UILabel *title = [[UILabel alloc] init];
    title.text = @"Demo4 原生壳";
    title.font = [UIFont boldSystemFontOfSize:28];
    title.textAlignment = NSTextAlignmentCenter;
    title.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *subtitle = [[UILabel alloc] init];
    subtitle.text = @"跨端页面来自共享 plugin";
    subtitle.font = [UIFont systemFontOfSize:16];
    subtitle.textColor = [UIColor darkGrayColor];
    subtitle.textAlignment = NSTextAlignmentCenter;
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;

    self.callbackLabel = [[UILabel alloc] init];
    self.callbackLabel.text = @"还没有收到插件回调";
    self.callbackLabel.font = [UIFont systemFontOfSize:14];
    self.callbackLabel.textColor = [UIColor systemBlueColor];
    self.callbackLabel.textAlignment = NSTextAlignmentCenter;
    self.callbackLabel.numberOfLines = 0;
    self.callbackLabel.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    [button setTitle:@"打开插件页面" forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    button.backgroundColor = [UIColor systemBlueColor];
    [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    button.layer.cornerRadius = 22;
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button addTarget:self action:@selector(openPlugin) forControlEvents:UIControlEventTouchUpInside];

    [self.view addSubview:title];
    [self.view addSubview:subtitle];
    [self.view addSubview:self.callbackLabel];
    [self.view addSubview:button];

    [NSLayoutConstraint activateConstraints:@[
        [title.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [title.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor constant:-64],
        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:12],
        [subtitle.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.callbackLabel.topAnchor constraintEqualToAnchor:subtitle.bottomAnchor constant:16],
        [self.callbackLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:24],
        [self.callbackLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-24],
        [button.topAnchor constraintEqualToAnchor:self.callbackLabel.bottomAnchor constant:32],
        [button.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [button.widthAnchor constraintEqualToConstant:220],
        [button.heightAnchor constraintEqualToConstant:44]
    ]];
}

- (void)openPlugin {
    PluginViewController *page = [[PluginViewController alloc] initWithInstanceName:Demo4PluginInstanceName()];
    page.title = @"插件页面";
    page.callbackDelegate = self;

    WantParams *wantParams = [[WantParams alloc] init];
    [wantParams addValue:@"shellMessage" value:Demo4ShellCallMessage];
    page.params = [wantParams toWantParamsString];

    [self.navigationController pushViewController:page animated:YES];
}

- (void)pluginViewControllerDidReceiveCallback:(NSString *)reply {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.callbackLabel.text = [NSString stringWithFormat:@"插件回调：%@", reply];
    });
}

@end
