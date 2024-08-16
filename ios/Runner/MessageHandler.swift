import UIKit
import MessageUI

@objc public class MessageHandler: NSObject, MFMessageComposeViewControllerDelegate {
    @objc public static let shared = MessageHandler()
    private override init() {}

    @objc public func sendMessage(recipient: String, body: String, files: [[String: String]], completion: @escaping (String) -> Void) {
        if MFMessageComposeViewController.canSendText() && MFMessageComposeViewController.canSendAttachments() {
            let controller = MFMessageComposeViewController()
            controller.body = body
            controller.recipients = [recipient]
            controller.messageComposeDelegate = self

            for file in files {
                if let path = file["path"], let url = URL(string: path) {
                    do {
                        let data = try Data(contentsOf: url)
                        let filename = file["name"] ?? "attachment"
                        let mimeType = file["mimeType"] ?? "application/octet-stream"
                        controller.addAttachmentData(data, typeIdentifier: mimeType, filename: filename)
                    } catch {
                        print("Error adding attachment: \(error)")
                    }
                }
            }

            if let rootViewController = UIApplication.shared.windows.first?.rootViewController {
                rootViewController.present(controller, animated: true, completion: nil)
            }

            self.completionHandler = completion
        } else {
            completion("failed")
        }
    }

    private var completionHandler: ((String) -> Void)?

    public func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
        controller.dismiss(animated: true, completion: nil)

        switch result {
        case .sent:
            completionHandler?("success")
        case .cancelled:
            completionHandler?("dismissed")
        case .failed:
            completionHandler?("failed")
        @unknown default:
            completionHandler?("unknown")
        }

        completionHandler = nil
    }
}