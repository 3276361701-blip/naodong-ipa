#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

@interface SchemeHandler : NSObject <WKURLSchemeHandler>
@end

@implementation SchemeHandler

- (void)webView:(WKWebView *)webView startURLSchemeTask:(id<WKURLSchemeTask>)task {
    NSURL *url = task.request.URL;
    NSString *path = url.path;
    if (path.length == 0 || [path isEqualToString:@"/"]) path = @"/index.html";
    NSString *www = [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:@"www"];
    NSString *rel = [path hasPrefix:@"/"] ? [path substringFromIndex:1] : path;
    NSString *file = [[www stringByAppendingPathComponent:rel] stringByStandardizingPath];
    NSString *base = [www stringByStandardizingPath];

    if (![file hasPrefix:base]) {
        [task didFailWithError:[NSError errorWithDomain:@"app" code:403 userInfo:nil]];
        return;
    }
    NSData *data = [NSData dataWithContentsOfFile:file];
    if (data == nil) {
        [task didFailWithError:[NSError errorWithDomain:@"app" code:404 userInfo:nil]];
        return;
    }
    NSString *ext = [file.pathExtension lowercaseString];
    NSString *mime = @"application/octet-stream";
    if ([ext isEqualToString:@"html"] || [ext isEqualToString:@"htm"]) mime = @"text/html";
    else if ([ext isEqualToString:@"js"] || [ext isEqualToString:@"mjs"]) mime = @"text/javascript";
    else if ([ext isEqualToString:@"css"]) mime = @"text/css";
    else if ([ext isEqualToString:@"json"]) mime = @"application/json";
    else if ([ext isEqualToString:@"png"]) mime = @"image/png";
    else if ([ext isEqualToString:@"jpg"] || [ext isEqualToString:@"jpeg"]) mime = @"image/jpeg";
    else if ([ext isEqualToString:@"svg"]) mime = @"image/svg+xml";

    NSURLResponse *resp = [[NSURLResponse alloc] initWithURL:url
                                                    MIMEType:mime
                                       expectedContentLength:(NSInteger)data.length
                                            textEncodingName:@"utf-8"];
    [task didReceiveResponse:resp];
    [task didReceiveData:data];
    [task didFinish];
}

- (void)webView:(WKWebView *)webView stopURLSchemeTask:(id<WKURLSchemeTask>)task {
}

@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = [UIColor blackColor];

    WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
    cfg.allowsInlineMediaPlayback = YES;
    [cfg setURLSchemeHandler:[[SchemeHandler alloc] init] forURLScheme:@"app"];

    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor = [UIColor blackColor];
    self.window.rootViewController = vc;

    WKWebView *wv = [[WKWebView alloc] initWithFrame:vc.view.bounds configuration:cfg];
    wv.backgroundColor = [UIColor colorWithRed:0.016 green:0.027 blue:0.047 alpha:1.0];
    wv.opaque = NO;
    wv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    wv.scrollView.scrollEnabled = NO;
    wv.scrollView.bounces = NO;
    wv.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [vc.view addSubview:wv];

    [self.window makeKeyAndVisible];

    NSURL *url = [NSURL URLWithString:@"app://local/index.html"];
    [wv loadRequest:[NSURLRequest requestWithURL:url]];
    return YES;
}

@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
