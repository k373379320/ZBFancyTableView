# ZBFancyTableView

[![CI Status](https://img.shields.io/travis/373379320@qq.com/ZBFancyTableView.svg?style=flat)](https://travis-ci.org/373379320@qq.com/ZBFancyTableView)
[![Version](https://img.shields.io/cocoapods/v/ZBFancyTableView.svg?style=flat)](https://cocoapods.org/pods/ZBFancyTableView)
[![License](https://img.shields.io/cocoapods/l/ZBFancyTableView.svg?style=flat)](https://cocoapods.org/pods/ZBFancyTableView)
[![Platform](https://img.shields.io/cocoapods/p/ZBFancyTableView.svg?style=flat)](https://cocoapods.org/pods/ZBFancyTableView)

## Example

To run the example project, clone the repo, and run `pod install` from the Example directory first.

## Installation

### Swift Package Manager

SPM 支持 iOS 12 及以上，使用 Swift tools 5.7，无第三方依赖。

在 Xcode 中选择 **File → Add Package Dependencies…**，输入仓库地址
`https://github.com/k373379320/ZBFancyTableView.git`，选择包含 `Package.swift`
的分支或版本，将 `ZBFancyTableView` 添加到应用 target。
本地开发可选择 **Add Local…**，选中仓库根目录。

Swift 中使用 `import ZBFancyTableView`，Objective-C 中使用
`@import ZBFancyTableView;`。如果静态链接时找不到 `UITableView` 的
`zb_` 分类方法，请在应用 target 的 **Other Linker Flags** 中添加 `-ObjC`。

### CocoaPods

ZBFancyTableView is available through [CocoaPods](https://cocoapods.org). To install
it, simply add the following line to your Podfile:

```ruby
pod 'ZBFancyTableView'
```

```ruby
pod ZBFancyTableView, :git => 'https://github.com/k373379320/ZBFancyTableView', :branch => 'master'
```

## Author

373379320@qq.com

## License

ZBFancyTableView is available under the MIT license. See the LICENSE file for more info.
