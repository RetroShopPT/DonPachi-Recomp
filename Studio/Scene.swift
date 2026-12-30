import Foundation

// A strike fighter drawn one half at a time about the nose. The two
// exhaust nozzles are at x ±10, 45 pixels behind the tip.
private let fuselage: [String] = [
  "k",
  "wk",
  "ik",
  "wak",
  "hak",
  "ork",
  "orkk",
  "orbgk",
  "ohrbk",
  "hhork",
  "whrbk",
  "gwrkdk....kk",
  "ukaiok....ak",
  "cwkaobk...ik",
  "cwukhrk...ik",
  "ucukaok..kigk",
  "uuckabdk.kwak",
  "uukkaidkkaiagk",
  "auugkiadkgwakkk",
  "agugkigkdiohrbk",
  "gaagkirkywhorrbk.........kk",
  "kagkwhokyhoorkdk.........ak",
  "grkwoobkdkrbkiak.........wk",
  "whrorbgkaiikkwak.........ik",
  "oorbrkkgiwwakdddk.......kwak",
  "orrbgwkygkgaikgdiik.....kigk",
  "rrbkiwkdkkdgiwkdwiwk...kkgak",
  "rbkgikaghwhaiwkboowaiikkiobrk",
  "rbkakgdhwohiagkroorhwwwwhorkk",
  "obgkkgdiorbiagkorrroooowhrbgk",
  "ogirkgdiorkkagkrrooorrihorddk",
  "iwhokgdibkagakbbrrroorrroibdk",
  "worrkagkwiaiagkbkbbrrrbbkiwkddk",
  "hrbkkagkwiwgagkakkgbbbkkaigkoiak",
  "rrkiiagkhorkagkoiwgggkaaiagkrohak",
  "rbkagkkghorkakbrrrhaawwwaaikbrrooik",
  "obkgkakgbrbkikgbbbrrkkkaggbkbrrrroook",
  "rdkkgikagkkgikagkkbbdk.kkdkk.kbbbrrrobk",
  "bkiwkkigaiiigkwagkkk...........kkkbbbbk",
  "dkhokkkiwwwwikdagak................kkkk",
  "gkoorkgkkggkkdkborwk",
  "ikorbkaggiiaagkrroohk",
  "akbbkdkggagggkkbrroork",
  "gkkk..kiiiiiik..kkbrrrbk",
  "k.....kgaaaagk....kkbbbk",
  ".......kkkkkk........kk",
]
private let paint: [Character: Int] = [
  "k": 0x100d22, "d": 0x542345, "g": 0x485274, "a": 0x88afcc, "i": 0xc1dbed,
  "w": 0xfffce7, "b": 0xac0d2b, "r": 0xff1a17, "o": 0xff5622, "h": 0xff9671,
  "y": 0xffdc58, "u": 0x1979bd, "c": 0x46ffff,
]
private let strikeJet = fuselage.map { row -> String in
  String(repeating: ".", count: 40 - row.count) + String(row.dropFirst().reversed()) + row
}

// Escort fighters face downscreen. Ochre hulls keep enemy and player
// silhouettes distinguishable even with exhaust and fire on screen.
private let escort: [String] = [
  "....k..kkk..k....",
  "...kok.kgk.kok...",
  "...kgkkgagkkgk...",
  "...ktktyyyktgk...",
  "..ktgkyyhyktgtk..",
  ".koyygykkkgyyook.",
  "kiwgokkucckkogwik",
  "ktokgkytutykgkotk",
  "kgk.gkoyyyokg.kgk",
  ".k..k.koook.k..k.",
  "......kgggk......",
  ".......kak.......",
  "........k........",
]
private let brass = paint.merging(["t": 0xa95d2c, "o": 0xee962d, "h": 0xffffbc]) { _, new in new }

private let missile = ["..b..", ".brb.", "brwrb", "brwrb", ".brb.", "..b.."]
private let pink: [Character: Int] = ["b": 0x9b1061, "r": 0xff4cbe, "w": 0xfff4ff]
private let gold: [Character: Int] = ["b": 0xe44117, "r": 0xffad00, "w": 0xffffcc]

// An offshore refuelling depot above deep water. Repeated plates and
// sawtooth shadows keep this a tile-sized backdrop instead of a gradient.
func drawScenery(_ p: Pixel) {
  var seed: UInt32 = 197
  func roll(_ n: Int) -> Int {
    seed = 1_664_525 &* seed &+ 1_013_904_223
    return Int(seed >> 16) % n
  }
  let deep = 0x09283d
  let dark = 0x102034
  let mid = 0x344055
  let steel = 0x637386
  p.rect(0, 0, 320, 114, 0x0b4458)
  for i in 0..<650 {
    let w = 3 + roll(11)
    let x = roll(320)
    let y = roll(114)
    p.rect(x, y, w, 1, i % 3 == 0 ? 0x156074 : 0x0b334c)
    if i % 7 == 0 { p.rect(x - 1, y + 1, w / 2, 1, 0x278b98) }
  }
  // A diagonal segmented causeway with a separate cast shadow.
  for y in 0..<114 {
    let x = 119 + y / 2
    p.rect(x - 25, y, 41, 1, deep)
    p.rect(x - 20, y, 44, 1, dark)
    p.rect(x - 19, y, 42, 1, y % 16 == 0 ? steel : mid)
    p.rect(x - 15, y, 34, 1, y % 16 == 0 ? mid : 0x48586a)
    if y % 12 < 8 { p.rect(x, y, 2, 1, 0x9b926c) }
    for j in [-18, 20] { p.rect(x + j, y, 2, 1, y % 6 < 3 ? 0xcea754 : dark) }
  }
  func platform(_ x: Int, _ y: Int, _ w: Int, _ h: Int) {
    p.rect(x - 5, y + 5, w + 5, h, deep)
    for k in stride(from: 7, to: h, by: 3) {
      let w = 3 + roll(5)
      p.rect(x - 7 - w, y + k, w, 1, 0x278b98)
      if k % 2 == 0 { p.rect(x - 9, y + k - 1, 2, 1, 0x80b6bd) }
    }
    p.rect(x - 2, y - 2, w + 4, h + 6, dark)
    p.rect(x, y, w, h, steel)
    p.rect(x + 1, y + 1, w - 2, h - 2, mid)
    for col in stride(from: x + 3, to: x + w - 10, by: 12) {
      for row in stride(from: y + 3, to: y + h - 10, by: 12) {
        p.rect(col, row, 11, 11, 0x435268)
        p.line(col, row, col + 9, row, 0x586579)
        p.dot(col + 1, row + 1, dark)
        p.dot(col + 9, row + 9, dark)
        if roll(5) == 0 {
          for j in 0..<4 { p.rect(col + 1, row + 2 * j + 2, 9, 1, dark) }
        }
      }
    }
    for i in stride(from: 0, to: h - 6, by: 8) {
      p.rect(x + 1, y + i + 2, 2, 4, 0xa47c49)
    }
  }
  func silo(_ x: Int, _ y: Int) {
    p.oval(x - 3, y + 5, 10, 9, dark)
    p.oval(x, y, 10, 10, dark)
    p.oval(x, y - 1, 9, 9, 0x819097)
    p.oval(x, y, 8, 8, 0x48586a)
    p.oval(x, y + 1, 7, 7, 0x647586)
    p.oval(x, y - 1, 4, 4, 0x89969f)
    p.rect(x - 2, y - 3, 5, 4, mid)
    p.rect(x - 1, y - 2, 3, 2, 0xa47c49)
    for i in [-6, 6] { p.rect(x + i, y - 5, 1, 10, mid) }
  }
  platform(100, 43, 45, 87)
  silo(131, 60)
  silo(131, 83)
  silo(131, 106)
  platform(286, -9, 45, 126)
  platform(260, 5, 36, 39)
  platform(273, 74, 50, 59)
  for y in [9, 31, 53] { silo(306, y) }
  for i in 0..<3 {
    let x = 282 + i * 13
    p.rect(x - 2, 85, 11, 24, dark)
    p.rect(x, 83, 10, 24, 0x9a563c)
    for j in 0..<10 { p.rect(x, 84 + 2 * j, 10, 1, 0x673c39) }
    p.rect(x + 1, 83, 1, 24, 0xb47c53)
  }
}

private func burst(_ p: Pixel, _ x: Int, _ y: Int, _ t: Double) {
  // Layer circular lobes, then the short hot core.
  let colors = [0x641d2f, 0xc53422, 0xff6617, 0xffb226, 0xffff91, 0xffffe8]
  for layer in 0..<4 {
    for j in 0..<8 {
      let a = Double(j) * 0.7854
      let phase = Double(j * 7) + t * 8
      let r = 5 + Int(3 * sin(phase))
      let size = 6 - layer + Int(sin(phase * 0.8) * 2)
      p.oval(x + Int(cos(a) * Double(r)), y + Int(sin(a) * Double(r)), size, size, colors[layer])
    }
  }
  p.oval(x, y, 5, 6, colors[4])
  p.oval(x + 1, y - 1, 4, 3, colors[5])
  for j in 0..<10 {
    let a = Double(j) * 2.4
    let r = 9 + (Int(t * 12) + j * 7) % 12
    p.line(
      x + Int(cos(a) * Double(r)), y + Int(sin(a) * Double(r)),
      x + Int(cos(a) * Double(r + 2)), y + Int(sin(a) * Double(r + 2)), colors[j % 4 + 1])
  }
}

func drawAction(_ p: Pixel, _ t: Double, _ u: Double, _ boost: Double, cabinet: Bool = false) {
  let cx = 231 + Int(5 * sin(t * 1.35))
  let cy = 44 + Int(2 * cos(t * 2.35)) + Int(84 * pow(1 - u, 3)) - Int(4 * boost)
  // A broken shadow below the jet separates its lower wing edges
  // from the blue water and makes the gap above the causeway legible.
  let sx = cx - 5
  let sy = cy + 6
  p.poly(
    [
      sx, sy, sx + 14, sy + 26, sx + 32, sy + 35, sx + 38, sy + 40, sx + 13, sy + 36,
      sx + 11, sy + 44, sx - 12, sy + 44, sx - 15, sy + 36, sx - 38, sy + 40, sx - 30, sy + 35,
      sx - 14, sy + 26,
    ], 0x082139)
  for i in 0..<3 {
    let x = (cabinet ? [197, 213, 265] : [178, 202, 272])[i] + Int(5 * sin(t + Double(i)))
    let y = [21, 10, 15][i] + Int(3 * cos(t * 1.5 + Double(i)))
    p.sprite(x - 8, y - 6, escort, brass)
  }
  burst(p, cabinet ? 267 : 301, 43, t)
  // Magenta enemy fan and descending gold rounds. Keep the centre
  // corridor open for the twin cyan cannons.
  for side in [-1, 1] {
    let centre = 231 + side * (cabinet ? 26 : 40)
    for i in 0..<6 {
      let a = 0.51 + Double(i) * 0.43 + sin(t) * 0.11
      let x = centre + Int(cos(a) * 26)
      let y = 12 + Int(sin(a) * 26) + Int(3 * sin(t * 1.25))
      p.sprite(x - 2, y - 3, missile, pink)
    }
    for i in 0..<4 {
      let y = 52 + i * 16 + Int(t * 14) % 16
      let x = 231 + side * ((cabinet ? 40 : 55) + Int(5 * cos(t + Double(i) * 0.6)))
      p.sprite(x - 2, y - 3, missile, gold)
    }
    for i in 0..<3 {
      let x = cx + side * (2 + i * 9)
      let y = cy - 14 + i * 7 - (Int(t * 86) + i * 8) % 22
      for j in [y, y - 22, y - 44] {
        p.rect(x - 1, j, 3, 10, 0x085bb6)
        p.rect(x - 1, j + 1, 3, 7, 0x3fe9ef)
        p.rect(x, j, 1, 5, 0xffffef)
      }
    }
    let x = cx + side * 10
    let start = cy + 44
    let length = 19 + Int(boost * 12) + Int(3 * sin(t * 22))
    for i in 0..<length {
      let r = (length - i) * 5 / length
      p.rect(x - r, start + i, 2 * r + 1, 1, 0x1672bd)
      if r > 0 { p.rect(x - r + 1, start + i, 2 * r - 1, 1, 0x40f5f4) }
      if r > 1 { p.rect(x - r + 2, start + i, 2 * r - 3, 1, 0xfffce7) }
    }
  }
  p.sprite(cx - 39, cy, strikeJet, paint)
}
