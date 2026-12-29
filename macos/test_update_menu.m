#import <Cocoa/Cocoa.h>
#ifdef DONPACHI_WITH_SPARKLE
#import <Sparkle/Sparkle.h>
#endif
#include <assert.h>

void donpachi_macos_about_install(void);

static NSMenu *install(void) {
    NSMenu *bar = [[[NSMenu alloc] init] autorelease];
    NSMenuItem *app = [bar addItemWithTitle:@"MenuCheck" action:NULL keyEquivalent:@""];
    NSMenu *menu = app.submenu = [[[NSMenu alloc] init] autorelease];
    NSApp.mainMenu = bar;
    donpachi_macos_about_install();
    donpachi_macos_about_install();
    return menu;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        NSString *identifier = NSBundle.mainBundle.bundleIdentifier;
        assert([identifier hasPrefix:@"org.example.donpachi-check-"]);
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyProhibited];
        NSApp.mainMenu = [[[NSMenu alloc] init] autorelease];
        donpachi_macos_about_install();
        NSMenu *menu = install();
        assert([menu itemWithTitle:@"About DonPachi"]);
#ifdef DONPACHI_WITH_SPARKLE
        if ([NSBundle.mainBundle objectForInfoDictionaryKey:@"SUFeedURL"]) {
            assert(menu.numberOfItems == 5);
            SPUStandardUpdaterController *controller = [menu itemWithTitle:@"Check for Updates…"].target;
            assert(controller && !controller.updater.automaticallyChecksForUpdates);
            menu = install();
            assert(menu.numberOfItems == 5);
            assert([menu itemWithTitle:@"Check for Updates…"].target == controller);
            NSMenuItem *beta = [menu itemWithTitle:@"Include Beta Updates"];
            NSMenuItem *automatic = [menu itemWithTitle:@"Automatically Check for Updates"];
            id<SPUUpdaterDelegate, NSMenuItemValidation> target = beta.target;
            assert(target && automatic.target == target);
            BOOL returning = argc > 1;
            NSSet *stable = [NSSet set], *preview = [NSSet setWithObject:@"beta"];
            assert([[target allowedChannelsForUpdater:controller.updater] isEqual:returning ? preview : stable]);
            assert([target validateMenuItem:beta] && beta.state == (returning ? NSControlStateValueOn : NSControlStateValueOff));
            assert([NSApp sendAction:beta.action to:target from:beta]);
            assert([[target allowedChannelsForUpdater:controller.updater] isEqual:returning ? stable : preview]);
            // Revert before the updater's delayed schedule reset. No run loop or network.
            assert([NSApp sendAction:automatic.action to:target from:automatic]);
            assert([target validateMenuItem:automatic] && automatic.state == NSControlStateValueOn);
            assert([NSApp sendAction:automatic.action to:target from:automatic]);
            assert(!controller.updater.automaticallyChecksForUpdates);
            NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
            if (returning) [defaults removePersistentDomainForName:identifier];
            [defaults synchronize];
            puts(returning ? "PASS restored beta, opted out" : "PASS manual stable default, opted in");
            return 0;
        }
#endif
        assert(menu.numberOfItems == 2);
        assert(![menu itemWithTitle:@"Check for Updates…"]);
        puts("PASS no updater");
    }
}
