import MKAlertController
import UIKit
import XCTest

final class MKAlertLayoutTests: XCTestCase {
    @MainActor
    func testShortMessageFitsWithoutScrolling() throws {
        let alert = MKAlertController(title: "Title", message: "Short message")
        alert.view.frame = CGRect(x: 0, y: 0, width: 390, height: 640)
        alert.view.layoutIfNeeded()
        let panel = try XCTUnwrap(alert.alertView)
        let text = try messageView(in: panel)
        XCTAssertLessThan(panel.bounds.height, 590)
        XCTAssertGreaterThanOrEqual(text.bounds.height, 20)
        XCTAssertLessThanOrEqual(text.contentSize.height, text.bounds.height + 0.5)
        XCTAssertFalse(text.alwaysBounceVertical)
    }

    @MainActor
    func testMessageOnlyScrollsWhenAvailableHeightShrinks() throws {
        let layout = MKAlertConfig.layout
        let originalMargin = layout.minimumVerticalMargin
        defer { layout.minimumVerticalMargin = originalMargin }
        layout.minimumVerticalMargin = 40
        let message = Array(repeating: "Check this link • 详情", count: 6).joined(separator: "\n")
        let alert = MKAlertController(title: "Title", message: message)
        alert.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        alert.view.layoutIfNeeded()
        let panel = try XCTUnwrap(alert.alertView)
        let text = try messageView(in: panel)
        let fullHeight = panel.bounds.height
        let insets = alert.view.safeAreaInsets
        let threshold = fullHeight + insets.top + insets.bottom + 80
        for delta: CGFloat in [0, -30, 30] {
            alert.view.frame.size.height = threshold + delta
            alert.view.layoutIfNeeded()
            XCTAssertEqual(panel.bounds.height, fullHeight + min(0, delta), accuracy: 0.5)
            XCTAssertEqual(text.contentSize.height > text.bounds.height + 0.5, delta < 0)
        }
    }

    @MainActor
    func testLongMessageScrollsBetweenFixedContentAndActions() throws {
        let custom = UIView()
        let message = NSAttributedString(string: String(repeating: "Long message\n", count: 100),
                                         attributes: [.font: UIFont.systemFont(ofSize: 16)])
        let alert = MKAlertController(title: "Title", attributedMessage: message, customView: custom, customViewHeight: 60)
        alert.add(MKAlertAction(title: "OK"))
        alert.additionalSafeAreaInsets = UIEdgeInsets(top: 47, left: 0, bottom: 34, right: 0)
        alert.loadViewIfNeeded()
        let panel = try XCTUnwrap(alert.alertView)
        let text = try messageView(in: panel)
        let title = try XCTUnwrap(text.superview?.subviews.compactMap { $0 as? UILabel }.first)
        let button = try XCTUnwrap(panel.subviews.flatMap(\.subviews).compactMap { $0 as? UIButton }.first)
        for height: CGFloat in [844, 440, 844] {
            alert.view.frame = CGRect(x: 0, y: 0, width: 390, height: height)
            alert.view.layoutIfNeeded()
            let safeArea = alert.view.safeAreaLayoutGuide.layoutFrame
            XCTAssertEqual(panel.frame.minY, safeArea.minY + 25, accuracy: 0.5)
            XCTAssertEqual(panel.frame.maxY, safeArea.maxY - 25, accuracy: 0.5)
            XCTAssertEqual(custom.bounds.height, 60)
            XCTAssertEqual(button.bounds.height, MKAlertConfig.action.actionButtonHeight)
            XCTAssertGreaterThanOrEqual(title.bounds.height, title.font.lineHeight - 0.5)
            XCTAssertTrue(text.isScrollEnabled)
            XCTAssertGreaterThan(text.contentSize.height, text.bounds.height)
            let fixed = [title.frame, custom.frame, button.frame]
            text.setContentOffset(CGPoint(x: 0, y: text.contentSize.height - text.bounds.height), animated: false)
            alert.view.layoutIfNeeded()
            XCTAssertGreaterThan(text.contentOffset.y, 0)
            XCTAssertEqual([title.frame, custom.frame, button.frame], fixed)
        }
        let before = text.bounds.height
        alert.updateCustomViewHeight(90, animated: false)
        XCTAssertEqual(text.bounds.height, before - 30, accuracy: 0.5)
    }

    @MainActor
    private func messageView(in panel: UIView) throws -> UITextView {
        try XCTUnwrap(panel.subviews.flatMap(\.subviews).compactMap { $0 as? UITextView }.first)
    }
}
