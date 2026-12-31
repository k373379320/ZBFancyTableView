//
//  ZBFancyRow.m
//  ZBFancyTableViewDemo
//
//  Created by xzb on 16/4/3.
//  Copyright (c) 2016年 xzb. All rights reserved.
//

#import "ZBFancyRow.h"

@implementation ZBFancyRow

- (instancetype)init
{
    self = [super init];
    if (self) {
        _heightSel = NSSelectorFromString(@"cellHeight:");
        _configSel = NSSelectorFromString(@"loadData:");
    }
    
    return self;
}

- (void)setHeight:(CGFloat)height {
    _height = height;
    _hasExplicitHeight = YES;
}

- (void)resetHeight {
    _height = 0;
    _hasExplicitHeight = NO;
}

- (void)setConfigSel:(SEL)configSel {
    _configSel = configSel;
    _hasCustomConfigSelector = YES;
}

- (void)setHeightSel:(SEL)heightSel {
    _heightSel = heightSel;
    _hasCustomHeightSelector = YES;
}

@end
