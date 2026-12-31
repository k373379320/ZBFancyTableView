#import "ZBReadingItem.h"

@implementation ZBReadingItem
+ (instancetype)item:(NSString *)title detail:(NSString *)detail symbol:(NSString *)symbol {
    ZBReadingItem *item = [self new];
    item->_title = [title copy];
    item->_detail = [detail copy];
    item->_symbol = [symbol copy];
    return item;
}
@end

// 模拟两个独立接口，故意让文章列表先返回。回调都在主线程。
@implementation ZBReadingService
+ (void)loadCollection:(void (^)(ZBReadingItem *))completion {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 450 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        completion([ZBReadingItem item:@"阅读清单" detail:@"点击查看 · 左滑移除 · 下拉恢复" symbol:@"books.vertical.fill"]);
    });
}

+ (void)loadArticles:(void (^)(NSArray<ZBReadingItem *> *))completion {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 150 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        completion(@[
            [ZBReadingItem item:@"用字符串注册模板" detail:@"调用方只需要知道模板名和类名，具体 Cell 由组件提供。" symbol:@"square.grid.2x2"],
            [ZBReadingItem item:@"用模型驱动展示" detail:@"模板通过 ZBFancyCellProtocol 接收展示模型，控制器无需操作 Cell。" symbol:@"doc.text"],
            [ZBReadingItem item:@"汇总数据后再刷新" detail:@"两个模拟接口都返回后，先组装分区，再由页面统一调用 reloadData。" symbol:@"arrow.triangle.2.circlepath"]
        ]);
    });
}
@end
