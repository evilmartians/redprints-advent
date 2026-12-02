// APCA text contrast for axe, replacing the WCAG 2 `color-contrast` rule.
// Thresholds: a simplified APCA Bronze level (https://readtech.org/ARC/tests/bronze-simple-mode/):
// Lc 75 for text, Lc 60 from 24px (16px bold), Lc 45 from 36px (24px bold).
(() => {
  const { color, dom } = axe.commons
  const Color = axe.imports.Colorjs

  const expectedLc = (size, weight) => {
    const bold = weight >= 700
    if (size >= 36 || (bold && size >= 24)) return 45
    if (size >= 24 || (bold && size >= 16)) return 60
    return 75
  }

  const toColorjs = (axeColor) => new Color("srgb", [axeColor.red / 255, axeColor.green / 255, axeColor.blue / 255])

  axe.configure({
    checks: [{
      id: "apca-contrast",
      evaluate(node) {
        if (!dom.isVisibleOnScreen(node)) return true

        const style = window.getComputedStyle(node)
        const size = parseFloat(style.fontSize)
        const weight = parseFloat(style.fontWeight) || 400
        const expected = expectedLc(size, weight)

        const bg = color.getBackgroundColor(node, [])
        const fg = bg && color.getForegroundColor(node, false, bg)
        if (!bg || !fg) {
          this.data({ expected })
          return undefined
        }

        const lc = Math.abs(toColorjs(bg).contrast(toColorjs(fg), "APCA"))
        this.data({
          lc: lc.toFixed(1), expected, fg: fg.toHexString(), bg: bg.toHexString(),
          font: `${size}px/${weight}`
        })
        return lc >= expected
      },
      metadata: {
        impact: "serious",
        messages: {
          pass: "The text has enough APCA contrast",
          fail: "APCA contrast Lc ${data.lc} is lower than Lc ${data.expected} (foreground ${data.fg}, background ${data.bg}, font ${data.font})",
          incomplete: "The background color could not be determined (expected Lc ${data.expected})"
        }
      }
    }],
    rules: [{
      id: "apca-contrast",
      selector: "*",
      matches: "color-contrast-matches",
      excludeHidden: false,
      tags: ["apca"],
      all: [],
      any: ["apca-contrast"],
      none: [],
      metadata: {
        description: "Text has enough APCA contrast for its size and weight",
        help: "Text must meet the APCA contrast (Lc) for its size and weight"
      }
    }]
  })
})()
