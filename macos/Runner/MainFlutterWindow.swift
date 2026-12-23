import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    // Arayüz telefon oranına göre tasarlandı; pencere dikey açılır.
    self.setContentSize(NSSize(width: 480, height: 820))
    self.contentMinSize = NSSize(width: 400, height: 640)
    self.center()
    // Kullanıcının verdiği boyut ve konum sonraki açılışta korunur.
    self.setFrameAutosaveName("KazaTakipMainWindow")

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
