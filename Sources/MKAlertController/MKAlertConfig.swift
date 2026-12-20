import MKExtensions
import UIKit

/// 管理弹窗标题与正文的默认文本样式。
@MainActor
public final class MKAlertTextConfig {
    /// 标题颜色。
    public var titleColor: UIColor = .label

    /// 标题字体。
    public var titleFont: UIFont = .systemFont(ofSize: 17)

    /// 正文颜色。
    public var messageColor: UIColor = .label

    /// 正文字体。
    public var messageFont: UIFont = .systemFont(ofSize: 13)
}

/// 管理弹窗操作按钮的默认样式与布局参数。
@MainActor
public final class MKAlertActionConfig {
    /// 未指定业务样式时，操作按钮使用的默认标题字体。
    public var defaultActionTextFont: UIFont = .boldSystemFont(ofSize: 15)

    /// 未指定业务样式时，操作按钮使用的默认标题颜色。
    public var defaultActionTextColor: UIColor = .systemBlue

    /// 未指定业务样式时，操作按钮使用的默认背景图片。
    public var defaultActionBackgroundImage: UIImage?

    /// 操作按钮圆角。
    public var buttonCornerRadius: CGFloat = 0

    /// 相邻操作按钮之间的间距。
    public var actionSpacing: CGFloat = 10

    /// 操作按钮高度。
    public var actionButtonHeight: CGFloat = 35

    /// 仅显示一个操作按钮时的按钮宽度。
    public var singleActionButtonWidth: CGFloat = 140

    /// 使用横向布局展示操作按钮的最大数量。
    public var maxHorizontalActionCount: Int = 2
}

/// 管理弹窗内容区域的布局参数。
@MainActor
public final class MKAlertLayoutConfig {
    /// 弹窗固定宽度。
    public var alertWidth: CGFloat = 280

    /// 弹窗与安全区域顶部、底部各自保留的最小间距。
    public var minimumVerticalMargin: CGFloat = 25

    /// 弹窗内容相对容器的边距。
    public var contentInsets = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

    /// 标题、正文与自定义内容之间的间距。
    public var contentSpacing: CGFloat = 15
}

/// 管理弹窗背景、边框和阴影。
@MainActor
public final class MKAlertAppearanceConfig {
    /// 弹窗内容背景颜色。
    public var alertBackgroundColor: UIColor? = .systemBackground

    /// 弹窗内容背景图片。
    public var alertBackgroundImage: UIImage?

    /// 弹窗背景相对弹窗内容的扩展距离。
    public var alertBackgroundInset: UIEdgeInsets = .zero

    /// 弹窗圆角。
    public var alertCornerRadius: CGFloat = 0

    /// 弹窗边框宽度。
    public var alertBorderWidth: CGFloat = 0

    /// 弹窗边框颜色。
    public var alertBorderColor: UIColor?

    /// 弹窗渐变边框颜色，至少需要两个颜色；有效时优先于单色边框。
    public var alertBorderColors: [UIColor]?

    /// 弹窗阴影颜色。
    public var alertShadowColor: UIColor?

    /// 弹窗阴影偏移。
    public var alertShadowOffset: CGSize = .zero

    /// 弹窗阴影不透明度，取值范围为 0～1。
    public var alertShadowOpacity: CGFloat = 0

    /// 弹窗阴影模糊半径。
    public var alertShadowRadius: CGFloat = 0

    public init() {}
}

/// 管理弹窗全屏遮罩的模糊与着色参数。
@MainActor
public final class MKAlertOverlayConfig {
    /// 遮罩的模糊半径。
    public var overlayBlurRadius: CGFloat = 6

    /// 遮罩叠加颜色。
    public var overlayTintColor: UIColor = .hexString("#1C1D18")

    /// 遮罩叠加颜色的不透明度。
    public var overlayTintAlpha: CGFloat = 0.6

    /// 遮罩的饱和度。
    public var overlaySaturation: CGFloat = 1.0

    /// 遮罩的缩放因子。
    public var overlayScale: CGFloat = 1.0
}

/// 管理弹窗展示、消失及局部布局更新的动画参数。
@MainActor
public final class MKAlertAnimationConfig {
    /// 弹窗控制器转场持续时间。
    public var transitionDuration: TimeInterval = 0.25

    /// 展示动画开始时弹窗的不透明度。
    public var presentationInitialAlpha: CGFloat = 0.5

    /// 展示动画开始时弹窗的缩放比例。
    public var presentationInitialScale: CGFloat = 1.25

    /// 弹簧动画的阻尼系数。
    public var springDamping: CGFloat = 0.8

    /// 弹簧动画的初始速度。
    public var springInitialVelocity: CGFloat = 0.1

    /// 自定义内容高度变化时的动画持续时间。
    public var customViewHeightAnimationDuration: TimeInterval = 0.2
}

/// 统一持有 `MKAlertController` 的全局分组配置。
/// - Note: 建议在首次创建弹窗前配置。
@MainActor
public enum MKAlertConfig {
    /// 标题与正文文本配置。
    public static let text = MKAlertTextConfig()

    /// 操作按钮配置。
    public static let action = MKAlertActionConfig()

    /// 内容区域布局配置。
    public static let layout = MKAlertLayoutConfig()

    /// 背景、边框与阴影配置。
    public static let appearance = MKAlertAppearanceConfig()

    /// 全屏遮罩配置。
    public static let overlay = MKAlertOverlayConfig()

    /// 转场与局部布局动画配置。
    public static let animation = MKAlertAnimationConfig()
}
