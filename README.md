# ZBFancyTableView

用 Objective-C 链式 API 构建 UITableView，支持分区、Cell 复用、行高和事件回调。自 1.0.2 起仅通过 Swift Package Manager 分发，无第三方依赖。

## 运行示例

直接用 Xcode 15 或更高版本打开 [Example/ZBFancyTableView.xcodeproj](Example/ZBFancyTableView.xcodeproj)，选择 **ZBFancyTableView-Example** 和 iOS 模拟器。按 ⌘R 运行，查看阅读清单，点击文章查看说明，左滑移除，下拉恢复。按 ⌘U 运行测试。

示例通过相对路径 `..` 引用仓库根目录的本地包，请保留完整目录结构。示例应用支持 iOS 15 及以上，测试使用 iOS 17 及以上。库本身支持 iOS 12 及以上，使用 Swift tools 5.7。

## Swift Package Manager 接入

在 Xcode 的 **File → Add Package Dependencies…** 中输入
`https://github.com/k373379320/ZBFancyTableView.git`，选择包含 `Package.swift` 的版本或分支，将 `ZBFancyTableView` 产品添加到应用 target。本地开发可选择 **Add Local…** 并选中仓库根目录。

Swift 中使用 `import ZBFancyTableView`。静态链接时，在应用 target 的 **Other Linker Flags** 中保留 `$(inherited)` 并添加 `-ObjC`，确保加载分类。

## 字符串模板和手动刷新

页面通过模板标识和运行时类名注册 Cell，业务控制器无需导入具体 Cell 的头文件。组件需已链接到应用中。每组行都要显式声明分区。

```objc
@import ZBFancyTableView;

// 初始化时注册一次。类名对应 Example 中的组件。
[tableView zb_configTableView:^(ZBTableViewProtoFactory *config) {
    config.cell(@"collection").cls(@"ZBCollectionCell");
    config.cell(@"article").cls(@"ZBExampleCell");
}];

// 等各接口返回后，在主线程传入已汇总的展示模型。
[tableView zb_prepare:^(ZBTableViewMaker *make) {
    make.section(@"overview");
    make.row(@"collection").model(collection).height(UITableViewAutomaticDimension);
    make.section(@"reading");
    for (id article in articles) {
        make.row(@"article").model(article).onSelect(^(id model) {
            NSLog(@"%@", model);
        });
    }
}];
[tableView reloadData];
```

- `zb_prepare:` 替换全部数据，不主动刷新。原有的 `zb_setup:` 保持组装后立即刷新一次的行为。
- `zb_replaceSection:block:`、`zb_appendSection:block:` 和 `zb_appendRowsForSection:block:` 只修改数据。追加分区时直接在 block 中构建行，同名分区存在时追加行。仅追加行的接口会忽略不存在的分区。
- [示例控制器](Example/ZBFancyTableView/ZBFancyTableViewViewController.m) 使用 dispatch group 等待两个模拟接口，保证返回先后不影响分区顺序。删除时先更新分区行数据，再提交表格删除动画。

## Cell 数据约定

模板可以遵循 [ZBFancyCellProtocol](ZBFancyTableView/Classes/ZBFancyTableView/ZBFancyCellProtocol.h)，在 Cell 内通过 `-zb_configureWithModel:` 渲染 Model 或 ViewModel，按需实现类方法 `+zb_heightWithModel:` 返回行高。见 [示例模板](Example/ZBFancyTableView/ZBExampleCell.m)。

- 复用 Cell 时，显式 `configureSEL` 优先，其次是协议方法，再回退到旧版 `-loadData:`。原有 `configureBlock` 仍只接收模型。自定义 `constructBlock` 直接返回自建的 Cell。
- 行高优先使用显式 `height`，其次依次考虑显式 `heightSEL`、协议方法和旧版 `+cellHeight:`。显式指定的选择器无效时跳过配置或使用表格默认行高。
- `hasExplicitHeight` 区分未设置和显式指定的高度，包含 0 和 `UITableViewAutomaticDimension`。以前用 `CGFLOAT_MIN` 清除行高的代码请改用 `[row resetHeight]`。
- 只需数量时使用 `sectionCount` 和 `rowCount`，避免复制数组。移动时目标索引是移动完成后的位置。

## 旧接口迁移

旧入口仍可调用，编译器会提示替代名称。

| 旧接口 | 推荐用法 |
| --- | --- |
| `rawsForSectionIdx:` | `rowsForSectionIdx:` |
| `extraDictBlock` | `extra` |
| `selectBlock` | `onSelect` |
| `deleteHandle` | `onDelete` |
| `AutumnCellProtoConst` | 使用业务自己的模板标识 |

## Author

373379320@qq.com

## License

ZBFancyTableView is available under the MIT license. See the LICENSE file for more info.
