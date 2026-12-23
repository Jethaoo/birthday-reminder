/// The colour palettes offered in Settings → Appearance.
///
/// The enum names are saved on the device and read again by the Android widgets
/// (`WidgetPalette.kt`), so renaming one would lose the choice people made.
enum PaletteChoice {
  forestCoral('Forest and coral'),
  redBlack('Red and black'),
  plumApricot('Plum and apricot'),
  tealPink('Teal and pink'),
  inkLime('Ink and lime');

  const PaletteChoice(this.label);

  final String label;

  static const fallback = PaletteChoice.tealPink;

  static PaletteChoice fromName(String? name) =>
      values.where((choice) => choice.name == name).firstOrNull ?? fallback;
}
