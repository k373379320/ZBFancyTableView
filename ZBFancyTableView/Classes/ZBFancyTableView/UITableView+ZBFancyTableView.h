//
//  UITableView+ZBFancyTableView.h
//  ZBFancyTableViewDemo
//
//  Created by xzb on 16/4/3.
//  Copyright (c) 2016年 xzb. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ZBTableViewProtoFactory.h"
#import "ZBTableViewMaker.h"
#import "ZBFancyDataSource.h"
#import "ZBFancyTableData.h"

@interface UITableView(ZBFancyDataSource)

@property (nonatomic, strong, readonly) ZBFancyDataSource *zb_dataSource;
@property (nonatomic, strong, readonly) ZBFancyTableData *zb_tableData;

@end

@interface UITableView (ZBFancyTableView)

- (void)zb_configTableView:(void(^)(ZBTableViewProtoFactory *config))block;

/// 仅替换数据。调用方可继续追加或替换分区，再统一调用 reloadData。
- (void)zb_prepare:(void(^)(ZBTableViewMaker *maker))block;

/// 兼容原有行为，组装完成后立即刷新一次。
- (void)zb_setup:(void(^)(ZBTableViewMaker *maker))block;

- (void)zb_replaceSection:(NSString *)tag block:(void(^)(ZBTableViewMaker *maker))block;

/// 自动创建 tag 分区，block 中直接配置行和页眉页脚。已有同名分区时仅追加行。
/// 数据变更后由调用方刷新表格或执行批量更新。
- (void)zb_appendSection:(NSString *)tag block:(void(^)(ZBTableViewMaker *maker))block;

/// 仅向已有分区追加行，分区不存在时忽略。
- (void)zb_appendRowsForSection:(NSString *)tag block:(void(^)(ZBTableViewMaker *maker))block;

@end
