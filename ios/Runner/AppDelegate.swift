import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    let appLauncherChannel = FlutterMethodChannel(name: "com.example.hk_member_allinone/app_launcher",
                                                   binaryMessenger: controller.binaryMessenger)
    
    appLauncherChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      if call.method == "launchApp" {
        guard let args = call.arguments as? [String: Any],
              let urlScheme = args["urlScheme"] as? String else {
          result(FlutterError(code: "INVALID_ARGUMENT",
                            message: "URL scheme is null",
                            details: nil))
          return
        }
        
        let launched = self.launchAppByURLScheme(urlScheme: urlScheme)
        result(launched)
      } else if call.method == "isAppInstalled" {
        guard let args = call.arguments as? [String: Any],
              let urlScheme = args["urlScheme"] as? String else {
          result(FlutterError(code: "INVALID_ARGUMENT",
                            message: "URL scheme is null",
                            details: nil))
          return
        }
        
        let installed = self.isAppInstalled(urlScheme: urlScheme)
        result(installed)
      } else {
        result(FlutterMethodNotImplemented)
      }
    })
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func launchAppByURLScheme(urlScheme: String) -> Bool {
    guard let url = URL(string: urlScheme) else {
      return false
    }
    
    if UIApplication.shared.canOpenURL(url) {
      UIApplication.shared.open(url, options: [:], completionHandler: nil)
      return true
    }
    
    return false
  }
  
  private func isAppInstalled(urlScheme: String) -> Bool {
    guard let url = URL(string: urlScheme) else {
      return false
    }
    
    return UIApplication.shared.canOpenURL(url)
  }
}
