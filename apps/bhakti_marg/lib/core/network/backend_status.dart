/// Tracks whether Firebase was initialised successfully. When it is not
/// (e.g. `flutterfire configure` has not been run yet) the app runs fully
/// offline using bundled seed content and on-device storage.
class BackendStatus {
  BackendStatus({required this.firebaseReady});
  final bool firebaseReady;
}
