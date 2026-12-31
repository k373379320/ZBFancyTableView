#import "ZBExampleCell.h"

@implementation ZBExampleCell

- (void)loadData:(NSString *)title {
    UIListContentConfiguration *content = self.defaultContentConfiguration;
    content.text = title;
    content.image = [UIImage systemImageNamed:@"doc.text"];
    content.imageProperties.tintColor = UIColor.systemIndigoColor;
    self.contentConfiguration = content;
    self.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
}

@end
