import Flutter
import UIKit

public class SnapchatSharePlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "snapchat_share", binaryMessenger: registrar.messenger())
    let instance = SnapchatSharePlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "shareImageToSnapchat" {
      if let args = call.arguments as? [String: Any],
         let imagePath = args["imagePath"] as? String {
        shareImageToSnapchat(imagePath: imagePath, result: result)
      } else {
        result(FlutterError(code: "INVALID_ARGUMENT", message: "Image path is required", details: nil))
      }
    } else {
      result(FlutterMethodNotImplemented)
    }
  }

  private func shareImageToSnapchat(imagePath: String, result: @escaping FlutterResult) {
    guard let image = UIImage(contentsOfFile: imagePath) else {
      result(FlutterError(code: "INVALID_IMAGE", message: "Could not load image from path", details: nil))
      return
    }

    let objectsToShare: [Any] = [image]

    let activityVC = UIActivityViewController(activityItems: objectsToShare, applicationActivities: nil)
    let excludeActivities: [UIActivity.ActivityType] = [
      .airDrop, .assignToContact, .addToReadingList, 
      .copyToPasteboard, .markupAsPDF, .openInIBooks,
      .postToFacebook, .postToFlickr, .postToTencentWeibo,
      .postToTwitter, .postToVimeo, .postToWeibo,
      .print, .saveToCameraRoll,.print,
      .message, .mail,
    ]

    activityVC.excludedActivityTypes = excludeActivities

    if let rootViewController = UIApplication.shared.windows.first?.rootViewController {
      rootViewController.present(activityVC, animated: true, completion: nil)
      result(nil)
    } else {
      result(FlutterError(code: "NO_ROOTVC", message: "No root view controller found", details: nil))
    }
  }
}
