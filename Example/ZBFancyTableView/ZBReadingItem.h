@import Foundation;

/// 列表模板的展示数据，不依赖具体 Cell。
@interface ZBReadingItem : NSObject
@property (nonatomic, copy, readonly) NSString *title;
@property (nonatomic, copy, readonly) NSString *detail;
@property (nonatomic, copy, readonly) NSString *symbol;
+ (instancetype)item:(NSString *)title detail:(NSString *)detail symbol:(NSString *)symbol;
@end

@interface ZBReadingService : NSObject
+ (void)loadCollection:(void (^)(ZBReadingItem *collection))completion;
+ (void)loadArticles:(void (^)(NSArray<ZBReadingItem *> *articles))completion;
@end
