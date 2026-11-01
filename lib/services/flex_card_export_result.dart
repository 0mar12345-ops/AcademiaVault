/// Outcome of a Flex Card download/share action, used to drive user-facing
/// messaging without the UI needing to know which platform branch ran.
enum FlexCardActionResult {
  /// The PNG was saved/downloaded successfully.
  downloaded,

  /// The native share sheet was invoked (result may still be a user cancel —
  /// that's not distinguishable from "shared" without over-promising).
  shared,

  /// Native sharing isn't available on this browser/platform, so we silently
  /// downloaded the image instead. The UI should explain this to the user.
  sharedUnsupportedFallbackDownloaded,

  /// Something went wrong (e.g. the card wasn't rendered yet).
  error,
}
