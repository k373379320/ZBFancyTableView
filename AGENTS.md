# ZBFancyTableView 协作指南

在本仓库使用中文沟通。保留公开 API、命令和文件路径的原始拼写。开始前检查 `git status --short` 和相关差异，保留已有改动。

## 源码导航

核心代码位于 `ZBFancyTableView/Classes/HBFancyTableVIew/`，注意目录大小写。

- 从 `UITableView+ZBFancyTableView` 跟踪入口。表格通过关联对象持有数据源，数据源弱引用表格。涉及代理的改动要检查调用方已有的 delegate 和 dataSource。
- `zb_configTableView:` 通过 `ZBTableViewProtoFactory` 注册类或 Nib。`zb_setup:` 通过 `ZBTableViewMaker` 构建分区和行，替换数据后刷新表格。
- `ZBFancyTableData` 管理分区，`ZBFancySection` 管理行，`ZBFancyRow` 保存模型、高度和回调。`ZBFancyDataSource` 负责复用、配置及代理事件。
- 示例位于 `Example/ZBFancyTableView/`，测试位于 `Example/Tests/`。不要直接修改 `Example/Pods/` 中的生成文件。

## 变更约定

- 保持 Objective-C 分类、链式 Block、选择器和 Swift 导入兼容。新增公开头文件时同步检查总头文件 `ZBFancyTableView.h`、`Package.swift` 和 podspec 的覆盖范围。
- SPM 使用 Swift tools 5.7、iOS 12，无外部依赖。CocoaPods 的最低版本和依赖由 `ZBFancyTableView.podspec` 单独声明。修改任一路径时检查另一路径及 README。
- UIKit 操作在主线程执行。区分数据变更和界面刷新，检查调用方是否自行执行批量更新，避免重复插入、删除或刷新。
- 修改链式接口时检查 getter 是否返回可调用的 Block、是否写入正确的模型以及实际消费路径。动态调用前核对实例方法与类方法、参数和返回类型。
- 示例控制器负责组装数据与事件处理。可复用的 Cell、页眉和页脚独立实现。

## 验证

根目录存在 `_Pods.xcodeproj` 链接，直接运行 xcodebuild 可能误选 Pods 工程。以下命令从仓库根目录执行，在临时目录验证 SPM 的 iOS 模拟器构建。

```sh
work=$(mktemp -d) &&
cp -R Package.swift ZBFancyTableView "$work/" &&
(
  cd "$work" &&
  xcodebuild -scheme ZBFancyTableView -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath "$work/dd" CODE_SIGNING_ALLOWED=NO build
)
```

- 变更公开接口时，用独立 iOS 调用方添加本地包，验证 Swift 导入和 Objective-C 分类调用。涉及静态链接时实际运行一次 `zb_setup:`。
- 验证 CocoaPods 时在 `Example/` 执行 `pod install`，使用 `ZBFancyTableView.xcworkspace` 和 `ZBFancyTableView-Example` scheme。安装后检查锁文件及生成文件差异。
- 按改动选择回归用例。移动行和分区应覆盖相邻、首尾、反向、同位置和越界。配置应覆盖默认及自定义选择器、`configureBlock`、页眉页脚构造和 Nib 复用。
- `Example/Tests/Tests.m` 包含链式配置、选择器、分区追加、页脚及移动顺序的回归用例。报告时区分编译、链接、运行和 XCTest 结果，说明未验证项。
- 交付前检查 `git diff --check` 和 `git status --short`。`ZBPushToGitHub.sh` 会提交、打标签、推送并发布 Pod，仅在明确授权发布且核对版本后使用。

在支持 iOS 17 部署目标的 Xcode 上，可在安装 Pods 后从仓库根目录运行以下命令。用本机可用的模拟器 UDID 设置 `SIMULATOR_ID`。部署版本覆盖仅针对本次测试。

```sh
xcodebuild -workspace Example/ZBFancyTableView.xcworkspace \
  -scheme ZBFancyTableView-Example \
  -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
  IPHONEOS_DEPLOYMENT_TARGET=17.0 -parallel-testing-enabled NO test
```
