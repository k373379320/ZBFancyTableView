@import XCTest;
@import ZBFancyTableView;

@interface ZBTestCell : UITableViewCell
@property (nonatomic, strong) id received;
@end

@implementation ZBTestCell
- (void)loadData:(id)model { self.received = model; }
+ (CGFloat)cellHeight:(id)model { return [model doubleValue]; }
- (void)badConfig:(NSInteger)value { self.received = @"invalid"; }
+ (NSInteger)badHeight:(id)model { return 99; }
@end

@interface Tests : XCTestCase
@property (nonatomic, strong) UITableView *table;
@property (nonatomic, strong) NSIndexPath *first;
@end

@implementation Tests

- (void)setUp {
    [super setUp];
    self.table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.table.rowHeight = 47;
    self.first = [NSIndexPath indexPathForRow:0 inSection:0];
    [self.table zb_configTableView:^(ZBTableViewProtoFactory *config) {
        config.cell(@"plain").cls(NSStringFromClass(UITableViewCell.class));
        config.cell(@"custom").cls(NSStringFromClass(ZBTestCell.class));
    }];
}

- (void)testMissingSelectorsAndConfigureBlock {
    __block id received = nil;
    [self.table zb_setup:^(ZBTableViewMaker *maker) {
        maker.section(@"main");
        maker.row(@"plain").configureBlock(^(id model) {
            received = model;
        }).model(@"hello");
    }];
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], 47);
    XCTAssertNotNil([self.table.zb_dataSource tableView:self.table cellForRowAtIndexPath:self.first]);
    XCTAssertEqualObjects(received, @"hello");
}

- (void)testDefaultSelectors {
    [self.table zb_setup:^(ZBTableViewMaker *maker) {
        maker.section(@"main");
        maker.row(@"custom").model(@65);
    }];
    ZBTestCell *cell = (id)[self.table.zb_dataSource tableView:self.table cellForRowAtIndexPath:self.first];
    XCTAssertEqualObjects(cell.received, @65);
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], 65);
}

- (void)testInvalidSignatures {
    [self.table zb_setup:^(ZBTableViewMaker *maker) {
        maker.section(@"main");
        maker.row(@"custom").model(@65).configureSEL(@selector(badConfig:)).heightSEL(@selector(badHeight:));
    }];
    ZBTestCell *cell = (id)[self.table.zb_dataSource tableView:self.table cellForRowAtIndexPath:self.first];
    XCTAssertNil(cell.received);
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], 47);
}

- (void)testAppendAndFooter {
    UITableViewCell *footer = [UITableViewCell new];
    [self.table zb_appendSection:@"main" block:^(ZBTableViewMaker *maker) {
        maker.sectionFooter(@"footer").height(32).model(footer).constructBlock(^UITableViewCell *(id model) {
            return model;
        });
        maker.row(@"plain").model(@1);
    }];
    [self.table zb_appendSection:@"main" block:^(ZBTableViewMaker *maker) {
        maker.row(@"plain").model(@2);
    }];
    [self.table zb_appendRowsForSection:@"main" block:^(ZBTableViewMaker *maker) {
        maker.row(@"plain").model(@3);
    }];
    [self.table zb_appendRowsForSection:@"missing" block:nil];
    XCTAssertEqual(self.table.zb_tableData.sections.count, 1u);
    XCTAssertEqualObjects([[self.table.zb_tableData sectionAtIdx:0].rows valueForKey:@"rawModel"], (@[@1,@2,@3]));
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table viewForFooterInSection:0], footer);
}

- (void)testRowAndSectionDestinations {
    ZBFancyTableData *data = [ZBFancyTableData new];
    ZBFancySection *section = [ZBFancySection new];
    for (NSString *key in @[@"A", @"B", @"C"]) {
        ZBFancySection *item = [ZBFancySection new];
        item.key = key;
        [data appendSections:@[item]];
        ZBFancyRow *row = [ZBFancyRow new];
        row.tag = key;
        [section appendRows:@[row]];
    }
    void (^move)(NSUInteger, NSUInteger, NSString *) = ^(NSUInteger from, NSUInteger to, NSString *expected) {
        [data moveSectionFromIdx:from toIndex:to];
        [section moveRowFromIdx:from toIndex:to];
        XCTAssertEqualObjects([data.allSectionsKeys componentsJoinedByString:@""], expected);
        XCTAssertEqualObjects([[section.rows valueForKey:@"tag"] componentsJoinedByString:@""], expected);
    };
    move(0, 1, @"BAC");
    move(0, 2, @"ACB");
    move(2, 0, @"BAC");
    move(1, 1, @"BAC");
    move(3, 1, @"BAC");
    move(0, 3, @"BAC");
}

@end
