import MKImageTitleButton
import SnapKit
import UIKit

/// 弹窗内容容器。标题始终在内容区内水平居中。
public final class MKAlertView: UIView {
    /// 供外部添加尾部控件时限制标题宽度，不影响正文和自定义内容。
    public var titleTrailingAnchor: NSLayoutXAxisAnchor { titleLabel.trailingAnchor }

    var messageAlignment: NSTextAlignment {
        get { messageView.textAlignment }
        set { messageView.textAlignment = newValue }
    }
    var linkHandler: ((URL) -> Void)?
    var didClickAction: ((MKAlertAction) -> Void)?

    private let titleLabel = UILabel()
    private let messageView = UITextView()
    private let contentStackView = UIStackView()
    private let actionStackView = UIStackView()
    private let alertActions: [MKAlertAction]
    private let customView: UIView?

    init(title: String?, attributedMessage: NSAttributedString?, customView: UIView?,
         customViewHeight: CGFloat, actions: [MKAlertAction]) {
        self.customView = customView
        alertActions = actions
        super.init(frame: .zero)

        let background = MKAlertBackgroundView()
        addSubview(background)
        background.snp.makeConstraints { $0.edges.equalToSuperview() }

        let layout = MKAlertConfig.layout
        let insets = layout.contentInsets
        contentStackView.axis = .vertical
        contentStackView.spacing = layout.contentSpacing
        contentStackView.alignment = .center
        addSubview(contentStackView)
        contentStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(insets.top)
            make.leading.equalToSuperview().inset(insets.left)
            make.trailing.equalToSuperview().inset(insets.right)
        }

        titleLabel.text = title
        titleLabel.isHidden = title?.isEmpty != false
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center
        titleLabel.font = MKAlertConfig.text.titleFont
        titleLabel.textColor = MKAlertConfig.text.titleColor
        titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        contentStackView.addArrangedSubview(titleLabel)

        if let attributedMessage, attributedMessage.length > 0 {
            messageView.backgroundColor = .clear
            messageView.isEditable = false
            messageView.isScrollEnabled = true
            messageView.alwaysBounceVertical = false
            messageView.showsVerticalScrollIndicator = true
            messageView.textContainerInset = .zero
            messageView.textContainer.lineFragmentPadding = 0
            messageView.linkTextAttributes = [:]
            messageView.attributedText = attributedMessage
            messageView.delegate = self
            contentStackView.addArrangedSubview(messageView)
            let width = layout.alertWidth - insets.left - insets.right
            let size = messageView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
            messageView.snp.makeConstraints { make in
                make.width.equalToSuperview()
                make.height.greaterThanOrEqualTo(20)
                // 优先显示完整正文，达到弹窗高度上限后仅正文滚动。
                make.height.equalTo(ceil(size.height)).priority(998)
            }
        }
        if let customView {
            contentStackView.addArrangedSubview(customView)
            customView.snp.makeConstraints { make in
                make.width.equalToSuperview()
                make.height.equalTo(customViewHeight)
            }
        }
        configureActionStackView()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateCustomViewHeight(_ height: CGFloat, animated: Bool) {
        customView?.snp.updateConstraints { $0.height.equalTo(height) }
        let duration = animated ? MKAlertConfig.animation.customViewHeightAnimationDuration : 0
        UIView.animate(withDuration: duration) { self.superview?.layoutIfNeeded() }
    }
}

extension MKAlertView: UITextViewDelegate {
    @available(iOS 17.0, *)
    public func textView(_ textView: UITextView, primaryActionFor textItem: UITextItem,
                         defaultAction: UIAction) -> UIAction? {
        guard case let .link(url) = textItem.content, let linkHandler else { return defaultAction }
        return UIAction { _ in linkHandler(url) }
    }

    @available(iOS, introduced: 10.0, deprecated: 17.0)
    public func textView(_ textView: UITextView, shouldInteractWith URL: URL,
                         in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        guard let linkHandler else { return true }
        if interaction == .invokeDefaultAction { linkHandler(URL) }
        return false
    }
}

private extension MKAlertView {
    /// 创建操作按钮容器及按钮。
    func configureActionStackView() {
        let actionConfig = MKAlertConfig.action
        let layout = MKAlertConfig.layout

        // 完整自定义视图可以自行承载交互；没有操作项时直接闭合内容区，避免保留空按钮区域。
        guard !alertActions.isEmpty else {
            contentStackView.snp.makeConstraints { make in
                make.bottom.equalToSuperview().offset(-layout.contentInsets.bottom)
            }
            return
        }

        actionStackView.axis = alertActions.count > actionConfig.maxHorizontalActionCount ? .vertical : .horizontal
        actionStackView.spacing = actionConfig.actionSpacing
        actionStackView.alignment = .fill
        actionStackView.distribution = .fillEqually
        actionStackView.backgroundColor = .clear
        addSubview(actionStackView)
        actionStackView.snp.makeConstraints { make in
            make.top.equalTo(contentStackView.snp.bottom).offset(layout.contentInsets.top)
            make.bottom.equalToSuperview().offset(-layout.contentInsets.bottom)
            if alertActions.count > 1 {
                make.leading.equalToSuperview().offset(layout.contentInsets.left)
                make.trailing.equalToSuperview().offset(-layout.contentInsets.right)
            } else {
                make.width.equalTo(actionConfig.singleActionButtonWidth)
                make.centerX.equalToSuperview()
            }
        }

        alertActions.enumerated().forEach { index, action in
            let button = makeActionButton(for: action)
            button.tag = index
            actionStackView.addArrangedSubview(button)
            button.snp.makeConstraints { make in
                make.height.equalTo(actionConfig.actionButtonHeight)
            }
        }
    }

    /// 根据操作模型创建按钮。
    /// - Parameter action: 按钮对应的操作模型。
    /// - Returns: 完成样式和事件绑定的按钮。
    func makeActionButton(for action: MKAlertAction) -> UIButton {
        let button = MKImageTitleButton(imagePlacement: .leading, imagePadding: 0)
        button.layer.cornerRadius = MKAlertConfig.action.buttonCornerRadius
        button.layer.masksToBounds = true
        button.titleLabel?.font = action.font
        button.setTitleColor(action.color, for: .normal)
        if let attributedTitle = action.attributedTitle {
            button.setAttributedTitle(attributedTitle, for: .normal)
        } else {
            button.setTitle(action.title, for: .normal)
        }
        button.setBackgroundImage(action.backgroundImage, for: .normal)
        button.addTarget(self, action: #selector(actionButtonClick(_:)), for: .touchUpInside)
        button.addTarget(self, action: #selector(suppressButtonHighlight(_:)), for: .allTouchEvents)
        return button
    }
}

// MARK: - Actions

private extension MKAlertView {
    /// 将按钮点击映射回对应操作模型。
    /// - Parameter button: 被点击的操作按钮。
    @objc func actionButtonClick(_ button: UIButton) {
        guard alertActions.indices.contains(button.tag) else { return }
        didClickAction?(alertActions[button.tag])
    }

    /// 保持操作按钮在触摸过程中不显示系统高亮效果。
    /// - Parameter button: 正在接收触摸事件的按钮。
    @objc func suppressButtonHighlight(_ button: UIButton) {
        button.isHighlighted = false
    }
}
