#import <UIKit/UIKit.h>

/// 可选的模板约定。业务层只传递 Model 或 ViewModel。
@protocol ZBFancyCellProtocol <NSObject>

- (void)zb_configureWithModel:(id)model;

@optional
+ (CGFloat)zb_heightWithModel:(id)model;

@end
