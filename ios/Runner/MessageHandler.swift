import UIKit
import MessageUI

@objc public class MessageHandler: NSObject, MFMessageComposeViewControllerDelegate {
    @objc public static let shared = MessageHandler()
    private override init() {}
    
    @objc public func sendMessage(recipient: String, body: String, completion: @escaping (String) -> Void) {
        if MFMessageComposeViewController.canSendText() {
            let controller = MFMessageComposeViewController()
            controller.body = body
            controller.recipients = [recipient]
            controller.messageComposeDelegate = self
            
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
