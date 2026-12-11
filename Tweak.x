#import <UIKit/UIKit.h>

#define GP_GREEN  [UIColor colorWithRed:1/255.0 green:135/255.0 blue:95/255.0 alpha:1]
#define GP_BG     [UIColor whiteColor]
#define GP_GRAY   [UIColor colorWithRed:95/255.0 green:99/255.0 blue:104/255.0 alpha:1]

static void gpStyleBars(void) {
    UITabBarAppearance *tab = [UITabBarAppearance new];
    [tab configureWithOpaqueBackground];
    tab.backgroundColor = GP_BG;
    for (UITabBarItemAppearance *a in @[tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance]) {
        a.selected.iconColor = GP_GREEN;
        a.selected.titleTextAttributes = @{NSForegroundColorAttributeName: GP_GREEN};
        a.normal.iconColor = GP_GRAY;
        a.normal.titleTextAttributes = @{NSForegroundColorAttributeName: GP_GRAY};
    }
    [UITabBar appearance].standardAppearance = tab;
    [UITabBar appearance].scrollEdgeAppearance = tab;

    UINavigationBarAppearance *nav = [UINavigationBarAppearance new];
    [nav configureWithOpaqueBackground];
    nav.backgroundColor = GP_BG;
    nav.shadowColor = [UIColor colorWithWhite:0.9 alpha:1];
    [UINavigationBar appearance].standardAppearance = nav;
    [UINavigationBar appearance].scrollEdgeAppearance = nav;
}

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
    self.tintColor = GP_GREEN;
    gpStyleBars();
}
%end

// Кнопки "Get / Загрузить / Open" -> зелёные «Install» как в Play
%hook UIButton
- (void)layoutSubviews {
    %orig;
    NSString *cls = NSStringFromClass([self class]);
    if ([cls containsString:@"Offer"] || [cls containsString:@"Get"]) {
        self.backgroundColor = GP_GREEN;
        self.layer.cornerRadius = 8;
        self.clipsToBounds = YES;
        self.tintColor = UIColor.whiteColor;
        [self setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    }
}
%end

// Иконки приложений — скруглённый квадрат вместо суперэллипса iOS
%hook UIImageView
- (void)layoutSubviews {
    %orig;
    NSString *cls = NSStringFromClass([self class]);
    if ([cls containsString:@"Artwork"] || [cls containsString:@"Icon"]) {
        self.layer.cornerRadius = self.bounds.size.width * 0.2;
        self.layer.cornerCurve = kCACornerCurveCircular;
        self.clipsToBounds = YES;
    }
}
%end
