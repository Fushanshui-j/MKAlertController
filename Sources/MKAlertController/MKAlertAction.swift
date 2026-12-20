import UIKit

/// 弹窗操作。仅在点击对应按钮且弹窗消失后执行回调。
@MainActor
public final class MKAlertAction {
    public var font = MKAlertConfig.action.defaultActionTextFont
    public var color = MKAlertConfig.action.defaultActionTextColor
    public var backgroundImage = MKAlertConfig.action.defaultActionBackgroundImage
    public let title: String?
    public let attributedTitle: NSAttributedString?
    private let handler: ((MKAlertAction) -> Void)?

    public init(title: String, handler: ((MKAlertAction) -> Void)? = nil) {
        self.title = title
        attributedTitle = nil
        self.handler = handler
    }

    public init(attributedTitle: NSAttributedString, handler: ((MKAlertAction) -> Void)? = nil) {
        title = nil
        self.attributedTitle = attributedTitle
        self.handler = handler
    }

    func performHandler() {
        handler?(self)
    }
}
