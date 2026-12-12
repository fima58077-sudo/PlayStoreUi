#import <UIKit/UIKit.h>

// ---- Палитра Google Play (тёмная, Material 3) ----
#define C(r,g,b) [UIColor colorWithRed:(r)/255.0 green:(g)/255.0 blue:(b)/255.0 alpha:1]
#define GP_BG        C(19,19,20)     // фон #131314
#define GP_SURFACE   C(30,31,32)     // карточки/поиск #1E1F20
#define GP_CHIP      C(40,42,44)     // чипы, рейтинги
#define GP_PILL      C(0,74,119)     // «пилюля» активной вкладки #004A77
#define GP_ACCENT    C(194,231,255)  // иконка/текст активной вкладки #C2E7FF
#define GP_TEXT      C(227,227,227)  // основной текст
#define GP_MUTED     C(196,199,197)  // неактивные иконки/подписи
#define GP_INSTALL   C(1,135,95)     // кнопка «Установить»
#define GP_LINK      C(168,199,250)  // ссылки/акценты #A8C7FA

static UIImage *gpPill(void) {
    CGSize s = CGSizeMake(64, 32);
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:s];
    UIImage *img = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [GP_PILL setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0,0,64,32) cornerRadius:16] fill];
    }];
    return [img resizableImageWithCapInsets:UIEdgeInsetsMake(16,16,16,16) resizingMode:UIImageResizingModeStretch];
}

static void gpStyleBars(void) {
    UITabBarAppearance *tab = [UITabBarAppearance new];
    [tab configureWithOpaqueBackground];
    tab.backgroundColor = C(24,25,26);
    tab.shadowColor = nil;
    tab.selectionIndicatorImage = gpPill();
    for (UITabBarItemAppearance *a in @[tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance]) {
        a.selected.iconColor = GP_ACCENT;
        a.selected.titleTextAttributes = @{NSForegroundColorAttributeName: GP_ACCENT,
                                           NSFontAttributeName: [UIFont systemFontOfSize:11 weight:UIFontWeightMedium]};
        a.normal.iconColor = GP_MUTED;
        a.normal.titleTextAttributes = @{NSForegroundColorAttributeName: GP_MUTED,
                                         NSFontAttributeName: [UIFont systemFontOfSize:11 weight:UIFontWeightMedium]};
    }
    [UITabBar appearance].standardAppearance = tab;
    [UITabBar appearance].scrollEdgeAppearance = tab;

    UINavigationBarAppearance *nav = [UINavigationBarAppearance new];
    [nav configureWithOpaqueBackground];
    nav.backgroundColor = GP_BG;
    nav.shadowColor = nil;
    nav.titleTextAttributes = @{NSForegroundColorAttributeName: GP_TEXT};
    nav.largeTitleTextAttributes = @{NSForegroundColorAttributeName: GP_TEXT};
    [UINavigationBar appearance].standardAppearance = nav;
    [UINavigationBar appearance].scrollEdgeAppearance = nav;
}

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.backgroundColor = GP_BG;
    self.tintColor = GP_LINK;
    gpStyleBars();
}
%end

// Названия и иконки вкладок как в Play (по порядку: Today, Games, Apps, Arcade, Search)
%hook UITabBarController
- (void)viewDidLayoutSubviews {
    %orig;
    NSArray *titles = @[@"Для вас", @"Игры", @"Приложения", @"Premium", @"Поиск"];
    NSArray *icons  = @[@"person", @"gamecontroller", @"square.grid.2x2", @"book", @"magnifyingglass"];
    NSArray<UITabBarItem *> *items = self.tabBar.items;
    if (items.count != 5) return;
    for (NSUInteger i = 0; i < 5; i++) {
        items[i].title = titles[i];
        items[i].image = [UIImage systemImageNamed:icons[i]];
        items[i].selectedImage = [UIImage systemImageNamed:[icons[i] isEqualToString:@"person"] ? @"person.fill" : icons[i]];
    }
    self.view.backgroundColor = GP_BG;
}
%end

// Кнопки «Загрузить / Get» -> зелёная «Установить»
%hook UIButton
- (void)layoutSubviews {
    %orig;
    NSString *cls = NSStringFromClass([self class]);
    if ([cls containsString:@"Offer"]) {
        self.backgroundColor = GP_INSTALL;
        self.layer.cornerRadius = self.bounds.size.height / 2;
        self.clipsToBounds = YES;
        self.tintColor = UIColor.whiteColor;
        [self setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    }
}
%end

// Иконки приложений: скруглённый квадрат (~22%) как в Play
%hook UIImageView
- (void)layoutSubviews {
    %orig;
    NSString *cls = NSStringFromClass([self class]);
    if ([cls containsString:@"Artwork"] || [cls containsString:@"Icon"]) {
        self.layer.cornerRadius = self.bounds.size.width * 0.22;
        self.layer.cornerCurve = kCACornerCurveCircular;
        self.clipsToBounds = YES;
    }
}
%end

// Строка поиска-«пилюля»
%hook UISearchBar
- (void)layoutSubviews {
    %orig;
    UITextField *tf = self.searchTextField;
    tf.backgroundColor = GP_SURFACE;
    tf.layer.cornerRadius = tf.bounds.size.height / 2;
    tf.clipsToBounds = YES;
    tf.textColor = GP_TEXT;
}
%end
