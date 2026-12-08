// Personal build: see TKZhHant.h.

#import "TKZhHant.h"
#import "WKLocalization.h"
#import <objc/runtime.h>

BOOL TKZhHantUI(void) {
    return [WKLocalization.currentLanguageCode isEqual:@"zh-Hant"];
}

static NSDictionary<NSString *, NSString *> *TKZhExact;
static NSArray<NSArray<NSString *> *> *TKZhPhrases;

static void TKZhLoad(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *folder = [NSBundle.mainBundle pathForResource:@"zh-Hant" ofType:@"lproj"];
        NSDictionary *table = folder ? [NSDictionary dictionaryWithContentsOfFile:
            [folder stringByAppendingPathComponent:@"Phrases.strings"]] : nil;
        NSMutableDictionary *exact = [NSMutableDictionary new];
        NSMutableArray *phrases = [NSMutableArray new];
        for (NSString *key in table) {
            NSString *value = table[key];
            if (![key isKindOfClass:NSString.class] || ![value isKindOfClass:NSString.class] || !key.length) continue;
            if ([key hasPrefix:@"="]) exact[[key substringFromIndex:1]] = value;
            else { exact[key] = value; [phrases addObject:@[key, value]]; }
        }
        [phrases sortUsingComparator:^NSComparisonResult(NSArray *a, NSArray *b) {
            NSUInteger la = [a[0] length], lb = [b[0] length];
            return la > lb ? NSOrderedAscending : la < lb ? NSOrderedDescending : NSOrderedSame;
        }];
        TKZhExact = exact; TKZhPhrases = phrases;
    });
}

NSString *TKZhHantText(NSString *text) {
    if (![text isKindOfClass:NSString.class] || !text.length || !TKZhHantUI()) return text ?: @"";
    TKZhLoad();
    NSString *whole = TKZhExact[text];
    if (whole) return whole;
    NSMutableString *result = nil;
    for (NSArray<NSString *> *pair in TKZhPhrases) {
        NSString *source = result ?: text;
        if ([source rangeOfString:pair[0]].location == NSNotFound) continue;
        if (!result) result = [text mutableCopy];
        [result replaceOccurrencesOfString:pair[0] withString:pair[1] options:0 range:NSMakeRange(0, result.length)];
    }
    return result ?: text;
}

@implementation TKZhHantLabel
- (void)setText:(NSString *)text { [super setText:TKZhHantText(text)]; }
@end

// Every alert the launcher shows goes through these two factories, so an English error
// inside an alert is translated wherever it was raised.
@implementation UIAlertController (TKZhHant)
+ (instancetype)tkzh_alertControllerWithTitle:(NSString *)title message:(NSString *)message
                               preferredStyle:(UIAlertControllerStyle)style {
    return [self tkzh_alertControllerWithTitle:title ? TKZhHantText(title) : nil
                                       message:message ? TKZhHantText(message) : nil preferredStyle:style];
}
@end
@implementation UIAlertAction (TKZhHant)
+ (instancetype)tkzh_actionWithTitle:(NSString *)title style:(UIAlertActionStyle)style
                             handler:(void (^)(UIAlertAction *))handler {
    return [self tkzh_actionWithTitle:title ? TKZhHantText(title) : nil style:style handler:handler];
}
@end

// Installed once, from +load, before any alert can be created.
@interface TKZhHantInstaller : NSObject
@end
@implementation TKZhHantInstaller
+ (void)load {
    method_exchangeImplementations(
        class_getClassMethod(UIAlertController.class, @selector(alertControllerWithTitle:message:preferredStyle:)),
        class_getClassMethod(UIAlertController.class, @selector(tkzh_alertControllerWithTitle:message:preferredStyle:)));
    method_exchangeImplementations(
        class_getClassMethod(UIAlertAction.class, @selector(actionWithTitle:style:handler:)),
        class_getClassMethod(UIAlertAction.class, @selector(tkzh_actionWithTitle:style:handler:)));
}
@end
