#import "ZBFancyTableViewViewController.h"
#import "ZBExampleCell.h"
@import ZBFancyTableView;

@implementation ZBFancyTableViewViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    UITableView *table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleInsetGrouped];
    table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:table];

    [table zb_configTableView:^(ZBTableViewProtoFactory *config) {
        config.cell(@"topic").cls(NSStringFromClass(ZBExampleCell.class));
    }];

    NSArray *titles = @[@"注册可复用的 Cell", @"配置行数据", @"响应点击事件"];
    NSArray *details = @[@"用 zb_configTableView: 将标识 topic 绑定到 ZBExampleCell。",
                         @"在 maker.row 中传入 model，Cell 复用时会调用 loadData:。",
                         @"selectBlock 会收到该行的模型。当前弹窗由这个回调触发。"];
    __weak typeof(self) weakSelf = self;
    __weak UITableView *weakTable = table;
    [table zb_setup:^(ZBTableViewMaker *maker) {
        maker.section(@"topics");
        [titles enumerateObjectsUsingBlock:^(NSString *title, NSUInteger index, BOOL *stop) {
            maker.row(@"topic").model(title).height(60).selectBlock(^(id model) {
                [weakTable deselectRowAtIndexPath:weakTable.indexPathForSelectedRow animated:YES];
                UIAlertController *alert = [UIAlertController alertControllerWithTitle:model
                    message:details[index] preferredStyle:UIAlertControllerStyleAlert];
                [alert addAction:[UIAlertAction actionWithTitle:@"关闭" style:UIAlertActionStyleDefault handler:nil]];
                [weakSelf presentViewController:alert animated:YES completion:nil];
            });
        }];
    }];
}

@end
