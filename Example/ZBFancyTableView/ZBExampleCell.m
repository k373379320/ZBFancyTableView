#import "ZBExampleCell.h"
#import "ZBReadingItem.h"

@implementation ZBExampleCell
- (void)zb_configureWithModel:(id)model {
    ZBReadingItem *item = model;
    UIListContentConfiguration *content = self.defaultContentConfiguration;
    content.text = item.title;
    content.image = [UIImage systemImageNamed:item.symbol];
    content.imageProperties.tintColor = UIColor.systemIndigoColor;
    self.contentConfiguration = content;
    self.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
}

+ (CGFloat)zb_heightWithModel:(id)model {
    return 60;
}
@end

@implementation ZBCollectionCell
- (void)zb_configureWithModel:(id)model {
    ZBReadingItem *item = model;
    UIListContentConfiguration *content = UIListContentConfiguration.subtitleCellConfiguration;
    content.text = item.title;
    content.textProperties.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle1];
    content.secondaryText = item.detail;
    content.secondaryTextProperties.color = UIColor.secondaryLabelColor;
    content.image = [UIImage systemImageNamed:item.symbol];
    content.imageProperties.tintColor = UIColor.systemIndigoColor;
    self.contentConfiguration = content;
    self.selectionStyle = UITableViewCellSelectionStyleNone;
}
@end
