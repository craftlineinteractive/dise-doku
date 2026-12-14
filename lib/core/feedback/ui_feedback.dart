/// Sound + haptic hook used by every interactive widget.
///
/// Widgets never talk to audio or haptics directly — they call
/// `ref.read(uiFeedbackProvider)`. The app swaps the default no-op for
/// [HapticUiFeedback], which calls platform haptics only when the setting is
/// on.
abstract interface class UiFeedback {
  void tap();
  void success();
  void error();
  void pop();
  void toggle();
  void dialogOpen();
  void dialogClose();

  /// A light tick, for example one die of the finish hop.
  void selectionClick();

  /// A small bump, for example a placed die.
  void lightImpact();

  /// A medium bump, for example a match.
  void mediumImpact();

  /// A strong success bump, for example the last die of the finish hop.
  void heavyImpact();
}

/// Default implementation: silently does nothing.
class NoopUiFeedback implements UiFeedback {
  const NoopUiFeedback();

  @override
  void tap() {}

  @override
  void success() {}

  @override
  void error() {}

  @override
  void pop() {}

  @override
  void toggle() {}

  @override
  void dialogOpen() {}

  @override
  void dialogClose() {}

  @override
  void selectionClick() {}

  @override
  void lightImpact() {}

  @override
  void mediumImpact() {}

  @override
  void heavyImpact() {}
}
