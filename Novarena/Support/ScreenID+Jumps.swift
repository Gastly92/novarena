import ScreenJumps

/// UI tests jump between the screens
/// within one launch (`ScreenHost`'s
/// `screenJumps`). Apart from `ScreenID`,
/// which UI tests compile too, without
/// the app's package.
extension ScreenID: Jumpable {}
