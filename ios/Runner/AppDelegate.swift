import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Google Maps key (Maps SDK for iOS, restricted to com.drycleanpe.app).
    // Set GMSApiKey in Info.plist.
    let mapsKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String
    if let key = mapsKey {
      GMSServices.provideAPIKey(key)
    }
    GeneratedPluginRegistrant.register(with: self)

    // Places search (PlacesService): the same key + bundle id, which Google
    // needs to accept an iOS-restricted key over REST.
    if let controller = window?.rootViewController as? FlutterViewController {
      FlutterMethodChannel(name: "drycleanpe/maps", binaryMessenger: controller.binaryMessenger)
        .setMethodCallHandler { call, result in
          if call.method == "config" {
            result([
              "key": mapsKey as Any,
              "iosBundle": Bundle.main.bundleIdentifier as Any,
            ])
          } else {
            result(FlutterMethodNotImplemented)
          }
        }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
