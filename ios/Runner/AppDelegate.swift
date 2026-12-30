import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var music: AVAudioPlayer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BykovGameAudio") else { return }
    let audio = FlutterMethodChannel(name: "bykov/game_audio", binaryMessenger: registrar.messenger())
    audio.setMethodCallHandler { [weak self] call, reply in
      guard call.method == "loop", let self = self else { reply(FlutterMethodNotImplemented); return }
      guard let path = call.arguments as? String else {
        self.music?.pause()
        reply(nil)
        return
      }
      do {
        if self.music == nil {
          let key = FlutterDartProject.lookupKey(forAsset: path)
          guard let url = Bundle.main.url(forResource: key, withExtension: nil) else {
            reply(FlutterError(code: "music", message: "Asset unavailable", details: nil))
            return
          }
          try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
          let player = try AVAudioPlayer(contentsOf: url)
          player.numberOfLoops = -1
          player.volume = 0.26
          self.music = player
        }
        if self.music?.play() == true { reply(nil) }
        else { reply(FlutterError(code: "music", message: "Playback unavailable", details: nil)) }
      } catch {
        reply(FlutterError(code: "music", message: error.localizedDescription, details: nil))
      }
    }
  }
}
