#if defined(__APPLE__) && defined(__OBJC__)
#import "AppDelegate.h"
#import "BO1ViewController.h"
#include "bo1_engine.h"
#include "bo1_metal_pipeline.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    BO1ViewController *rootVC = [[BO1ViewController alloc] init];
    self.window.rootViewController = rootVC;
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application {
    BO1_Engine_Pause();
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    BO1_Engine_Resume();
}

- (void)applicationWillTerminate:(UIApplication *)application {
    MetalRenderer_Shutdown();
    BO1_Engine_Shutdown();
}

@end
#endif
