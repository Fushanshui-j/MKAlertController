# MKAlertController

UIKit 居中弹窗，支持普通正文、带链接的富文本、自定义视图和自定义转场。最低支持 iOS 16，Swift Package 使用 Swift 6.2 工具链。

[集成](#集成) · [快速开始](#快速开始) · [公开接口](#公开接口) · [运行示例](#运行示例) · [常见问题](#常见问题)

## 集成

依赖 SnapKit、VisualEffectView、MKExtensions 和 MKImageTitleButton。

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKAlertController.git`，选择分支 `master`，将 `MKAlertController` 添加到 App Target。本地联调可使用 Add Local。如果 MKExtensions 和 MKImageTitleButton 都在同级目录，可在本包根目录创建 `.use-local-packages` 切换为本地依赖。

```swift
.package(url: "https://github.com/Fushanshui-j/MKAlertController.git", branch: "master")
.product(name: "MKAlertController", package: "MKAlertController")
```

### CocoaPods

```ruby
pod 'MKAlertController', :git => 'https://github.com/Fushanshui-j/MKAlertController.git', :branch => 'master'
```

本地路径：

```ruby
pod 'MKExtensions', :path => '../MKExtensions'
pod 'MKImageTitleButton', :path => '../MKImageTitleButton'
pod 'MKAlertController', :path => '../MKAlertController'
```

执行 `pod install` 后打开 `.xcworkspace`。

## 快速开始

把下面这段放进页面里就能看到效果。完整交互见 [示例源码](Example/MKAlertController/Example.swift)。

```swift
import MKAlertController
import UIKit

let alert = MKAlertController(title: "保存草稿？", message: "稍后可以继续编辑。")
alert.messageAlignment = .center
alert.dismissesOnOverlayTap = true
alert.add(MKAlertAction(title: "取消"))
alert.add(MKAlertAction(title: "保存") { [weak self] _ in
    self?.saveDraft()
})
present(alert, animated: true)
```

## 公开接口

### 显示弹窗

```swift
import MKAlertController
import UIKit

let alert = MKAlertController(title: "保存草稿？", message: "稍后可以继续编辑。")
alert.messageAlignment = .center
alert.dismissesOnOverlayTap = true
alert.add(MKAlertAction(title: "取消"))
alert.add(MKAlertAction(title: "保存") { [weak self] _ in
    self?.saveDraft()
})
present(alert, animated: true)
```

在主线程创建弹窗，并在加载视图前调用 `add(_:)`。同一操作实例不会重复添加。默认一个按钮居中，两个按钮并排，更多按钮纵向排列。操作回调在弹窗消失后执行。

`dismissesOnOverlayTap` 为实例属性，默认 `false`。启用后，点击遮罩只关闭弹窗，不触发任何操作回调。如果不添加操作，请确保有遮罩或自定义内容等退出途径。

### 富文本与自定义视图

```swift
let url = URL(string: "https://example.com/terms")!
let message = NSAttributedString(string: "阅读协议", attributes: [
    .link: url, .foregroundColor: UIColor.link, .font: UIFont.systemFont(ofSize: 15)
])
let alert = MKAlertController(title: "服务条款", attributedMessage: message)
alert.linkHandler = { url in
    // 由宿主处理跳转，弹窗保持显示。
    UIApplication.shared.open(url)
}
alert.add(MKAlertAction(title: "完成"))
present(alert, animated: true)
```

正文使用不可编辑的 `UITextView`，链接由 `.link` 标记。未设置 `linkHandler` 时使用系统默认行为。

弹窗在控制器的安全区域内垂直居中，默认上下各留 25 pt。短正文按实际高度显示，超过可用高度时仅正文可上下滚动，标题、自定义内容和按钮保持固定。可在展示前通过 `MKAlertConfig.layout.minimumVerticalMargin` 调整单侧间距。若固定内容本身已放不下，请由调用方限制自定义视图高度。

两种初始化方法均支持 `customView` 和 `customViewHeight`。自定义内容位于正文下方、操作按钮上方，通过 `updateCustomViewHeight(_:animated:)` 更新高度。

### 外观与扩展

在首次展示前通过 `MKAlertConfig` 的 `text`、`action`、`layout`、`appearance`、`overlay` 和 `animation` 设置全局样式。单个 `MKAlertAction` 可覆盖字体、颜色及背景图。独立弹层可复用 `MKAlertBackgroundView` 和 `MKTransitionAnimator`。

如需附加控件，继承 `MKAlertController`，在 `super.viewDidLoad()` 后访问只读的 `alertView`。标题在内容区居中，可用 `titleTrailingAnchor` 限制标题尾部与控件之间的最小间距，不影响正文宽度。

## 运行示例

用 Xcode 打开 [MKAlertControllerExample](Example/MKAlertControllerExample.xcodeproj)，选择同名 Scheme 和 iPhone 模拟器运行。工程直接引用上一级目录中的本地包。

- 「确认操作」：点击遮罩不关闭，点击按钮后在原页面显示操作结果。
- 「查看链接和自定义内容」：点击链接会在弹窗内显示域名，点击遮罩退出。

完整代码见 [Example.swift](Example/MKAlertController/Example.swift)。

CocoaPods 示例打开 `Example/MKAlertController.xcworkspace`。Swift Package Manager 示例打开 `Example/MKAlertControllerExample.xcodeproj`。

## 常见问题

示例默认使用本地路径集成。改到业务工程时，按上面的集成方式选择 Swift Package Manager 或 CocoaPods，两种方式不要同时引入同一组件。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
