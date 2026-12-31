// Personal build: Traditional Chinese for the English that is written straight into the
// code instead of the string table - diagnostics, startup progress and error messages.
//
// zh-Hant.lproj/Phrases.strings maps English to Chinese. A key that starts with "=" only
// matches a whole string (short words such as "Run"); every other key is replaced wherever
// it appears, longest first, so a sentence with an English error inside it still reads.
// Nothing changes unless the app language resolves to zh-Hant. Log files are never passed
// through here: they stay English.

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// YES when the app's own language is Traditional Chinese.
BOOL TKZhHantUI(void);
/// The text in Chinese where the phrase table knows it; otherwise unchanged.
NSString *TKZhHantText(NSString *_Nullable text);

/// A label that shows its text through TKZhHantText.
@interface TKZhHantLabel : UILabel
@end

NS_ASSUME_NONNULL_END
