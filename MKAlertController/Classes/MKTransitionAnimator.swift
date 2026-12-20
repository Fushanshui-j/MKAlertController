import UIKit

/// 接收自定义控制器展示与消失的转场回调。
@MainActor
public protocol MKTransitionAnimatorDelegate: AnyObject {
    /// 执行控制器展示动画。
    /// - Parameters:
    ///   - animator: 当前转场动画对象。
    ///   - transitionContext: UIKit 提供的转场上下文。
    func present(
        _ animator: MKTransitionAnimator,
        transitionContext: UIViewControllerContextTransitioning
    )

    /// 执行控制器消失动画。
    /// - Parameters:
    ///   - animator: 当前转场动画对象。
    ///   - transitionContext: UIKit 提供的转场上下文。
    func dismiss(
        _ animator: MKTransitionAnimator,
        transitionContext: UIViewControllerContextTransitioning
    )
}

/// 将 UIKit 的转场协议转发给业务控制器处理的动画对象。
@MainActor
public final class MKTransitionAnimator: NSObject, UIViewControllerTransitioningDelegate, UIViewControllerAnimatedTransitioning {
    /// 动画过渡持续时间，默认 0.25 秒。
    public var duration: TimeInterval = 0.25

    /// 自定义转场回调接收者。
    public weak var delegate: MKTransitionAnimatorDelegate?

    /// 当前是否正在执行展示动画。
    public private(set) var presenting = false

    /// 返回控制器展示时使用的动画对象。
    public func animationController(
        forPresented presented: UIViewController,
        presenting: UIViewController,
        source: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        self.presenting = true
        return self
    }

    /// 返回控制器消失时使用的动画对象。
    public func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        presenting = false
        return self
    }

    /// 返回当前转场动画的持续时间。
    public func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        duration
    }

    /// 根据当前转场方向通知代理执行动画。
    public func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard transitionContext.isAnimated, let delegate else {
            if presenting, let view = transitionContext.view(forKey: .to) {
                transitionContext.containerView.addSubview(view)
            }
            transitionContext.completeTransition(true)
            return
        }

        if presenting {
            delegate.present(self, transitionContext: transitionContext)
        } else {
            delegate.dismiss(self, transitionContext: transitionContext)
        }
    }
}
