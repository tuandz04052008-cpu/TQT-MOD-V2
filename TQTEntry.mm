#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "TQTMenu.h"

static const char TQTMenuAssociationKey = 0;

extern "C" __attribute__((visibility("default")))
void TQTInstallMenu(UIWindow *window) {
    if (!window) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        id existing = objc_getAssociatedObject(window, &TQTMenuAssociationKey);
        if (existing) return;

        TQTMenu *menu = [[TQTMenu alloc] initWithFrame:window.bounds];
        menu.autoresizingMask = UIViewAutoresizingFlexibleWidth |
                                UIViewAutoresizingFlexibleHeight;
        [window addSubview:menu];

        objc_setAssociatedObject(window, &TQTMenuAssociationKey,
                                 menu, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    });
}
