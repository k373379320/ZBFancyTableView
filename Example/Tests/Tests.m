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

@interface ZBProtocolTestCell : ZBTestCell <ZBFancyCellProtocol>
@end

@implementation ZBProtocolTestCell
- (void)zb_configureWithModel:(id)model { self.received = [@"protocol:" stringByAppendingString:[model description]]; }
+ (CGFloat)zb_heightWithModel:(id)model { return [model doubleValue] + 10; }
@end

@interface ZBCountingTable : UITableView
@property (nonatomic) NSUInteger reloadCount;
@property (nonatomic, strong) UINib *registeredNib;
@property (nonatomic, copy) NSString *registeredIdentifier;
@end

@implementation ZBCountingTable
- (void)registerNib:(UINib *)nib forCellReuseIdentifier:(NSString *)identifier {
    self.registeredNib = nib;
    self.registeredIdentifier = identifier;
}
- (void)reloadData {
    self.reloadCount++;
    [super reloadData];
}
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
        config.cell(@"protocol").cls(@"ZBProtocolTestCell");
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

- (void)testProtocolAndExplicitOverrides {
    [self.table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"main");
        make.row(@"protocol").model(@62);
        make.row(@"protocol").model(@62).configureSEL(@selector(loadData:)).heightSEL(@selector(cellHeight:));
    }];
    ZBFancyDataSource *source = self.table.zb_dataSource;
    ZBTestCell *cell = (id)[source tableView:self.table cellForRowAtIndexPath:self.first];
    XCTAssertEqualObjects(cell.received, @"protocol:62");
    XCTAssertEqual([source tableView:self.table heightForRowAtIndexPath:self.first], 72);

    NSIndexPath *second = [NSIndexPath indexPathForRow:1 inSection:0];
    ZBTestCell *legacy = (id)[source tableView:self.table cellForRowAtIndexPath:second];
    XCTAssertEqualObjects(legacy.received, @62);
    XCTAssertEqual([source tableView:self.table heightForRowAtIndexPath:second], 62);
}

- (void)testHeightState {
    [self.table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"main");
        make.row(@"protocol").model(@50).height(0);
    }];
    ZBFancyRow *row = [self.table.zb_tableData rowAtIndexPath:self.first];
    XCTAssertTrue(row.hasExplicitHeight);
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], 0);
    row.height = UITableViewAutomaticDimension;
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], UITableViewAutomaticDimension);
    row.height = CGFLOAT_MIN;
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], CGFLOAT_MIN);
    [row resetHeight];
    XCTAssertFalse(row.hasExplicitHeight);
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], 60);
}

- (void)testPrepareAndCountsDoNotReload {
    ZBCountingTable *table = [[ZBCountingTable alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    [table zb_configTableView:^(ZBTableViewProtoFactory *config) {
        config.cell(@"plain").cls(@"UITableViewCell");
    }];
    NSUInteger before = table.reloadCount;
    [table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"profile");
        make.row(@"plain").model(@"one");
    }];
    [table zb_appendSection:@"articles" block:^(ZBTableViewMaker *make) {
        make.row(@"plain").model(@"two");
    }];
    XCTAssertEqual(table.zb_tableData.sectionCount, 2u);
    XCTAssertEqual([table.zb_tableData sectionAtIdx:1].rowCount, 1u);
    XCTAssertEqualObjects([table.zb_tableData rowsForSectionIdx:1].firstObject.rawModel, @"two");
    XCTAssertEqual(table.reloadCount, before);
    [table reloadData];
    XCTAssertEqual(table.reloadCount, before + 1);
    [table zb_setup:^(ZBTableViewMaker *make) {
        make.section(@"replacement");
    }];
    XCTAssertEqual(table.reloadCount, before + 2);
    XCTAssertEqual(table.zb_tableData.sectionCount, 1u);
}

- (void)testActionsAndExtra {
    __block id selected;
    __block id deleted;
    __block NSIndexPath *deletedPath;
    [self.table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"main");
        make.row(@"plain").model(@42).extra(@{@"key": @"value"})
            .onSelect(^(id model) { selected = model; })
            .onDelete(^(NSIndexPath *path, id model) { deletedPath = path; deleted = model; });
    }];
    ZBFancyRow *row = [self.table.zb_tableData rowsForSectionIdx:0].firstObject;
    XCTAssertEqualObjects(row.extraDict[@"key"], @"value");
    [self.table.zb_dataSource tableView:self.table didSelectRowAtIndexPath:self.first];
    [self.table.zb_dataSource tableView:self.table commitEditingStyle:UITableViewCellEditingStyleDelete forRowAtIndexPath:self.first];
    XCTAssertEqualObjects(selected, @42);
    XCTAssertEqualObjects(deleted, @42);
    XCTAssertEqualObjects(deletedPath, self.first);
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
- (void)testLegacyAliases {
    [self.table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"main");
        make.row(@"plain").extraDictBlock(@{@"key": @1})
            .selectBlock(^(id model) {})
            .deleteHandle(^(NSIndexPath *path, id model) {});
    }];
    ZBFancyRow *row = [self.table.zb_tableData rawsForSectionIdx:0].firstObject;
    XCTAssertEqualObjects(row.extraDict[@"key"], @1);
    XCTAssertNotNil(row.selectHandler);
    XCTAssertNotNil(row.deleteHandler);
    XCTAssertNotNil(AutumnCellProtoConst);
}
#pragma clang diagnostic pop

- (void)testCellAndHeaderReuseIdentifiersAreIndependent {
    [self.table zb_configTableView:^(ZBTableViewProtoFactory *config) {
        config.headerFooterView(@"protocol").cls(@"UITableViewHeaderFooterView");
    }];
    [self.table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"main");
        make.sectionHeader(@"protocol").height(34);
        make.row(@"protocol").model(@33);
    }];
    XCTAssertEqual([self.table.zb_dataSource tableView:self.table heightForRowAtIndexPath:self.first], 43);
    XCTAssertNotNil([self.table.zb_dataSource tableView:self.table viewForHeaderInSection:0]);
}

- (void)testNibRegistrationAndHeightLookup {
    ZBCountingTable *table = [[ZBCountingTable alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    UINib *nib = [UINib nibWithNibName:@"Article" bundle:nil];
    [table zb_configTableView:^(ZBTableViewProtoFactory *config) {
        config.cell(@"article").cls(@"ZBProtocolTestCell").nib(nib);
    }];
    XCTAssertEqual(table.registeredNib, nib);
    XCTAssertEqualObjects(table.registeredIdentifier, @"article");
    [table zb_prepare:^(ZBTableViewMaker *make) {
        make.section(@"main");
        make.row(@"article").model(@70);
    }];
    XCTAssertEqual([table.zb_dataSource tableView:table heightForRowAtIndexPath:self.first], 80);
}

- (void)testExampleCombinesBothResponsesInDisplayOrder {
    UIViewController *controller = [NSClassFromString(@"ZBFancyTableViewViewController") new];
    UITableView *table = (id)controller.view.subviews.firstObject;
    XCTAssertTrue([table isKindOfClass:UITableView.class]);
    NSPredicate *ready = [NSPredicate predicateWithBlock:^BOOL(UITableView *candidate, NSDictionary *bindings) {
        return candidate.numberOfSections == 2;
    }];
    [self expectationForPredicate:ready evaluatedWithObject:table handler:nil];
    [self waitForExpectationsWithTimeout:5 handler:nil];
    XCTAssertEqualObjects(table.zb_tableData.allSectionsKeys, (@[@"overview", @"reading"]));
    XCTAssertEqual([table numberOfRowsInSection:0], 1);
    XCTAssertEqual([table numberOfRowsInSection:1], 3);
    [table layoutIfNeeded];
    UITableViewCell *first = [table cellForRowAtIndexPath:self.first];
    XCTAssertEqualObjects(((UIListContentConfiguration *)first.contentConfiguration).text, @"阅读清单");
}
@end
