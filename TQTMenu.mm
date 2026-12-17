#import "TQTMenu.h"
#import <QuartzCore/QuartzCore.h>

@interface TQTMenu ()
@property(nonatomic,strong) UIButton *floatingButton;
@property(nonatomic,strong) UIView *panel;
@property(nonatomic,strong) UIStackView *content;
@property(nonatomic,strong) UIScrollView *scroll;
@property(nonatomic,strong) CAGradientLayer *rgbBorder;
@property(nonatomic,assign) NSInteger selectedTab;
@end

@implementation TQTMenu

- (UIColor *)hex:(NSString *)value {
    unsigned int rgb = 0;
    NSScanner *scanner = [NSScanner scannerWithString:value];
    [scanner scanHexInt:&rgb];
    return [UIColor colorWithRed:((rgb >> 16) & 255)/255.0
                           green:((rgb >> 8) & 255)/255.0
                            blue:(rgb & 255)/255.0 alpha:1.0];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth |
                                UIViewAutoresizingFlexibleHeight;
        [self createFloatingButton];
        [self createPanel];
    }
    return self;
}

- (void)createFloatingButton {
    self.floatingButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.floatingButton.frame = CGRectMake(18, 180, 62, 62);
    self.floatingButton.backgroundColor = [self hex:@"171020"];
    self.floatingButton.layer.cornerRadius = 31;
    self.floatingButton.layer.masksToBounds = YES;
    [self.floatingButton setTitle:@"TQT" forState:UIControlStateNormal];
    self.floatingButton.titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [self.floatingButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];

    self.rgbBorder = [CAGradientLayer layer];
    self.rgbBorder.frame = self.floatingButton.bounds;
    self.rgbBorder.cornerRadius = 31;
    self.rgbBorder.borderWidth = 3;
    self.rgbBorder.colors = @[
        (id)UIColor.redColor.CGColor,
        (id)[self hex:@"A020F0"].CGColor,
        (id)UIColor.cyanColor.CGColor,
        (id)UIColor.redColor.CGColor
    ];
    [self.floatingButton.layer addSublayer:self.rgbBorder];

    CABasicAnimation *rotation = [CABasicAnimation animationWithKeyPath:@"transform.rotation"];
    rotation.fromValue = @0;
    rotation.toValue = @(M_PI * 2);
    rotation.duration = 3.0;
    rotation.repeatCount = HUGE_VALF;
    [self.rgbBorder addAnimation:rotation forKey:@"TQTRGBRotation"];

    [self.floatingButton addTarget:self action:@selector(toggleMenu)
                  forControlEvents:UIControlEventTouchUpInside];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]
        initWithTarget:self action:@selector(dragFloatingButton:)];
    pan.cancelsTouchesInView = YES;
    [self.floatingButton addGestureRecognizer:pan];
    [self addSubview:self.floatingButton];
}

- (void)dragFloatingButton:(UIPanGestureRecognizer *)gesture {
    CGPoint delta = [gesture translationInView:self];
    CGPoint center = self.floatingButton.center;
    center.x += delta.x;
    center.y += delta.y;

    CGFloat half = 31.0;
    center.x = MAX(half, MIN(self.bounds.size.width - half, center.x));
    center.y = MAX(half, MIN(self.bounds.size.height - half, center.y));
    self.floatingButton.center = center;
    [gesture setTranslation:CGPointZero inView:self];
}

- (void)createPanel {
    CGFloat width = MIN(340.0, MAX(280.0, self.bounds.size.width - 24.0));
    CGFloat x = (self.bounds.size.width - width) / 2.0;
    self.panel = [[UIView alloc] initWithFrame:CGRectMake(x, 150, width, 390)];
    self.panel.backgroundColor = [self hex:@"100D19"];
    self.panel.layer.cornerRadius = 22;
    self.panel.layer.borderWidth = 1.5;
    self.panel.layer.borderColor = [self hex:@"A020F0"].CGColor;
    self.panel.layer.shadowColor = UIColor.purpleColor.CGColor;
    self.panel.layer.shadowOpacity = 0.4;
    self.panel.layer.shadowRadius = 14;
    self.panel.hidden = YES;
    [self addSubview:self.panel];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, width - 70, 30)];
    title.text = @"TQT MOD";
    title.font = [UIFont boldSystemFontOfSize:24];
    title.textColor = UIColor.whiteColor;
    [self.panel addSubview:title];

    UILabel *subtitle = [[UILabel alloc] initWithFrame:CGRectMake(17, 43, width - 35, 18)];
    subtitle.text = @"DARK NEON • PREMIUM EDITION";
    subtitle.font = [UIFont boldSystemFontOfSize:10];
    subtitle.textColor = [self hex:@"C77DFF"];
    [self.panel addSubview:subtitle];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(width - 45, 10, 35, 35);
    [close setTitle:@"✕" forState:UIControlStateNormal];
    [close setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [close addTarget:self action:@selector(toggleMenu)
    forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:close];

    NSArray *tabs = @[@"HOME", @"VISUAL", @"TOOLS", @"SETTINGS"];
    CGFloat tabWidth = (width - 24.0) / 4.0;
    for (NSInteger i = 0; i < tabs.count; i++) {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.frame = CGRectMake(12 + i * tabWidth, 75, tabWidth, 34);
        [button setTitle:tabs[i] forState:UIControlStateNormal];
        [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        button.titleLabel.font = [UIFont boldSystemFontOfSize:10];
        button.tag = i;
        [button addTarget:self action:@selector(selectTab:)
         forControlEvents:UIControlEventTouchUpInside];
        [self.panel addSubview:button];
    }

    self.scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(12, 116, width - 24, 255)];
    self.scroll.showsVerticalScrollIndicator = NO;
    [self.panel addSubview:self.scroll];

    self.content = [[UIStackView alloc] initWithFrame:CGRectMake(0, 0, width - 24, 255)];
    self.content.axis = UILayoutConstraintAxisVertical;
    self.content.spacing = 13;
    self.content.alignment = UIStackViewAlignmentFill;
    [self.scroll addSubview:self.content];

    UIButton *minimize = [UIButton buttonWithType:UIButtonTypeSystem];
    minimize.frame = CGRectMake(12, 360, width - 24, 24);
    [minimize setTitle:@"MINIMIZE MENU" forState:UIControlStateNormal];
    [minimize setTitleColor:[self hex:@"D28BFF"] forState:UIControlStateNormal];
    [minimize addTarget:self action:@selector(toggleMenu)
       forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:minimize];

    [self selectTabWithIndex:0];
}

- (void)selectTab:(UIButton *)sender {
    [self selectTabWithIndex:sender.tag];
}

- (void)selectTabWithIndex:(NSInteger)index {
    self.selectedTab = index;
    for (UIView *view in self.content.arrangedSubviews) {
        [self.content removeArrangedSubview:view];
        [view removeFromSuperview];
    }

    NSArray *names = @[@"HOME", @"VISUAL", @"TOOLS", @"SETTINGS"];
    UILabel *heading = [[UILabel alloc] init];
    heading.text = [NSString stringWithFormat:@"%@ CONTROL CENTER", names[index]];
    heading.textColor = UIColor.whiteColor;
    heading.font = [UIFont boldSystemFontOfSize:15];
    [self.content addArrangedSubview:heading];

    if (index == 0) {
        [self addSwitch:@"RGB Effects" key:@"rgb_effects" defaultValue:YES];
        [self addSwitch:@"Floating Button" key:@"floating_button" defaultValue:YES];
        [self addSwitch:@"Glow Effects" key:@"glow_effects" defaultValue:YES];
        [self addSwitch:@"Touch Feedback" key:@"touch_feedback" defaultValue:NO];
    } else if (index == 1) {
        [self addSwitch:@"Neon Border" key:@"neon_border" defaultValue:YES];
        [self addSwitch:@"Gradient Background" key:@"gradient_bg" defaultValue:YES];
        [self addSwitch:@"RGB Animation" key:@"rgb_animation" defaultValue:YES];
        [self addSwitch:@"Glass Appearance" key:@"glass_appearance" defaultValue:NO];
        [self addSlider:@"Glow Intensity" key:@"glow_intensity" defaultValue:70];
    } else if (index == 2) {
        [self addAction:@"RESET CONFIGURATION" action:@selector(resetConfig)];
        [self addAction:@"CLOSE MENU" action:@selector(toggleMenu)];
    } else {
        UILabel *info = [[UILabel alloc] init];
        info.text = @"TQT MOD v2.0\nDark Neon RGB Edition\nObjective-C++\niOS Interface Module";
        info.numberOfLines = 0;
        info.textColor = UIColor.whiteColor;
        info.font = [UIFont systemFontOfSize:14];
        [self.content addArrangedSubview:info];
    }

    [self.content setNeedsLayout];
    [self.content layoutIfNeeded];
    CGSize fitting = [self.content systemLayoutSizeFittingSize:UILayoutFittingCompressedSize];
    self.content.frame = CGRectMake(0, 0, self.scroll.bounds.size.width, MAX(255.0, fitting.height));
    self.scroll.contentSize = self.content.bounds.size;
}

- (void)addSwitch:(NSString *)name key:(NSString *)key defaultValue:(BOOL)defaultValue {
    UILabel *label = [[UILabel alloc] init];
    label.text = name;
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:13];

    UISwitch *toggle = [[UISwitch alloc] init];
    toggle.onTintColor = [self hex:@"A020F0"];
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    toggle.on = [defaults objectForKey:key] ? [defaults boolForKey:key] : defaultValue;
    toggle.accessibilityIdentifier = key;
    [toggle addTarget:self action:@selector(switchChanged:)
     forControlEvents:UIControlEventValueChanged];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[label, toggle]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionEqualSpacing;
    row.alignment = UIStackViewAlignmentCenter;
    [self.content addArrangedSubview:row];
}

- (void)switchChanged:(UISwitch *)sender {
    [[NSUserDefaults standardUserDefaults] setBool:sender.on
                                            forKey:sender.accessibilityIdentifier];
}

- (void)addSlider:(NSString *)name key:(NSString *)key defaultValue:(float)value {
    UILabel *label = [[UILabel alloc] init];
    label.text = name;
    label.textColor = UIColor.whiteColor;
    label.font = [UIFont systemFontOfSize:13];

    UISlider *slider = [[UISlider alloc] init];
    slider.minimumValue = 0;
    slider.maximumValue = 100;
    slider.minimumTrackTintColor = [self hex:@"B020FF"];
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    slider.value = [defaults objectForKey:key] ? [defaults floatForKey:key] : value;
    slider.accessibilityIdentifier = key;
    [slider addTarget:self action:@selector(sliderChanged:)
     forControlEvents:UIControlEventValueChanged];

    [self.content addArrangedSubview:label];
    [self.content addArrangedSubview:slider];
}

- (void)sliderChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value
                                            forKey:sender.accessibilityIdentifier];
}

- (void)addAction:(NSString *)title action:(SEL)selector {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    button.backgroundColor = [self hex:@"6820A0"];
    button.layer.cornerRadius = 10;
    [button.heightAnchor constraintEqualToConstant:42].active = YES;
    [button addTarget:self action:selector forControlEvents:UIControlEventTouchUpInside];
    [self.content addArrangedSubview:button];
}

- (void)resetConfig {
    NSArray *keys = @[
        @"rgb_effects", @"floating_button", @"glow_effects",
        @"touch_feedback", @"neon_border", @"gradient_bg",
        @"rgb_animation", @"glass_appearance", @"glow_intensity"
    ];
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    for (NSString *key in keys) {
        [defaults removeObjectForKey:key];
    }
    [self selectTabWithIndex:self.selectedTab];
}

- (void)toggleMenu {
    BOOL opening = self.panel.hidden;
    self.panel.hidden = NO;
    if (opening) {
        self.panel.alpha = 0;
        self.panel.transform = CGAffineTransformMakeScale(0.92, 0.92);
        [UIView animateWithDuration:0.22 animations:^{
            self.panel.alpha = 1;
            self.panel.transform = CGAffineTransformIdentity;
        }];
    } else {
        [UIView animateWithDuration:0.18 animations:^{
            self.panel.alpha = 0;
            self.panel.transform = CGAffineTransformMakeScale(0.92, 0.92);
        } completion:^(BOOL finished) {
            self.panel.hidden = YES;
            self.panel.alpha = 1;
            self.panel.transform = CGAffineTransformIdentity;
        }];
    }
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return hit == self ? nil : hit;
}

@end
