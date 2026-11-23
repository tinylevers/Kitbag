import SwiftUI
import UIKit

extension Color {
  /// A colour from a hex number such as `0x8C2F39`.
  init(hex: UInt32, opacity: Double = 1) {
    self.init(
      .sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255, opacity: opacity)
  }
}

extension Color {
  /// One colour for the light appearance and another for the dark one.
  init(light: UInt32, dark: UInt32) {
    func ui(_ hex: UInt32) -> UIColor {
      UIColor(
        red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
    self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
  }

  // The system's red, orange, green and cyan are bright: as small text or a thin symbol on a light card they reach only 2.2:1
  // to 3.9:1. These are the same hues, dark enough on light cards and light enough on dark ones to reach 4.5:1 on every
  // background of every theme (computed in docs/accessibility.md). Use them for text and symbols; the system colours stay for
  // fills and tints.
  static let textRed = Color(light: 0xB3261E, dark: 0xFF8A80)
  static let textGreen = Color(light: 0x1B6E36, dark: 0x7ED89B)
  static let textOrange = Color(light: 0x9A4A00, dark: 0xFFB454)
  static let textCyan = Color(light: 0x00687F, dark: 0x5ED3F3)

  /// The grey of secondary text (dates, captions, hints). The system's own secondary grey is 3.2 to 3.4:1 on the light themes'
  /// backgrounds and cards, below the 4.5:1 that small text needs. In light mode this is darker (4.9:1 or better on every light
  /// surface); with Increase Contrast on it is darker still (7.9:1 or better); in dark mode it is the system's own colour,
  /// unchanged (4.3 to 5.9:1). Use it for text; the system grey stays for fills, rules and placeholders.
  static let secondaryText = Color(uiColor: .kitbagSecondaryText)
}

extension UIColor {
  /// `Color.secondaryText` for UIKit and for the text of the Markdown editor (see there).
  static let kitbagSecondaryText = UIColor { traits in
    if traits.userInterfaceStyle == .dark { return UIColor.secondaryLabel.resolvedColor(with: traits) }
    func grey(_ value: CGFloat) -> UIColor { UIColor(red: value, green: value, blue: value + 0.02, alpha: 1) }
    return traits.accessibilityContrast == .high ? grey(0x3D / 255) : grey(0x5C / 255)
  }
}

/// The colours of a theme in one appearance (light or dark).
struct Palette {
  var backgroundTop: Color
  var backgroundBottom: Color
  var card: Color
  var cardStroke: Color
  var accent: Color
  var shadow: Color
  /// A tint for the small headings above a section.
  var heading: Color
}

enum ThemeID: String, CaseIterable, Identifiable {
  case ivory
  case slate
  case midnight
  case forest
  case system

  var id: String { rawValue }
}

/// A look for the whole app: colours for light and dark, the typeface of titles, and whether the theme insists on one
/// appearance (a theme that is a dark navy does not make sense in light mode).
struct KitbagTheme {
  let id: ThemeID
  let name: LocalizedStringResource
  let light: Palette
  let dark: Palette
  let design: Font.Design
  let forcedScheme: ColorScheme?

  func palette(for scheme: ColorScheme) -> Palette { scheme == .dark ? dark : light }

  static func theme(_ id: ThemeID) -> KitbagTheme {
    switch id {
    case .ivory: ivory
    case .slate: slate
    case .midnight: midnight
    case .forest: forest
    case .system: system
    }
  }

  /// Warm paper and a burgundy accent, with serif titles: a library.
  static let ivory = KitbagTheme(
    id: .ivory, name: LocalizedStringResource("Ivory", table: "Settings"),
    light: Palette(
      backgroundTop: Color(hex: 0xFBF7EF), backgroundBottom: Color(hex: 0xF0E7D6),
      card: Color(hex: 0xFFFFFF, opacity: 0.82),
      cardStroke: Color(hex: 0xDCCDB1, opacity: 0.7), accent: Color(hex: 0x8C2F39),
      shadow: Color(hex: 0x5A4524, opacity: 0.10),
      heading: Color(hex: 0x706148)),
    dark: Palette(
      backgroundTop: Color(hex: 0x1D1A16), backgroundBottom: Color(hex: 0x272119),
      card: Color(hex: 0xFFFFFF, opacity: 0.06),
      cardStroke: Color(hex: 0xFFFFFF, opacity: 0.10), accent: Color(hex: 0xDDA66B),
      shadow: Color(hex: 0x000000, opacity: 0.35),
      heading: Color(hex: 0xB59F79)),
    design: .serif, forcedScheme: nil)

  /// Cool grey-blue and an indigo accent, with rounded titles: modern and calm.
  static let slate = KitbagTheme(
    id: .slate, name: LocalizedStringResource("Slate", table: "Settings"),
    light: Palette(
      backgroundTop: Color(hex: 0xF4F6FA), backgroundBottom: Color(hex: 0xE4E9F2),
      card: Color(hex: 0xFFFFFF, opacity: 0.9),
      cardStroke: Color(hex: 0xD3DAE8, opacity: 0.8), accent: Color(hex: 0x3B5BDB),
      shadow: Color(hex: 0x1F2A44, opacity: 0.08),
      heading: Color(hex: 0x58627C)),
    dark: Palette(
      backgroundTop: Color(hex: 0x11141B), backgroundBottom: Color(hex: 0x1A202C),
      card: Color(hex: 0xFFFFFF, opacity: 0.06),
      cardStroke: Color(hex: 0xFFFFFF, opacity: 0.09), accent: Color(hex: 0x819CFF),
      shadow: Color(hex: 0x000000, opacity: 0.35),
      heading: Color(hex: 0x8D97AE)),
    design: .rounded, forcedScheme: nil)

  /// Deep navy with a gold accent and serif titles: the evening library.
  static let midnight = KitbagTheme(
    id: .midnight, name: LocalizedStringResource("Midnight", table: "Settings"),
    light: midnightPalette, dark: midnightPalette, design: .serif, forcedScheme: .dark)

  private static let midnightPalette = Palette(
    backgroundTop: Color(hex: 0x0A0F1F), backgroundBottom: Color(hex: 0x1A2748),
    card: Color(hex: 0xFFFFFF, opacity: 0.07),
    cardStroke: Color(hex: 0xFFFFFF, opacity: 0.13), accent: Color(hex: 0xE3C27E),
    shadow: Color(hex: 0x000000, opacity: 0.4),
    heading: Color(hex: 0x9FB0D6))

  /// Deep green with a soft mint accent.
  static let forest = KitbagTheme(
    id: .forest, name: LocalizedStringResource("Forest", table: "Settings"),
    light: forestPalette, dark: forestPalette, design: .rounded, forcedScheme: .dark)

  private static let forestPalette = Palette(
    backgroundTop: Color(hex: 0x0B1D18), backgroundBottom: Color(hex: 0x17372E),
    card: Color(hex: 0xFFFFFF, opacity: 0.07),
    cardStroke: Color(hex: 0xFFFFFF, opacity: 0.12), accent: Color(hex: 0x9ED9AE),
    shadow: Color(hex: 0x000000, opacity: 0.4),
    heading: Color(hex: 0x8FB5A2))

  /// The plain system look.
  static let system = KitbagTheme(
    id: .system, name: LocalizedStringResource("System", table: "Settings"),
    light: Palette(
      backgroundTop: Color(uiColor: .systemGroupedBackground),
      backgroundBottom: Color(uiColor: .systemGroupedBackground),
      card: Color(uiColor: .secondarySystemGroupedBackground), cardStroke: Color.clear, accent: Color.blue,
      shadow: Color.clear, heading: Color.secondaryText),
    dark: Palette(
      backgroundTop: Color(uiColor: .systemGroupedBackground),
      backgroundBottom: Color(uiColor: .systemGroupedBackground),
      card: Color(uiColor: .secondarySystemGroupedBackground), cardStroke: Color.clear, accent: Color.blue,
      shadow: Color.clear, heading: Color.secondaryText),
    design: .default, forcedScheme: nil)
}

extension EnvironmentValues {
  @Entry var palette: Palette = KitbagTheme.system.light
  @Entry var titleDesign: Font.Design = .default
}

/// The theme's background: a soft vertical gradient behind everything.
struct ThemedBackground: View {
  @Environment(\.palette) private var palette

  var body: some View {
    LinearGradient(colors: [palette.backgroundTop, palette.backgroundBottom], startPoint: .top, endPoint: .bottom)
      .ignoresSafeArea()
  }
}

/// A surface for a group of content: a translucent card with a hairline edge and a soft shadow. How round it is, how
/// much it is padded, whether it is frosted glass and how strong its shadow is come from the style the person chose.
struct ThemedCard: ViewModifier {
  @Environment(\.palette) private var palette
  @Environment(\.kitbagStyle) private var style
  var padding: CGFloat = 16
  var radius: CGFloat = 20

  func body(content: Content) -> some View {
    let shape = RoundedRectangle(cornerRadius: radius * style.radiusScale, style: .continuous)
    content
      .padding(padding * style.paddingScale)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background { surface(shape) }
      .overlay { edge(shape) }
      .shadow(
        color: palette.shadow.opacity(min(style.shadowScale, 1)), radius: 14 * style.shadowScale,
        y: 5 * style.shadowScale)
  }

  @ViewBuilder private func surface(_ shape: RoundedRectangle) -> some View {
    if style.usesMaterial {
      shape.fill(.ultraThinMaterial).overlay(shape.fill(palette.card.opacity(0.45)))
    } else {
      shape.fill(palette.card)
    }
  }

  @ViewBuilder private func edge(_ shape: RoundedRectangle) -> some View {
    if style.usesMaterial {
      // A light edge that is brighter at the top left, as glass catches the light.
      shape.strokeBorder(
        LinearGradient(
          colors: [Color.white.opacity(0.45), palette.cardStroke, Color.white.opacity(0.08)], startPoint: .topLeading,
          endPoint: .bottomTrailing),
        lineWidth: style.strokeWidth)
    } else {
      shape.strokeBorder(palette.cardStroke, lineWidth: style.strokeWidth)
    }
  }
}

extension View {
  /// Puts the theme's gradient behind a tool's screen.
  func themedScreen() -> some View {
    background { ThemedBackground() }
  }

  func themedCard(padding: CGFloat = 16, radius: CGFloat = 20) -> some View {
    modifier(ThemedCard(padding: padding, radius: radius))
  }
}

/// A small heading above a section: capitals, spaced out, in the theme's heading colour.
struct SectionHeading: View {
  @Environment(\.palette) private var palette
  let text: Text

  init(_ text: Text) { self.text = text }

  var body: some View {
    text
      .font(.caption.weight(.semibold))
      .textCase(.uppercase)
      .tracking(1.1)
      .foregroundStyle(palette.heading)
      .accessibilityAddTraits(.isHeader)
  }
}
