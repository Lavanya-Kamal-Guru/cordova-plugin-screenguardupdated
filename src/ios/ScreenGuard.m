#import "ScreenGuard.h"
#import <UIKit/UIKit.h>

@implementation ScreenGuard {
    BOOL _enabled;
    UIView *_cover;
    NSString *_listenerId;
}

- (void)pluginInitialize {
    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(appWillResign) name:UIApplicationWillResignActiveNotification object:nil];
    [nc addObserver:self selector:@selector(appDidBecomeActive) name:UIApplicationDidBecomeActiveNotification object:nil];
    [nc addObserver:self selector:@selector(captureChanged) name:UIScreenCapturedDidChangeNotification object:nil];
    [nc addObserver:self selector:@selector(screenshotTaken) name:UIApplicationUserDidTakeScreenshotNotification object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - JS actions

- (void)enable:(CDVInvokedUrlCommand *)command {
    _enabled = YES;
    [self captureChanged]; // cover immediately if already recording
    [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK] callbackId:command.callbackId];
}

- (void)disable:(CDVInvokedUrlCommand *)command {
    _enabled = NO;
    [self hideCover];
    [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK] callbackId:command.callbackId];
}

- (void)isEnabled:(CDVInvokedUrlCommand *)command {
    [self.commandDelegate sendPluginResult:[CDVPluginResult resultWithStatus:CDVCommandStatus_OK messageAsBool:_enabled] callbackId:command.callbackId];
}

- (void)listen:(CDVInvokedUrlCommand *)command {
    _listenerId = command.callbackId;
    CDVPluginResult *r = [CDVPluginResult resultWithStatus:CDVCommandStatus_NO_RESULT];
    [r setKeepCallbackAsBool:YES];
    [self.commandDelegate sendPluginResult:r callbackId:command.callbackId];
}

#pragma mark - Notifications

- (void)appWillResign {
    // Hides content in the app switcher
    if (_enabled) [self showCoverBlur:YES];
}

- (void)appDidBecomeActive {
    if (!_enabled) return;
    if ([UIScreen mainScreen].isCaptured) return; // keep cover while recording
    [self hideCover];
}

- (void)captureChanged {
    if (!_enabled) return;
    BOOL recording = [UIScreen mainScreen].isCaptured;
    if (recording) [self showCoverBlur:NO]; else [self hideCover];
    [self emit:@{@"type": @"recording", @"active": @(recording)}];
}

- (void)screenshotTaken {
    // iOS cannot block screenshots; we can only notify so the app can react (log, warn, wipe).
    if (_enabled) [self emit:@{@"type": @"screenshot"}];
}

#pragma mark - Helpers

- (void)showCoverBlur:(BOOL)blur {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_cover) return;
        UIWindow *w = self.webView.window;
        if (!w) return;
        UIView *v;
        if (blur) {
            v = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleRegular]];
        } else {
            v = [[UIView alloc] init];
            v.backgroundColor = [UIColor blackColor];
        }
        v.frame = w.bounds;
        v.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [w addSubview:v];
        self->_cover = v;
    });
}

- (void)hideCover {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->_cover removeFromSuperview];
        self->_cover = nil;
    });
}

- (void)emit:(NSDictionary *)payload {
    if (!_listenerId) return;
    CDVPluginResult *r = [CDVPluginResult resultWithStatus:CDVCommandStatus_OK messageAsDictionary:payload];
    [r setKeepCallbackAsBool:YES];
    [self.commandDelegate sendPluginResult:r callbackId:_listenerId];
}

@end
