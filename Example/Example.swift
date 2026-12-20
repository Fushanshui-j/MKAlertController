import MKAlertController
import UIKit

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        MKAlertConfig.appearance.alertCornerRadius = 20
        let window = UIWindow(windowScene: scene)
        window.rootViewController = MKExampleController()
        window.makeKeyAndVisible()
        self.window = window
    }
}

final class MKExampleController: UIViewController {
    private let result = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        let confirm = UIAction(title: "确认操作") { [weak self] _ in self?.showConfirmation() }
        let link = UIAction(title: "查看链接和自定义内容") { [weak self] _ in self?.showLink() }
        stack.addArrangedSubview(UIButton(configuration: .filled(), primaryAction: confirm))
        stack.addArrangedSubview(UIButton(configuration: .tinted(), primaryAction: link))
        stack.addArrangedSubview(result)
    }

    private func showConfirmation() {
        let alert = MKAlertController(title: "保存草稿？", message: "点击遮罩不会关闭此弹窗。")
        alert.messageAlignment = .center
        for title in ["取消", "保存"] {
            alert.add(MKAlertAction(title: title) { [weak self] action in
                self?.result.text = action.title
            })
        }
        present(alert, animated: true)
    }

    private func showLink() {
        let label = UILabel()
        label.textAlignment = .center
        label.text = "点击遮罩即可关闭"
        let message = NSAttributedString(string: "查看示例网址", attributes: [
            .link: URL(string: "https://example.com")!,
            .foregroundColor: UIColor.link, .font: UIFont.systemFont(ofSize: 15)
        ])
        let alert = MKAlertController(title: "链接示例", attributedMessage: message,
                                      customView: label, customViewHeight: 30)
        alert.messageAlignment = .center
        alert.dismissesOnOverlayTap = true
        alert.linkHandler = { [weak label] url in label?.text = url.host }
        present(alert, animated: true)
    }
}
