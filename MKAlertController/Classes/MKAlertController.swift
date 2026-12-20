import UIKit
import VisualEffectView

/// 居中展示标题、正文、自定义内容与操作按钮。
open class MKAlertController: UIViewController {
    /// 点击遮罩时仅关闭当前弹窗，不触发操作回调。
    public var dismissesOnOverlayTap = false
    public var messageAlignment: NSTextAlignment = .left {
        didSet { alertView?.messageAlignment = messageAlignment }
    }
    /// 接管富文本中的链接点击，不关闭弹窗。未设置时使用系统行为。
    public var linkHandler: ((URL) -> Void)? {
        didSet { alertView?.linkHandler = linkHandler }
    }
    /// 子类可在 super.viewDidLoad() 后向内容视图添加装饰或控件。
    public private(set) var alertView: MKAlertView?

    private let attributedMessage: NSAttributedString?
    private let customView: UIView?
    private var customViewHeight: CGFloat
    private var actions: [MKAlertAction] = []
    private let visualEffectView = VisualEffectView()
    private let transitionAnimator = MKTransitionAnimator()

    public required convenience init(
        title: String? = nil,
        message: String? = nil,
        customView: UIView? = nil,
        customViewHeight: CGFloat = 0
    ) {
        let text = MKAlertConfig.text
        let attributedMessage = message.map {
            NSAttributedString(string: $0, attributes: [.font: text.messageFont, .foregroundColor: text.messageColor])
        }
        self.init(title: title, attributedMessage: attributedMessage, customView: customView, customViewHeight: customViewHeight)
    }

    public required init(
        title: String? = nil,
        attributedMessage: NSAttributedString?,
        customView: UIView? = nil,
        customViewHeight: CGFloat = 0
    ) {
        self.attributedMessage = attributedMessage
        self.customView = customView
        self.customViewHeight = customViewHeight
        super.init(nibName: nil, bundle: nil)
        self.title = title
        modalPresentationStyle = .custom
        transitionAnimator.duration = MKAlertConfig.animation.transitionDuration
        transitionAnimator.delegate = self
        transitioningDelegate = transitionAnimator
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 在加载视图前添加操作。同一实例只添加一次。
    public func add(_ action: MKAlertAction) {
        guard !actions.contains(where: { $0 === action }) else { return }
        actions.append(action)
    }

    public func updateCustomViewHeight(_ height: CGFloat, animated: Bool) {
        guard customView != nil, height > 0, abs(customViewHeight - height) >= 0.5 else { return }
        customViewHeight = height
        alertView?.updateCustomViewHeight(height, animated: animated)
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        configureVisualEffectView()
        let alertView = MKAlertView(
            title: title, attributedMessage: attributedMessage,
            customView: customView, customViewHeight: customViewHeight, actions: actions
        )
        self.alertView = alertView
        alertView.messageAlignment = messageAlignment
        alertView.linkHandler = linkHandler
        alertView.didClickAction = { [weak self] action in
            self?.dismiss(animated: true) { action.performHandler() }
        }
        view.addSubview(alertView)
        alertView.translatesAutoresizingMaskIntoConstraints = false
        let layout = MKAlertConfig.layout
        let safeArea = view.safeAreaLayoutGuide
        let maximumHeight = alertView.heightAnchor.constraint(
            lessThanOrEqualTo: safeArea.heightAnchor,
            constant: -2 * layout.minimumVerticalMargin
        )
        // 优先压缩正文；固定内容本身过高时允许突破边距，避免必需约束冲突。
        maximumHeight.priority = UILayoutPriority(999)
        NSLayoutConstraint.activate([
            alertView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            alertView.centerYAnchor.constraint(equalTo: safeArea.centerYAnchor),
            alertView.widthAnchor.constraint(equalToConstant: layout.alertWidth),
            maximumHeight
        ])
    }
}

private extension MKAlertController {
    /// 配置全屏模糊背景。
    func configureVisualEffectView() {
        let overlay = MKAlertConfig.overlay
        visualEffectView.blurRadius = overlay.overlayBlurRadius
        visualEffectView.colorTint = overlay.overlayTintColor
        visualEffectView.colorTintAlpha = overlay.overlayTintAlpha
        // CocoaPods 目前仍解析到 VisualEffectView 5.0，该版本没有 saturation。
        let effectView = visualEffectView as NSObject
        if effectView.responds(to: Selector(("setSaturation:"))) {
            effectView.setValue(overlay.overlaySaturation, forKey: "saturation")
        }
        visualEffectView.scale = overlay.overlayScale
        visualEffectView.isUserInteractionEnabled = true
        visualEffectView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(overlayTapped)))
        view.addSubview(visualEffectView)
        visualEffectView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            visualEffectView.topAnchor.constraint(equalTo: view.topAnchor),
            visualEffectView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            visualEffectView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            visualEffectView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    @objc func overlayTapped() {
        guard dismissesOnOverlayTap else { return }
        dismiss(animated: true)
    }
}

// MARK: - MKTransitionAnimatorDelegate

extension MKAlertController: MKTransitionAnimatorDelegate {
    /// 执行弹窗展示动画。
    public func present(
        _ animator: MKTransitionAnimator,
        transitionContext: UIViewControllerContextTransitioning
    ) {
        guard let toView = transitionContext.view(forKey: .to), let alertView else {
            transitionContext.completeTransition(false)
            return
        }

        let containerView = transitionContext.containerView
        let animation = MKAlertConfig.animation
        containerView.addSubview(toView)
        toView.layoutIfNeeded()
        visualEffectView.alpha = 0
        alertView.alpha = animation.presentationInitialAlpha
        alertView.transform = CGAffineTransform(
            scaleX: animation.presentationInitialScale,
            y: animation.presentationInitialScale
        )

        UIView.animate(
            withDuration: animator.transitionDuration(using: transitionContext),
            delay: 0,
            usingSpringWithDamping: animation.springDamping,
            initialSpringVelocity: animation.springInitialVelocity,
            options: .curveEaseIn
        ) {
            self.visualEffectView.alpha = 1
            alertView.alpha = 1
            alertView.transform = .identity
        } completion: { _ in
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }

    /// 执行弹窗消失动画。
    public func dismiss(
        _ animator: MKTransitionAnimator,
        transitionContext: UIViewControllerContextTransitioning
    ) {
        let animation = MKAlertConfig.animation
        UIView.animate(
            withDuration: animator.transitionDuration(using: transitionContext),
            delay: 0,
            usingSpringWithDamping: animation.springDamping,
            initialSpringVelocity: animation.springInitialVelocity,
            options: .curveEaseIn
        ) {
            self.visualEffectView.alpha = 0
            self.alertView?.alpha = 0
        } completion: { _ in
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }
}
