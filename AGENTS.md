# ZBFancyTableView 协作指南

在本仓库使用中文沟通。保留公开 API、命令和文件路径的原始拼写。开始前检查 `git status --short` 和相关差异，保留已有改动。

## 源码导航

核心代码位于 `ZBFancyTableView/Classes/ZBFancyTableView/`，注意目录大小写。

- 从 `UITableView+ZBFancyTableView` 跟踪入口。表格通过关联对象持有数据源，数据源弱引用表格。涉及代理的改动要检查调用方已有的 delegate 和 dataSource。
- `zb_configTableView:` 通过 `ZBTableViewProtoFactory` 注册类或 Nib。`zb_setup:` 通过 `ZBTableViewMaker` 构建分区和行，替换数据后刷新表格。
- `ZBFancyTableData` 管理分区，`ZBFancySection` 管理行，`ZBFancyRow` 保存模型、高度和回调。`ZBFancyDataSource` 负责复用、配置及代理事件。
- 示例位于 `Example/ZBFancyTableView/`，测试位于 `Example/Tests/`。示例通过相对路径 `..` 引用本地包。

## 变更约定

- 保持 Objective-C 分类、链式 Block、选择器和 Swift 导入兼容。新增公开头文件时同步检查总头文件 `ZBFancyTableView.h` 和 `Package.swift` 的覆盖范围。
- SPM 使用 Swift tools 5.7、iOS 12，无外部依赖。仅维护 SPM 接入方式。
- 保留字符串模板预注册、显式分区和 Model / ViewModel 驱动。控制器不直接配置 Cell，模板优先采用 `ZBFancyCellProtocol`，兼容历史选择器。
- 多接口汇总时使用 `zb_prepare:` 组装数据，由业务层决定何时调用 `reloadData`。保留 `zb_setup:` 的兼容行为。
- UIKit 操作在主线程执行。区分数据变更和界面刷新，检查调用方是否自行执行批量更新，避免重复插入、删除或刷新。
- 修改链式接口时检查 getter 是否返回可调用的 Block、是否写入正确的模型以及实际消费路径。动态调用前核对实例方法与类方法、参数和返回类型。
- 示例控制器负责组装数据与事件处理。可复用的 Cell、页眉和页脚独立实现。

## 验证和发布

从仓库根目录执行，使用 `xcrun simctl list devices available` 中的 iOS 17 或更高版本设备设置 `SIMULATOR_ID`。

```sh
xcodebuild -project Example/ZBFancyTableView.xcodeproj \
  -scheme ZBFancyTableView-Example \
  -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
  -parallel-testing-enabled NO test
```

- 示例应用支持 iOS 15 及以上，测试由应用托管。保留应用的 `-ObjC` 链接参数，确保加载 UITableView 分类。
- 按改动覆盖行与分区移动、配置回调、选择器签名、页眉页脚和复用。变更公开接口时额外验证 Swift 调用方。
- 交付前检查 `git diff --check` 和 `git status --short`。改版时同步更新 `VERSION` 和示例工程的 `MARKETING_VERSION`。
- SPM 通过 Git 标签识别版本。仅在明确授权发布后运行 `bash ZBPushToGitHub.sh`，它为已提交的 HEAD 打标签并推送当前分支和本次标签。
