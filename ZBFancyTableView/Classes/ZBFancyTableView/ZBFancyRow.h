//
//  ZBFancyRow.h
//  ZBFancyTableViewDemo
//
//  Created by xzb on 16/4/3.
//  Copyright (c) 2016年 xzb. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ZBFancyRow : NSObject

@property (nonatomic, copy) NSString *protoType;

@property (nonatomic, strong) id rawModel;

@property(nonatomic, strong) NSDictionary *extraDict;

@property (nonatomic, copy) NSString *tag;

/// 通过 hasExplicitHeight 区分未配置和显式设置的 0、自动行高等值。
@property (nonatomic, assign) CGFloat height;
@property (nonatomic, readonly) BOOL hasExplicitHeight;
- (void)resetHeight;

/// 显式指定选择器（包括 NULL）时优先遵循调用方的配置。
@property (nonatomic, readonly) BOOL hasCustomConfigSelector;
@property (nonatomic, readonly) BOOL hasCustomHeightSelector;

@property (nonatomic, assign) SEL configSel;

@property (nonatomic, assign) SEL heightSel;

@property (nonatomic, copy) void (^selectHandler)(id);

@property (nonatomic, copy) UITableViewCell * (^constructBlock)(id);

@property (nonatomic, copy) void (^configureBlock)(id);

@property (nonatomic, strong) NSBundle *bundle;

@property (nonatomic, copy) void (^deleteHandler)(NSIndexPath *indexPath, id rawModel);

@property (nonatomic, copy) NSString *deleteTitle;

@end
