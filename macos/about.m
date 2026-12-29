/* Native macOS About panel. Original game and recompilation credits are retained. */
#import <Cocoa/Cocoa.h>
#ifdef DONPACHI_WITH_SPARKLE
#import <Sparkle/Sparkle.h>
static SPUStandardUpdaterController *updater;
static NSString *const DPBetaKey = @"DonPachiIncludeBetaUpdates";

@interface DPUpdatePreferences : NSObject <SPUUpdaterDelegate, NSMenuItemValidation>
@end
// Sparkle holds a weak delegate. Keep it alive if SDL replaces its menus.
static DPUpdatePreferences *updatePreferences;
@implementation DPUpdatePreferences
- (NSSet<NSString *> *)allowedChannelsForUpdater:(SPUUpdater *)sender {
    return [NSUserDefaults.standardUserDefaults boolForKey:DPBetaKey]
        ? [NSSet setWithObject:@"beta"] : [NSSet set];
}
- (void)toggleBeta:(NSMenuItem *)item {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults setBool:![defaults boolForKey:DPBetaKey] forKey:DPBetaKey];
    if (updater.updater.automaticallyChecksForUpdates)
        [updater.updater resetUpdateCycleAfterShortDelay];
}
- (void)toggleAutomatic:(NSMenuItem *)item {
    SPUUpdater *engine = updater.updater;
    engine.automaticallyChecksForUpdates = !engine.automaticallyChecksForUpdates;
}
- (BOOL)validateMenuItem:(NSMenuItem *)item {
    if (item.action == @selector(toggleBeta:)) {
        item.state = [NSUserDefaults.standardUserDefaults boolForKey:DPBetaKey]
            ? NSControlStateValueOn : NSControlStateValueOff;
    } else if (item.action == @selector(toggleAutomatic:)) {
        item.state = updater.updater.automaticallyChecksForUpdates
            ? NSControlStateValueOn : NSControlStateValueOff;
    }
    return !updater.updater.sessionInProgress;
}
@end
#endif
#include <math.h>
#include <stdio.h>

static NSWindow *aboutWindow;
static BOOL neonEgg = NO;
static NSView *aboutBackdrop;

@interface DPNeonScroller : NSView
@property(nonatomic, readonly) CGFloat scrollOffset;
- (void)restart;
- (void)advance;
@end
static DPNeonScroller *eggScroller;
static NSColor *rgb(CGFloat r, CGFloat g, CGFloat b) {
    return [NSColor colorWithSRGBRed:r green:g blue:b alpha:1];
}
@implementation DPNeonScroller {
    NSTimeInterval _started;
    CGFloat _scrollOffset;
}
- (CGFloat)scrollOffset { return _scrollOffset; }
- (void)restart {
    _started = [NSProcessInfo processInfo].systemUptime;
    _scrollOffset = 0;
    [self setNeedsDisplay:YES];
}
- (void)advance {
    _scrollOffset=([NSProcessInfo processInfo].systemUptime-_started)*96.0;
    [self setNeedsDisplay:YES];
}
- (void)drawRect:(NSRect)dirty {
    NSRect b=self.bounds;
    [NSGraphicsContext saveGraphicsState];
    NSRectClip(b);
    [rgb(.035,.035,.075) setFill];
    NSRectFill(b);
    NSBezierPath *border=[NSBezierPath bezierPath];
    [border moveToPoint:NSMakePoint(0,b.size.height-.5)];
    [border lineToPoint:NSMakePoint(b.size.width,b.size.height-.5)];
    [rgb(.45,.17,.57) setStroke];
    [border setLineWidth:1]; [border stroke];
    NSString *message=@"RICKDANGEROUS     ///     ARCADE FOREVER     ///     APPLE SILICON     ///     ";
    NSFont *font=[NSFont monospacedSystemFontOfSize:20 weight:NSFontWeightHeavy];
    NSShadow *glow=[[[NSShadow alloc] init] autorelease];
    glow.shadowColor=rgb(.86,.14,.71); glow.shadowBlurRadius=4; glow.shadowOffset=NSZeroSize;
    NSDictionary *attrs=@{NSFontAttributeName:font, NSForegroundColorAttributeName:rgb(.99,.53,.88), NSShadowAttributeName:glow};
    NSAttributedString *line=[[[NSAttributedString alloc] initWithString:message attributes:attrs] autorelease];
    CGFloat width=ceil(line.size.width);
    CGFloat nameWidth=[@"RICKDANGEROUS" sizeWithAttributes:@{NSFontAttributeName:font}].width;
    CGFloat start=(b.size.width-nameWidth)*.5;
    CGFloat phase=fmod(_scrollOffset-start,width);
    if(phase<0)phase+=width;
    for(CGFloat x=-phase;x<b.size.width;x+=width)
        [line drawAtPoint:NSMakePoint(x,floor((b.size.height-line.size.height)/2))];
    [NSGraphicsContext restoreGraphicsState];
}
@end

static void toggleEgg(void) {
    neonEgg = !neonEgg;
    if(neonEgg) [eggScroller restart];
    eggScroller.hidden = !neonEgg;
    [aboutBackdrop setNeedsDisplay:YES];
    fprintf(stderr, "macOS About Easter Egg: %s\n", neonEgg ? "on" : "off");
}

@interface DPAboutLogo : NSImageView
@end
@implementation DPAboutLogo
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
- (void)mouseDown:(NSEvent *)event {
    if (event.clickCount == 2) toggleEgg();
}
@end

@interface DPAboutTitle : NSTextField
@end
@implementation DPAboutTitle
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
- (void)mouseDown:(NSEvent *)event {
    if (event.clickCount == 2) toggleEgg();
}
@end

@interface DPAboutBackdrop : NSView
@end
@implementation DPAboutBackdrop
- (void)drawRect:(NSRect)dirty {
    NSRect b=self.bounds;
    NSGradient *g=[[NSGradient alloc] initWithStartingColor:rgb(.045,.065,.115)
                                              endingColor:neonEgg ? rgb(.22,.025,.32) : rgb(.13,.065,.17)];
    [g drawInRect:b angle:90];
    [g release];
    // Subtle star field, scanlines and a wave inspired by arcade vector displays.
    for (int i=0;i<72;i++) {
        CGFloat x=(i*137+23)%((int)b.size.width);
        CGFloat y=310+(i*83+11)%((int)b.size.height-310);
        [[NSColor colorWithSRGBRed:.65 green:.78 blue:1 alpha:.12+(i%3)*.035] setFill];
        NSRectFill(NSMakeRect(x,y,1+(i%5==0),1+(i%5==0)));
    }
    for (int i=0;i<10;i++) {
        NSBezierPath *path=[NSBezierPath bezierPath];
        CGFloat off=i*4;
        for(int x=28;x<(int)b.size.width-27;x+=3) {
            double t=(x-b.size.width/2)/95.;
            double envelope=exp(-pow(t-1.10,2)*.7)+exp(-pow(t+1.10,2)*.7);
            double y=317+off+(12+i*2.7)*envelope*(.7+.3*sin(t*3.1+i*.36));
            if(x==28) [path moveToPoint:NSMakePoint(x,y)]; else [path lineToPoint:NSMakePoint(x,y)];
        }
        [[NSColor colorWithSRGBRed:.32+.045*i green:.83-.06*i blue:.98 alpha:.52] setStroke];
        [path setLineWidth:neonEgg ? 1.8 : .85]; [path stroke];
    }
    NSArray *colors=@[rgb(1,.23,.42),rgb(1,.57,.23),rgb(1,.88,.29),rgb(.13,.86,.75),rgb(.22,.74,.96)];
    for(int i=0;i<5;i++){
        NSBezierPath *p=[NSBezierPath bezierPath];
        CGFloat x=b.size.width/2-89+i*36;
        [p moveToPoint:NSMakePoint(x,202)]; [p lineToPoint:NSMakePoint(x+31,202)];
        [p lineToPoint:NSMakePoint(x+38,209)]; [p lineToPoint:NSMakePoint(x+7,209)]; [p closePath];
        [colors[i] setFill]; [p fill];
    }
}
@end

@interface DPAboutController : NSObject
- (void)show:(id)sender;
- (void)github:(id)sender;
@end
static DPAboutController *controller;
static void label(NSView *view, NSString *text, CGFloat y, CGFloat size, NSFontWeight weight, NSColor *color, BOOL mono) {
    NSTextField *f=[NSTextField labelWithString:text];
    f.frame=NSMakeRect(18,y,view.bounds.size.width-36,size+8);
    f.alignment=NSTextAlignmentCenter;
    f.font=mono?[NSFont monospacedSystemFontOfSize:size weight:weight]:[NSFont systemFontOfSize:size weight:weight];
    f.textColor=color; f.maximumNumberOfLines=1;
    [view addSubview:f];
}
static void about_link(NSView *v, NSString *title, CGFloat x, CGFloat y, CGFloat w, SEL action) {
    NSButton *btn=[NSButton buttonWithTitle:title target:controller action:action];
    btn.frame=NSMakeRect(x,y,w,28); btn.bordered=NO;
    NSMutableAttributedString *s=[[[NSMutableAttributedString alloc] initWithString:title attributes:
       @{NSForegroundColorAttributeName:rgb(.24,.89,.83),NSFontAttributeName:[NSFont systemFontOfSize:14 weight:NSFontWeightSemibold]}] autorelease];
    btn.attributedTitle=s; [v addSubview:btn];
}
@implementation DPAboutController
- (void)github:(id)sender {
    [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:@"https://github.com/RetroShopPT/DonPachi-Recomp/tree/macos-arm64"]];
}
- (void)show:(id)sender {
    if (!aboutWindow) {
        aboutWindow=[[NSPanel alloc] initWithContentRect:NSMakeRect(0,0,620,510)
                       styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable
                       backing:NSBackingStoreBuffered defer:NO];
        aboutWindow.title=@"About DonPachi";
        aboutWindow.releasedWhenClosed=NO;
        DPAboutBackdrop *v=[[[DPAboutBackdrop alloc] initWithFrame:NSMakeRect(0,0,620,510)] autorelease];
        aboutWindow.contentView=v; aboutBackdrop=v;
        DPAboutLogo *icon=[[[DPAboutLogo alloc] initWithFrame:NSMakeRect(249,370,122,122)] autorelease];
        icon.image=NSApp.applicationIconImage; icon.imageScaling=NSImageScaleProportionallyUpOrDown;
        [v addSubview:icon];
        icon.toolTip=@"DonPachi";
        NSColor *white=rgb(.97,.98,1), *muted=rgb(.77,.81,.91), *mint=rgb(.22,.89,.80);
        DPAboutTitle *title=[[[DPAboutTitle alloc] initWithFrame:NSMakeRect(18,266,584,51)] autorelease];
        title.stringValue=@"DONPACHI"; title.editable=NO; title.selectable=NO;
        title.bordered=NO; title.drawsBackground=NO; title.alignment=NSTextAlignmentCenter;
        title.font=[NSFont systemFontOfSize:43 weight:NSFontWeightHeavy]; title.textColor=white;
        [v addSubview:title];
        NSString *version=[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"0.19.2";
        NSString *build=[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleVersion"] ?: @"development";
        label(v,[NSString stringWithFormat:@"v%@  |  Build %@",version,build],238,16,NSFontWeightMedium,mint,YES);
        label(v,@"APPLE SILICON  /  ARM64  /  METAL",218,12,NSFontWeightSemibold,muted,YES);
        label(v,@"Original arcade game: CAVE / Atlus © 1995",165,16,NSFontWeightMedium,muted,NO);
        label(v,@"Original recompilation: CapsLock4284",136,16,NSFontWeightMedium,muted,NO);
        label(v,@"macOS port by RickDangerous",100,21,NSFontWeightBold,white,NO);
        about_link(v,@"GitHub / macOS ARM64 ↗",180,48,260,@selector(github:));
        eggScroller=[[[DPNeonScroller alloc] initWithFrame:NSMakeRect(18,8,584,35)] autorelease];
        eggScroller.hidden=YES;
        [v addSubview:eggScroller];
        [aboutWindow center];
    }
    [aboutWindow makeKeyAndOrderFront:nil];
    fprintf(stderr,"macOS About panel: visible=%d\n",aboutWindow.visible);
}
@end

void donpachi_macos_about_install(void) {
    if (!controller) controller=[[DPAboutController alloc] init];
    NSMenu *menu=NSApp.mainMenu.itemArray.firstObject.submenu;
    if (!menu) return;
    NSMenuItem *about=nil;
    for(NSMenuItem *item in menu.itemArray) {
        if(item.action==@selector(orderFrontStandardAboutPanel:) ||
           [item.title hasPrefix:@"About "]) { about=item; break; }
    }
    if (!about) {
        about=[[[NSMenuItem alloc] initWithTitle:@"About DonPachi" action:@selector(show:) keyEquivalent:@""] autorelease];
        [menu insertItem:about atIndex:0];
        [menu insertItem:[NSMenuItem separatorItem] atIndex:1];
    }
    about.title=@"About DonPachi"; about.target=controller; about.action=@selector(show:);
#ifdef DONPACHI_WITH_SPARKLE
    // Raw development binaries have no appcast. Keep the controller for the
    // lifetime of the SDL application, including menu reconstruction.
    if ([NSBundle.mainBundle objectForInfoDictionaryKey:@"SUFeedURL"] &&
        [NSBundle.mainBundle objectForInfoDictionaryKey:@"SUPublicEDKey"]) {
        if (!updatePreferences) updatePreferences = [DPUpdatePreferences new];
        if (!updater)
            updater = [[SPUStandardUpdaterController alloc] initWithStartingUpdater:YES
                                       updaterDelegate:updatePreferences userDriverDelegate:nil];
        if (updater && [menu indexOfItemWithTarget:updater andAction:@selector(checkForUpdates:)] < 0) {
            NSMenuItem *check = [menu insertItemWithTitle:@"Check for Updates…"
                action:@selector(checkForUpdates:) keyEquivalent:@"" atIndex:[menu indexOfItem:about]+1];
            check.target = updater;
            NSInteger next = [menu indexOfItem:check]+1;
            [menu insertItemWithTitle:@"Automatically Check for Updates"
                action:@selector(toggleAutomatic:) keyEquivalent:@"" atIndex:next++].target = updatePreferences;
            [menu insertItemWithTitle:@"Include Beta Updates"
                action:@selector(toggleBeta:) keyEquivalent:@"" atIndex:next].target = updatePreferences;
        }
    }
#endif
    fprintf(stderr,"macOS About menu installed\n");
}
void donpachi_macos_about_show(void) {
    if (!controller) controller=[[DPAboutController alloc] init];
    [controller show:nil];
}

/* SDL owns the event loop. Repaint only while the hidden scroller is visible. */
void donpachi_macos_about_tick(void) {
    if(neonEgg && aboutWindow.visible && !eggScroller.hidden) {
        @autoreleasepool {
            [eggScroller advance];
            [aboutWindow displayIfNeeded];
        }
    }
}

static void test_double_click(NSView *view) {
    NSPoint location=[view convertPoint:NSMakePoint(NSMidX(view.bounds),NSMidY(view.bounds)) toView:nil];
    NSView *target=[aboutWindow.contentView hitTest:[aboutWindow.contentView convertPoint:location fromView:nil]];
    fprintf(stderr,"About click hit-test: %s\n", [NSStringFromClass(target.class) UTF8String]);
    if(target != view) return;
    NSEvent *event=[NSEvent mouseEventWithType:NSEventTypeLeftMouseDown
        location:location modifierFlags:0 timestamp:[NSProcessInfo processInfo].systemUptime
        windowNumber:aboutWindow.windowNumber context:nil eventNumber:0 clickCount:2 pressure:1.0];
    [aboutWindow sendEvent:event];
}

/* Render the same view into a bitmap so the test measures pixels, not just a timer. */
static NSData *scroller_bitmap(void) {
    NSRect bounds=eggScroller.bounds;
    NSBitmapImageRep *bitmap=[[[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL
        pixelsWide:(NSInteger)bounds.size.width pixelsHigh:(NSInteger)bounds.size.height
        bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
        colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0] autorelease];
    [NSGraphicsContext saveGraphicsState];
    [NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:bitmap]];
    [eggScroller drawRect:bounds];
    [NSGraphicsContext restoreGraphicsState];
    return [NSData dataWithBytes:bitmap.bitmapData length:bitmap.bytesPerRow*bitmap.pixelsHigh];
}

void donpachi_macos_about_test_egg(void) {
    NSView *logo=nil;
    for(NSView *view in aboutWindow.contentView.subviews)
        if([view isKindOfClass:[DPAboutLogo class]]) {logo=view; break;}
    if(!logo) {fprintf(stderr,"About logo test: FAIL\n"); return;}
    test_double_click(logo);
    fprintf(stderr,"About double-click test: %s\n",neonEgg && !eggScroller.hidden?"PASS":"FAIL");
    donpachi_macos_about_tick();
    CGFloat before=eggScroller.scrollOffset;
    NSData *imageBefore=scroller_bitmap();
    [NSThread sleepForTimeInterval:.20];
    donpachi_macos_about_tick();
    CGFloat after=eggScroller.scrollOffset;
    NSData *imageAfter=scroller_bitmap();
    BOOL changed=![imageBefore isEqualToData:imageAfter];
    fprintf(stderr,"About animated scroller: %.2f -> %.2f (%s)\n",before,after,after>before+10 && changed?"PASS":"FAIL");
    fprintf(stderr,"About scroller bitmap changed: %s\n",changed?"PASS":"FAIL");
    test_double_click(logo);
    fprintf(stderr,"About double-click reset: %s\n",!neonEgg && eggScroller.hidden?"PASS":"FAIL");
}
