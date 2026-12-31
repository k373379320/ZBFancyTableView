# ZBFancyTableView

用 Objective-C 链式 API 构建 UITableView，支持分区、Cell 复用、行高和事件回调。自 1.0.2 起仅通过 Swift Package Manager 分发，无第三方依赖。

## 运行示例

直接用 Xcode 15 或更高版本打开 [Example/ZBFancyTableView.xcodeproj](Example/ZBFancyTableView.xcodeproj)，选择 **ZBFancyTableView-Example** 和 iOS 模拟器。按 ⌘R 运行，点击列表行查看对应 API 的说明。按 ⌘U 运行测试。

示例通过相对路径 `..` 引用仓库根目录的本地包，请保留完整目录结构。示例应用支持 iOS 15 及以上，测试使用 iOS 17 及以上。库本身支持 iOS 12 及以上，使用 Swift tools 5.7。

## Swift Package Manager 接入

在 Xcode 的 **File → Add Package Dependencies…** 中输入
`https://github.com/k373379320/ZBFancyTableView.git`，选择包含 `Package.swift` 的版本或分支，将 `ZBFancyTableView` 产品添加到应用 target。本地开发可选择 **Add Local…** 并选中仓库根目录。

Swift 中使用 `import ZBFancyTableView`。Objective-C 中可按以下方式注册和配置一行。静态链接时，在应用 target 的 **Other Linker Flags** 中保留 `$(inherited)` 并添加 `-ObjC`，确保加载分类。

```objc
@import ZBFancyTableView;

[tableView zb_configTableView:^(ZBTableViewProtoFactory *config) {
    config.cell(@"topic").cls(NSStringFromClass(ZBExampleCell.class));
}];
[tableView zb_setup:^(ZBTableViewMaker *maker) {
    maker.section(@"topics");
    maker.row(@"topic").model(@"注册可复用的 Cell").height(60);
}];
```

示例中的 [ZBExampleCell](Example/ZBFancyTableView/ZBExampleCell.m) 实现了 `loadData:`，使用时替换成自己的 Cell 类。

## 使用约定

- `zb_appendSection:block:` 自动创建指定分区，直接在 block 中调用 `maker.row(...)`。同名分区已存在时仅追加行。`zb_appendRowsForSection:block:` 只操作已有分区。追加后由调用方刷新表格或执行批量更新。
- 默认使用实例方法 `- (void)loadData:(id)model` 配置复用的 Cell。方法缺失或签名不匹配时跳过调用，仍执行已设置的 `configureBlock`。
- 显式行高优先。未指定时使用类方法 `+ (CGFloat)cellHeight:(id)model`，方法缺失或签名不匹配时使用 `tableView.rowHeight`。
- 移动行或分区时，目标索引表示移动完成后的位置。

## Author

373379320@qq.com

## License

ZBFancyTableView is available under the MIT license. See the LICENSE file for more info.
