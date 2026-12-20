//
//  ETEditor.h
//  EmeraldTok — full in-app settings editor (also compiled into the prefs bundle).
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ETSettingsViewController : UITableViewController
@end

@interface ETPickerViewController : UITableViewController
- (instancetype)initWithTitle:(NSString *)title
                        items:(NSArray<NSDictionary<NSString *, NSString *> *> *)items
                          key:(NSString *)key;
@end

@interface ETColorPickerViewController : UITableViewController
- (instancetype)initWithTitle:(NSString *)title key:(NSString *)key;
@end

NS_ASSUME_NONNULL_END
