/* Native macOS About panel. Original game and recompilation credits are retained. */
#import <Cocoa/Cocoa.h>
#include <math.h>
#include <stdio.h>

static NSWindow *aboutWindow;
static NSColor *rgb(CGFloat r, CGFloat g, CGFloat b) {
    return [NSColor colorWithSRGBRed:r green:g blue:b alpha:1];
}
@interface DPAboutBackdrop : NSView
@end
@implementation DPAboutBackdrop
- (void)drawRect:(NSRect)dirty {
    NSRect b=self.bounds;
    NSGradient *g=[[NSGradient alloc] initWithStartingColor:rgb(.045,.065,.115)
                                              endingColor:rgb(.13,.065,.17)];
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
        [path setLineWidth:.85]; [path stroke];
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
        aboutWindow.contentView=v;
        NSImageView *icon=[[[NSImageView alloc] initWithFrame:NSMakeRect(249,370,122,122)] autorelease];
        icon.image=NSApp.applicationIconImage; icon.imageScaling=NSImageScaleProportionallyUpOrDown;
        [v addSubview:icon];
        NSColor *white=rgb(.97,.98,1), *muted=rgb(.77,.81,.91), *mint=rgb(.22,.89,.80);
        label(v,@"DONPACHI",266,43,NSFontWeightHeavy,white,NO);
        NSString *version=[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"0.19.2";
        NSString *build=[[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleVersion"] ?: @"development";
        label(v,[NSString stringWithFormat:@"v%@  |  Build %@",version,build],238,16,NSFontWeightMedium,mint,YES);
        label(v,@"APPLE SILICON  /  ARM64  /  METAL",218,12,NSFontWeightSemibold,muted,YES);
        label(v,@"Original arcade game: CAVE / Atlus © 1995",165,16,NSFontWeightMedium,muted,NO);
        label(v,@"Original recompilation: CapsLock4284",136,16,NSFontWeightMedium,muted,NO);
        label(v,@"macOS port by RickDangerous",100,21,NSFontWeightBold,white,NO);
        about_link(v,@"GitHub / macOS ARM64 ↗",180,48,260,@selector(github:));
        [aboutWindow center];
    }
    [aboutWindow makeKeyAndOrderFront:nil];
    fprintf(stderr,"macOS About panel: visible=%d\n",aboutWindow.visible);
}
@end

void donpachi_macos_about_install(void) {
    if (!controller) controller=[[DPAboutController alloc] init];
    NSMenu *menu=[NSApp.mainMenu itemAtIndex:0].submenu;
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
    fprintf(stderr,"macOS About menu installed\n");
}
void donpachi_macos_about_show(void) {
    if (!controller) controller=[[DPAboutController alloc] init];
    [controller show:nil];
}
