#import "ZBFancyTableViewViewController.h"
#import "ZBReadingItem.h"
@import ZBFancyTableView;

@interface ZBFancyTableViewViewController ()
@property (nonatomic, strong) UITableView *table;
@property (nonatomic) BOOL loading;
@end

@implementation ZBFancyTableViewViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleInsetGrouped];
    self.table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.table];
    [self.table zb_configTableView:^(ZBTableViewProtoFactory *config) {
        config.cell(@"collection").cls(@"ZBCollectionCell");
        config.cell(@"article").cls(@"ZBExampleCell");
    }];
    self.table.refreshControl = [UIRefreshControl new];
    [self.table.refreshControl addTarget:self action:@selector(loadReadingList) forControlEvents:UIControlEventValueChanged];
    [self loadReadingList];
}

- (void)loadReadingList {
    if (self.loading) return;
    self.loading = YES;
    dispatch_group_t group = dispatch_group_create();
    __block ZBReadingItem *collection;
    __block NSArray<ZBReadingItem *> *articles;
    dispatch_group_enter(group);
    [ZBReadingService loadCollection:^(ZBReadingItem *item) {
        collection = item;
        dispatch_group_leave(group);
    }];
    dispatch_group_enter(group);
    [ZBReadingService loadArticles:^(NSArray<ZBReadingItem *> *items) {
        articles = items;
        dispatch_group_leave(group);
    }];

    __weak typeof(self) weakSelf = self;
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        [weakSelf prepareCollection:collection articles:articles];
        [weakSelf.table reloadData];
        [weakSelf.table.refreshControl endRefreshing];
        weakSelf.loading = NO;
    });
}

- (void)prepareCollection:(ZBReadingItem *)collection articles:(NSArray<ZBReadingItem *> *)articles {
    __weak typeof(self) weakSelf = self;
    [self.table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"overview");
        make.row(@"collection").model(collection).height(UITableViewAutomaticDimension);

        make.section(@"reading");
        for (ZBReadingItem *article in articles) {
            make.row(@"article").model(article)
                .extra(@{@"source": @"reading"})
                .onSelect(^(id model) {
                    [weakSelf showArticle:model];
                })
                .deleteTitle(@"移除")
                .onDelete(^(NSIndexPath *path, id model) {
                    UITableView *table = weakSelf.table;
                    [[table.zb_tableData sectionAtIdx:path.section] deleteRowsForIdxs:@[@(path.row)]];
                    [table deleteRowsAtIndexPaths:@[path] withRowAnimation:UITableViewRowAnimationAutomatic];
                });
        }
    }];
}

- (void)showArticle:(ZBReadingItem *)article {
    [self.table deselectRowAtIndexPath:self.table.indexPathForSelectedRow animated:YES];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:article.title
        message:article.detail preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"关闭" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
