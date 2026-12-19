import Flutter
import MediaPlayer

final class DeviceMusicLibraryPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "playz/local_music", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(DeviceMusicLibraryPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "checkMusicAccess" || call.method == "requestMusicAccess" || call.method == "loadArtwork" else {
      result(FlutterMethodNotImplemented)
      return
    }

    let status = MPMediaLibrary.authorizationStatus()
    NSLog("PlayZ music-library access status: %ld", status.rawValue)
    if call.method == "loadArtwork" {
      let id = (call.arguments as? [String: Any])?["id"] as? String
      result(id.flatMap { loadArtwork(trackId: $0) })
      return
    }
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
        "artworkId": String(item.persistentID),
        "dateAdded": ((item.value(forProperty: MPMediaItemPropertyDateAdded) as? Date)?.timeIntervalSince1970 ?? 0) * 1000,
        "uri": assetURL.absoluteString,
      ]
    }
    NSLog("PlayZ loaded %ld local music-library tracks", tracks.count)
    return ["permissionGranted": true, "tracks": tracks]
  }

  private func loadArtwork(trackId: String) -> FlutterStandardTypedData? {
    guard let persistentID = UInt64(trackId) else { return nil }
    let query = MPMediaQuery.songs()
    let predicate = MPMediaPropertyPredicate(value: NSNumber(value: persistentID), forProperty: MPMediaItemPropertyPersistentID)
    query.addFilterPredicate(predicate)
    guard let artwork = query.items?.first?.artwork,
          let image = artwork.image(at: CGSize(width: 600, height: 600)),
          let data = image.jpegData(compressionQuality: 0.9) else { return nil }
    return FlutterStandardTypedData(bytes: data)
  }
}
