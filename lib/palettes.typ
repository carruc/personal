// Per-document light/dark color palettes for carruc.eu.
// Any document can set `palette: "<name>"` or pass a custom
// `(light: (...), dark: (...))` dictionary with partial token overrides.

#let palettes = (
  default: (
    light: (
      bg: "#fcfbf8",
      surface: "#f4f1ea",
      rule: "#e6e1d6",
      ink: "#1b1a18",
      muted: "#5e5a54",
      accent: "#733b6e",
      accent-hover: "#52264e",
      notice: "#fff3cd",
      notice-ink: "#5c4300",
    ),
    dark: (
      bg: "#1a1917",
      surface: "#24221f",
      rule: "#2f2d29",
      ink: "#eae5dc",
      muted: "#a8a095",
      accent: "#c4d88c",
      accent-hover: "#dceba8",
      notice: "#3d3520",
      notice-ink: "#f0dfa8",
    ),
  ),

  // Exact match to @preview/craken-report:0.1.0 paper (light) & lantern (dark).
  craken: (
    light: (
      bg: "#fbf7f0",
      surface: "#f4eadc",
      rule: "#e3d5c1",
      ink: "#2e221b",
      muted: "#6c5849",
      accent: "#a63f29",
      accent-hover: "#822e1c",
      notice: "#f8c597",
      notice-ink: "#2e221b",
    ),
    dark: (
      bg: "#1c1612",
      surface: "#282019",
      rule: "#3b3029",
      ink: "#f0e6d8",
      muted: "#b9a695",
      accent: "#f08b6e",
      accent-hover: "#f7aa93",
      notice: "#6e4632",
      notice-ink: "#f0e6d8",
    ),
  ),

  radar: (
    light: (
      bg: "#f6f8fb",
      surface: "#eaf0f6",
      rule: "#d4dfe9",
      ink: "#16212c",
      muted: "#516476",
      accent: "#1b5e8a",
      accent-hover: "#124263",
      notice: "#e0effa",
      notice-ink: "#124263",
    ),
    dark: (
      bg: "#131920",
      surface: "#1c2530",
      rule: "#2b3847",
      ink: "#e4edf5",
      muted: "#99adc0",
      accent: "#79c2f2",
      accent-hover: "#a4d7f8",
      notice: "#1e3447",
      notice-ink: "#cde7fa",
    ),
  ),

  botanical: (
    light: (
      bg: "#f7faf6",
      surface: "#ebf2e9",
      rule: "#d5e2d2",
      ink: "#19241b",
      muted: "#526656",
      accent: "#2d6a47",
      accent-hover: "#1f4d32",
      notice: "#e3f2e7",
      notice-ink: "#1f4d32",
    ),
    dark: (
      bg: "#141b16",
      surface: "#1d2720",
      rule: "#2d3b31",
      ink: "#e6efe7",
      muted: "#9eb3a2",
      accent: "#88cfa0",
      accent-hover: "#a9dfbb",
      notice: "#23392b",
      notice-ink: "#d3eedb",
    ),
  ),

  studio: (
    light: (
      bg: "#fbf9f4",
      surface: "#f3ece0",
      rule: "#e2d6c3",
      ink: "#231e17",
      muted: "#6b5d4d",
      accent: "#9a5712",
      accent-hover: "#733f0a",
      notice: "#faecd2",
      notice-ink: "#593308",
    ),
    dark: (
      bg: "#1b1814",
      surface: "#26211b",
      rule: "#3a3228",
      ink: "#efe8dc",
      muted: "#b5a694",
      accent: "#e8b664",
      accent-hover: "#f2cc8c",
      notice: "#3d2f18",
      notice-ink: "#f6dfa8",
    ),
  ),

  library: (
    light: (
      bg: "#faf7f5",
      surface: "#f2eae6",
      rule: "#dfd2cc",
      ink: "#24191b",
      muted: "#6b565a",
      accent: "#7e2d3f",
      accent-hover: "#5c1d2b",
      notice: "#f5e3e7",
      notice-ink: "#5c1d2b",
    ),
    dark: (
      bg: "#1a1516",
      surface: "#261e20",
      rule: "#3a2e31",
      ink: "#efe6e8",
      muted: "#b59fa4",
      accent: "#e396a6",
      accent-hover: "#efb5c1",
      notice: "#3d2228",
      notice-ink: "#f4d4db",
    ),
  ),
)

#let resolve-palette(spec) = {
  if spec == none {
    none
  } else if type(spec) == str {
    if spec in palettes {
      palettes.at(spec)
    } else {
      panic("Unknown palette preset: " + spec)
    }
  } else if type(spec) == dictionary {
    let base = palettes.default
    (
      light: base.light + spec.at("light", default: (:)),
      dark: base.dark + spec.at("dark", default: (:)),
    )
  } else {
    panic("Palette must be none, a preset name, or a (light: ..., dark: ...) dictionary.")
  }
}

#let _vars-block(tokens) = {
  tokens.pairs().map(((k, v)) => "--" + k + ":" + v + ";").join("")
}

#let palette-css(spec) = {
  if spec == none or spec == "default" {
    none
  } else {
    let resolved = resolve-palette(spec)
    let light-vars = _vars-block(resolved.light)
    let dark-vars = _vars-block(resolved.dark)
    (
      ":root{" + light-vars + "}",
      "@media(prefers-color-scheme:dark){:root:not([data-theme=\"light\"]){" + dark-vars + "}}",
      ":root[data-theme=\"dark\"]{" + dark-vars + "}",
    ).join("")
  }
}
