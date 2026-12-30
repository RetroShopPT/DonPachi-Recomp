import AppKit

private let displayKeys: Set<String> = [
  "game.arcade_timing", "video.smooth", "video.scanlines",
  "video.crt", "window.fullscreen",
]

// Only read display options. A missing or malformed file falls back to the
// engine defaults. Sample renders never consult a user's preferences.
func displayOptions(_ ini: String) -> [String: String] {
  var section = ""
  var values = [String: String]()
  for raw in ini.split(whereSeparator: { $0.isNewline }) {
    let line = raw.prefix { $0 != ";" && $0 != "#" }.trimmingCharacters(in: .whitespaces)
      .lowercased()
    if line.hasPrefix("[") && line.hasSuffix("]") {
      section = line.dropFirst().dropLast().trimmingCharacters(in: .whitespaces)
    } else if let i = line.firstIndex(of: "=") {
      let key = line[..<i].trimmingCharacters(in: .whitespaces)
      if displayKeys.contains(section + "." + key) {
        values[section + "." + key] = line[line.index(after: i)...].trimmingCharacters(
          in: .whitespaces)
      }
    }
  }
  return values
}

struct ProfilePreview {
  enum Framing { case open, cabinet, window }
  let framing: Framing
  let delayed, smooth: Bool
  let glass: Glass?
  let detail: String?
  let rate = 57.55
  static func load(sample: Bool) -> [Self] {
    let url = FileManager.default.homeDirectoryForCurrentUser
      .appendingPathComponent("Library/Application Support/DonPachi/donpachi.ini")
    return profiles(sample ? "" : (try? String(contentsOf: url, encoding: .utf8)) ?? "")
  }
  static func profiles(_ ini: String) -> [Self] {
    let v = displayOptions(ini)
    func on(_ key: String) -> Bool { ["yes", "true", "on", "1"].contains(v[key] ?? "") }
    let delayed = on("game.arcade_timing")
    let smooth = on("video.smooth")
    let crt = v["video.crt"] ?? "off"
    let tube = min(100, max(0, Int(crt) ?? ["light": 60, "full": 100][crt] ?? 0))
    let lines = ["light": 70, "medium": 120, "heavy": 170][v["video.scanlines"] ?? ""] ?? 0
    var glass: Glass?
    if tube > 0 || lines > 0 {
      // Vertical scanlines in the upright cabinet. The game's CRT setting
      // takes precedence over separate scanlines.
      glass = Glass { x, y in
        if tube == 0 { return SIMD3(repeating: 255 - (x % 3) * lines / 2) }
        var c = SIMD3<Int>(repeating: 255 - tube)
        c[y % 3] = 255
        return x % 3 == 2 ? (c &* (255 - tube)) / 255 : c
      }
    }
    return [
      Self(
        framing: .open, delayed: delayed, smooth: smooth, glass: glass,
        detail: delayed ? "Preferências  ·  Temporização Arcade" : nil),
      Self(
        framing: .cabinet, delayed: true, smooth: smooth, glass: glass,
        detail: "Arcade  ·  Sprites com 1 fotograma de atraso"),
      Self(
        framing: .window, delayed: delayed, smooth: smooth, glass: glass,
        detail: on("window.fullscreen") ? "Escala 2×  ·  Em modo janela" : nil),
    ]
  }
  func frameTime(_ t: Double) -> Double {
    max(0, (floor(t * rate) - (delayed ? 1 : 0)) / rate)
  }
  func draw(_ c: CGContext, _ scene: CGImage, _ t: Double) {
    // The framing is a launcher cue, not a change to the game's viewport.
    // Arcade latches the moving sprites one tick later on the same clock.
    if framing == .open {
      c.draw(scene, in: bannerRect)
      glass?.apply(c)
      return
    }
    let pen = Ink(c: c)
    pen.box(0, 0, 960, 342, 0x040a1a)
    for x in stride(from: 386, through: 1120, by: 18) {
      pen.poly([F(x), 0, F(x + 7), 0, F(x - 147), 342, F(x - 154), 342], 0x367a98, 0.14)
    }
    let cabinet = framing == .cabinet
    let viewport =
      cabinet
      ? CGRect(x: 557, y: 0, width: 288, height: 342)
      : CGRect(x: 510, y: 52, width: 408, height: 228)
    let rim = viewport.insetBy(dx: -10, dy: -10)
    studioBox(c, rim, 7, 0x040b19)
    let edge = viewport.insetBy(dx: -3, dy: -3)
    studioBox(c, edge, 2, 0x467c98)
    if cabinet {
      for x: CGFloat in [534, 858] {
        pen.box(x, 0, 8, 342, 0x136092)
        pen.box(x + 2, 0, 2, 342, 0x2bc9e6)
        for j in 0..<4 {
          let y = CGFloat(52 + j * 68)
          pen.poly(
            [x - 6, y, x + 4, y + 12, x + 14, y, x + 14, y + 7, x + 4, y + 19, x - 6, y + 7],
            0x8cf6ff)
        }
      }
    } else {
      studioBox(c, CGRect(x: 500, y: 281, width: 428, height: 19), 5, 0x243450)
      for j in 0..<3 { pen.box(F(510 + j * 10), 288, 5, 5, j == 0 ? 0x65dfff : 0x67829c) }
      pen.box(680, 289, 68, 2, 0x627c99)
    }
    c.clip(to: viewport)
    let scale: CGFloat = cabinet ? 3 : 2
    c.draw(
      scene,
      in: CGRect(
        x: viewport.midX - 231 * scale, y: viewport.minY,
        width: 320 * scale, height: 114 * scale))
    glass?.apply(c)
  }
  static func check() {
    let p = profiles("")
    precondition(abs((p[0].frameTime(1) - p[1].frameTime(1)) * 57.55 - 1) < 0.0001)
    precondition(p[1].frameTime(0) == 0 && p[0].frameTime(1) == p[2].frameTime(1))
    let saved = profiles("[game]\narcade_timing=yes\n[video]\nscanlines=medium")
    precondition(saved.allSatisfy { $0.delayed && $0.glass != nil })
  }
}
