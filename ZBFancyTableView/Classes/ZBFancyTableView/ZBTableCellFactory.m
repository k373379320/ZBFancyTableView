//
//  MBTableCellFactory.m
//  ModelBasedTableView
//
//  Created by xzb on 16/2/24.
//  Copyright © 2016年 xzb. All rights reserved.
//

#import "ZBTableCellFactory.h"

@interface ZBTableCellFactory()

@property (nonatomic, weak) UITableView *tableview;
@property (nonatomic, strong) NSMutableDictionary<NSString *, Class> *cellClasses;

@end

@implementation ZBTableCellFactory

- (instancetype)initWithTableView:(UITableView *)tableview
{
    self = [super init];
    if (self) {
        _tableview = tableview;
        _cellClasses = [NSMutableDictionary dictionary];
    }
    return self;
}

- (void)registerCell:(Class)cellClass
{
    [self registerCell:cellClass identifier:NSStringFromClass(cellClass)];
}

- (void)registerCell:(Class)cellClass identifier:(NSString *)identifier
{
    [self registerClass:cellClass nib:nil identifier:identifier];
}

- (void)registerNib:(UINib *)nib cellClass:(Class)cellClass
{
    [self registerNib:nib cellClass:cellClass identifier:NSStringFromClass(cellClass)];
}

- (void)registerNib:(UINib *)nib cellClass:(Class)cellClass identifier:(NSString *)identifier
{
    NSParameterAssert(nib);
    [self registerClass:cellClass nib:nib identifier:identifier];
}

- (void)registerClass:(Class)cellClass nib:(UINib *)nib identifier:(NSString *)identifier
{
    NSParameterAssert(identifier.length > 0);
    NSParameterAssert([cellClass isSubclassOfClass:UITableViewCell.class]);
    _cellClasses[identifier] = cellClass;
    if (nib) {
        [_tableview registerNib:nib forCellReuseIdentifier:identifier];
    } else {
        [_tableview registerClass:cellClass forCellReuseIdentifier:identifier];
    }
}

- (UITableViewCell *)createCellWithIdentifier:(NSString *)identifier
{
    NSAssert([self cellClassForIdentifier:identifier], @"请先注册标识为 %@ 的 Cell", identifier);
    return [self.tableview dequeueReusableCellWithIdentifier:identifier];
}

- (Class)cellClassForIdentifier:(NSString *)identifier
{
    return identifier ? _cellClasses[identifier] : Nil;
}

@end
