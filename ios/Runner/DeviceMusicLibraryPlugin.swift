import Flutter
import MediaPlayer

final class DeviceMusicLibraryPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "playz/local_music", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(DeviceMusicLibraryPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "checkMusicAccess" || call.method == "requestMusicAccess" else {
      result(FlutterMethodNotImplemented)
      return
    }

    let status = MPMediaLibrary.authorizationStatus()
    NSLog("PlayZ music-library access status: %ld", status.rawValue)
    if call.method == "checkMusicAccess" {
      result(status == .authorized ? loadLibrary() : emptyLibraryAccess())
      return
    }

    switch status {
    case .authorized:
      result(loadLibrary())
    case .notDetermined:
      MPMediaLibrary.requestAuthorization { status in
        DispatchQueue.main.async {
          if status == .authorized {
            result(self.loadLibrary())
          } else {
            result(self.emptyLibraryAccess())
          }
        }
      }
    case .denied, .restricted:
      result(emptyLibraryAccess())
    @unknown default:
      result(emptyLibraryAccess())
    }
  }

  private func emptyLibraryAccess() -> [String: Any] {
    return ["permissionGranted": false, "tracks": []]
  }

  private func loadLibrary() -> [String: Any] {
    let query = MPMediaQuery.songs()
    let tracks: [[String: String]] = (query.items ?? []).compactMap { item in
      guard let assetURL = item.value(forProperty: MPMediaItemPropertyAssetURL) as? URL else {
        return nil
      }
      return [
        "id": String(item.persistentID),
        "title": (item.value(forProperty: MPMediaItemPropertyTitle) as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Unknown title",
        "artist": (item.value(forProperty: MPMediaItemPropertyArtist) as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Unknown artist",
        "album": (item.value(forProperty: MPMediaItemPropertyAlbumTitle) as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Unknown album",
        "uri": assetURL.absoluteString,
      ]
    }
    NSLog("PlayZ loaded %ld local music-library tracks", tracks.count)
    return ["permissionGranted": true, "tracks": tracks]
  }
}
