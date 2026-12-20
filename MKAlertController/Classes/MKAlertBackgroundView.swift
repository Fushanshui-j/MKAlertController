import MKExtensions
import UIKit
import SnapKit

/// 统一渲染弹窗背景图片、圆角、边框和阴影的背景视图。
public final class MKAlertBackgroundView: UIView {

    /// 当前背景使用的外观配置。
    private let appearance: MKAlertAppearanceConfig

    /// 承载外部阴影，避免圆角裁剪同时裁掉阴影。
    private let backgroundShadowView = UIView()

    /// 承载背景颜色、圆角、边框及图片裁剪。
    private let backgroundContainerView = UIView()

    /// 显示弹窗背景图片。
    private let backgroundImageView = UIImageView()

    /// 使用指定外观配置创建弹窗背景。
    /// - Parameter appearance: 背景图片、圆角、边框、阴影及扩展间距配置。
    public init(appearance: MKAlertAppearanceConfig = MKAlertConfig.appearance) {
        self.appearance = appearance
        super.init(frame: .zero)
        setupUI()
    }

    /// Storyboard 和 Xib 初始化不属于该视图支持的创建方式。
    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 根据最终布局尺寸刷新阴影路径。
    public override func layoutSubviews() {
        super.layoutSubviews()
        updateBackgroundShadowPath()
    }
}

// MARK: - UI

private extension MKAlertBackgroundView {

    /// 创建阴影层、裁剪层和背景图片层。
    func setupUI() {
        backgroundColor = .clear
        isUserInteractionEnabled = false

        configureBackgroundHierarchy()
        configureBorder()
        configureShadow()
    }

    /// 创建背景视图层级，并根据外观配置扩展整个背景区域。
    func configureBackgroundHierarchy() {
        let backgroundInset = appearance.alertBackgroundInset

        backgroundShadowView.backgroundColor = .clear
        addSubview(backgroundShadowView)
        backgroundShadowView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(-backgroundInset.top)
            make.bottom.equalToSuperview().offset(backgroundInset.bottom)
            make.leading.equalToSuperview().offset(-backgroundInset.left)
            make.trailing.equalToSuperview().offset(backgroundInset.right)
        }

        backgroundContainerView.backgroundColor = appearance.alertBackgroundColor
        backgroundContainerView.layer.cornerRadius = appearance.alertCornerRadius
        backgroundContainerView.layer.masksToBounds = true
        backgroundShadowView.addSubview(backgroundContainerView)
        backgroundContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        backgroundImageView.image = appearance.alertBackgroundImage
        backgroundImageView.contentMode = .scaleToFill
        backgroundContainerView.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    /// 根据配置应用单色边框或从上到下的渐变边框。
    func configureBorder() {
        if let borderColors = appearance.alertBorderColors,
           borderColors.count >= 2 {
            backgroundContainerView.layer.borderWidth = 0
            backgroundContainerView.setLinearGradientBorder(
                colors: borderColors,
                direction: .topToBottom,
                lineWidth: appearance.alertBorderWidth,
                cornerRadius: appearance.alertCornerRadius
            )
        } else {
            backgroundContainerView.layer.borderColor = appearance.alertBorderColor?.cgColor
            backgroundContainerView.layer.borderWidth = appearance.alertBorderWidth
        }
    }

    /// 将阴影配置应用到不会裁剪内容的外层视图。
    func configureShadow() {
        backgroundShadowView.layer.shadowColor = appearance.alertShadowColor?.cgColor
        backgroundShadowView.layer.shadowOffset = appearance.alertShadowOffset
        backgroundShadowView.layer.shadowOpacity = Float(appearance.alertShadowOpacity)
        backgroundShadowView.layer.shadowRadius = appearance.alertShadowRadius
        backgroundShadowView.layer.masksToBounds = false
    }

    /// 根据背景层实际尺寸生成圆角阴影路径。
    func updateBackgroundShadowPath() {
        let shadowPath = UIBezierPath(
            roundedRect: backgroundShadowView.bounds,
            cornerRadius: appearance.alertCornerRadius
        )
        backgroundShadowView.layer.shadowPath = shadowPath.cgPath
    }
}
