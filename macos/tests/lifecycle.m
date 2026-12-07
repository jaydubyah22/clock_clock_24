#import <ScreenSaver/ScreenSaver.h>

@interface ScreenSaverView (ClockClock24Lifecycle)
- (void)screenSaverWillStop:(NSNotification *)notification;
@end

#define CHECK(condition) do { \
    if (!(condition)) { fprintf(stderr, "FAIL: %s\n", #condition); return 1; } \
} while (0)

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        CHECK(argc == 2);
        [NSApplication sharedApplication];
        NSBundle *bundle = [NSBundle bundleWithPath:[NSString stringWithUTF8String:argv[1]]];
        CHECK([bundle load]);
        Class saverClass = bundle.principalClass;
        NSRect frame = NSMakeRect(0, 0, 640, 480);
        ScreenSaverView *first = [[saverClass alloc] initWithFrame:frame isPreview:NO];
        ScreenSaverView *second = [[saverClass alloc] initWithFrame:frame isPreview:NO];
        ScreenSaverView *preview = [[saverClass alloc] initWithFrame:frame isPreview:YES];
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame
            styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:YES];
        [window.contentView addSubview:first];
        [window.contentView addSubview:second];
        [window.contentView addSubview:preview];
        [first startAnimation];
        [second startAnimation];
        [preview startAnimation];
        CHECK(first.isAnimating && second.isAnimating && preview.isAnimating);

        // Exercise the callback without broadcasting a real system notification.
        NSNotification *stop = [NSNotification notificationWithName:@"com.apple.screensaver.willstop" object:nil];
        [first screenSaverWillStop:stop];
        [preview screenSaverWillStop:stop];
        if (@available(macOS 14.0, *)) {
            CHECK(!first.isAnimating);
        }
        CHECK(second.isAnimating && preview.isAnimating);
        [first startAnimation];
        [first startAnimation];
        CHECK(first.isAnimating);
        [first removeFromSuperview];
        CHECK(!first.isAnimating && second.isAnimating);
        [first animateOneFrame];
        CHECK(!first.isAnimating);

        [second stopAnimation];
        [second stopAnimation];
        [preview stopAnimation];
        CHECK(!second.isAnimating && !preview.isAnimating);
        puts("PASS: start, dismissal, preview isolation, restart, detachment and repeated stop.");
    }
}
