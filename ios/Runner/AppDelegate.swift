import Flutter
import UIKit
import Firebase
import SCSDKLoginKit 

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        FirebaseApp.configure()
        GeneratedPluginRegistrant.register(with: self)
        
        let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
        let messageChannel = FlutterMethodChannel(name: "app.theyap.messagechannel",
                                                  binaryMessenger: controller.binaryMessenger)
        
        messageChannel.setMethodCallHandler({
            (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
            if call.method == "sendMessage" {
                guard let args = call.arguments as? [String: Any],
                      let recipient = args["recipient"] as? String,
                      let body = args["body"] as? String,
                      let files = args["files"] as? [[String: String]] else {
                    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
                    return
                }

                MessageHandler.shared.sendMessage(recipient: recipient, body: body, files: files) { response in
                    result(response)
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        })
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}