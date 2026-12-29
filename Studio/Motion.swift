import AppKit

func unit(_ value: F) -> F { min(1, max(0, value)) }
func ease(_ value: F) -> F {
  let u = unit(value)
  return 1 - (1 - u) * (1 - u) * (1 - u)
}

func drawSubject(_ c: CGContext, _ t: F, _ arrival: F, _ boost: F) {
  c.saveGState()
  let travel = 1 - ease(arrival)
  let d = Ink(c: c)

  // Bank into the star field with two streams of ion trails.
  let thrust = travel + boost
  let dx = 445 * travel - 7 * boost
  let dy = 134 * travel - 3 * boost
  for j in 0..<24 {
    let x = 450 + F((j * 91) % 501)
    let y = F(12 + (j * 59) % 318)
    d.line(x, y, x + 115 * thrust, y + 38 * thrust, 0x82eaff, 1 + F(j % 2), thrust * 0.62)
  }
  c.translateBy(x: dx + 690, y: dy + 157)
  c.rotate(by: -0.33 * travel)
  c.translateBy(x: -690, y: -157)
  d.halo(792, 190, 115, 0x57faff, 0.8 * thrust)
  fighter(c, t)

  c.restoreGState()
}

// Draw the static layers once at Retina resolution. Limit idle repainting
// to the moving subject, with a brief full-width sweep on a profile change.
extension Panel {
  var progress: F { paused ? 1 : unit((time - switched) / 0.34) }
  var cursor: F { from + (F(choice) - from) * ease(progress) }
  func drawBanner(_ c: CGContext) {
    c.saveGState()
    c.translateBy(x: 0, y: 60)
    c.clip(to: CGRect(x: 0, y: 0, width: 960, height: 340))
    layerImage(c, poster)
    let arrival = paused ? 1 : unit(time / 0.96)
    let slide = ease(arrival * 1.65)
    let glint = progress < 1 ? progress : unit((arrival - 0.28) / 0.68)
    c.saveGState()
    c.translateBy(x: -210 * (1 - slide), y: 0)
    c.setAlpha(0.35 + 0.65 * slide)
    if glint > 0 && glint < 1 {
      c.clip(to: CGRect(x: 0, y: 0, width: 485, height: 310))
      c.beginTransparencyLayer(auxiliaryInfo: nil)
      layerImage(c, lettering)
      c.setBlendMode(.sourceAtop)
      let x = glint * 680 - 150
      let d = Ink(c: c)
      for (w, a) in [(F(52), F(0.15)), (F(24), F(0.22)), (F(9), F(0.38))] {
        d.poly([x - w, 275, x + w, 275, x + 126 + w, 55, x + 126 - w, 55], 0xffffff, a)
      }
      c.endTransparencyLayer()
    } else {
      layerImage(c, lettering)
    }
    c.restoreGState()
    animateArt(c, game, time, arrival: arrival, boost: sin(progress * F.pi))
    letters(release, 13, .bold, mono: true, hue(0xffffff, 0.9), 73, 286, 1.1)
    c.restoreGState()
  }
}
