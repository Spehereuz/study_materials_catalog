import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Вікно завжди відкривається з типовим розміром, без відновлення кадру.
    self.isRestorable = false
    self.contentMinSize = NSSize(width: 600, height: 500)
    self.setContentSize(NSSize(width: 1280, height: 800))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    // Заголовок вікна задає Dart-код за конфігурацією середовища
    // (APP_NAME у config/dev.json або config/prod.json).
    let windowChannel = FlutterMethodChannel(
      name: "study_materials_catalog/window",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    windowChannel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "setTitle", let title = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.title = title
      result(nil)
    }

    super.awakeFromNib()
  }
}
