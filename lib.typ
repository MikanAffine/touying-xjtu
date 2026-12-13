// This theme is inspired by https://github.com/zbowang/BeamerTheme and https://github.com/touying-typ/touying/blob/main/themes/dewdrop.typ

#import "@preview/touying:0.6.1": *

#let _typst-builtin-repeat = repeat

#let mini-slides(
  self: none,
  fill: rgb("000000"),
  alpha: 60%,
  display-section: false,
  display-subsection: true,
  linebreaks: true,
  short-heading: true,
) = (
  context {
    let headings = query(heading.where(level: 1).or(heading.where(level: 2)))
    let sections = headings.filter(it => it.level == 1)
    if sections == () {
      return
    }
    let first-page = sections.at(0).location().page()
    headings = headings.filter(it => it.location().page() >= first-page)
    let slides = query(<touying-metadata>).filter(it => (
      utils.is-kind(it, "touying-new-slide") and it.location().page() >= first-page
    ))
    let current-page = here().page()
    let current-index = sections.filter(it => it.location().page() <= current-page).len() - 1
    let cols = ()
    let col = ()
    for (hd, next-hd) in headings.zip(headings.slice(1) + (none,)) {
      if hd.outlined == false {
        continue
      }

      let next-page = if next-hd != none {
        next-hd.location().page()
      } else {
        calc.inf
      }
      if hd.level == 1 {
        if col != () {
          cols.push(align(left, col.sum()))
          col = ()
        }
        col.push({
          let body = if short-heading {
            utils.short-heading(self: self, hd)
          } else {
            hd.body
          }
          [#link(hd.location(), body)<touying-link>]
          linebreak()
          while slides.len() > 0 and slides.at(0).location().page() < next-page {
            let slide = slides.remove(0)
            if display-section {
              let next-slide-page = if slides.len() > 0 {
                slides.at(0).location().page()
              } else {
                calc.inf
              }
              if slide.location().page() <= current-page and current-page < next-slide-page {
                [#link(slide.location(), sym.circle.filled)<touying-link>]
              } else {
                [#link(slide.location(), sym.circle)<touying-link>]
              }
            }
          }
          if display-section and display-subsection and linebreaks {
            linebreak()
          }
        })
      } else {
        col.push({
          while slides.len() > 0 and slides.at(0).location().page() < next-page {
            let slide = slides.remove(0)
            if display-subsection {
              let next-slide-page = if slides.len() > 0 {
                slides.at(0).location().page()
              } else {
                calc.inf
              }
              if slide.location().page() <= current-page and current-page < next-slide-page {
                [#link(slide.location(), sym.circle.filled)<touying-link>]
              } else {
                [#link(slide.location(), sym.circle)<touying-link>]
              }
            }
          }
          if display-subsection and linebreaks {
            linebreak()
          }
        })
      }
    }
    if col != () {
      cols.push(align(left, col.sum()))
      col = ()
    }
    if current-index < 0 or current-index >= cols.len() {
      cols = cols.map(body => text(fill: fill, body))
    } else {
      cols = cols
        .enumerate()
        .map(pair => {
          let (idx, body) = pair
          if idx == current-index {
            text(fill: fill, body)
          } else {
            text(fill: utils.update-alpha(fill, alpha), body)
          }
        })
    }
    set align(top)
    show: block.with(inset: (top: .5em, x: 2em))
    show linebreak: it => it + v(-1em)
    set text(size: .7em)
    grid(columns: cols.map(_ => auto).intersperse(1fr), ..cols.intersperse([]))
  }
)

#let _get-last-heading-label(current-headings) = {
  if current-headings != () {
    if current-headings.at(-1).has("label") {
      str(current-headings.at(-1).label)
    }
  }
}

// The two rows in the university's 2508 × 1410 VI sheet share the same geometry.
#let _palettes = (
  red: (primary: rgb("#B12923"), solid: rgb("#701E2B"), row: 0, suffix: "-red"),
  blue: (primary: rgb("#00467F"), solid: rgb("#00467F"), row: 553, suffix: ""),
)

/// Use as a slide's config to preview another palette or campus.
#let xjtu-style(palette: "red", campus: "gate") = {
  assert(palette in _palettes, message: "palette must be red or blue")
  assert(campus in ("gate", "library"), message: "campus must be gate or library")
  utils.merge-dicts(
    config-colors(primary: _palettes.at(palette).primary),
    config-store(palette: palette, campus: campus),
  )
}

#let _mark-part(x, y, w, h, scale) = box(width: w * scale, height: h * scale, clip: true, {
  place(top + left, dx: -x * scale, dy: -y * scale,
    image("vi/xjtu-marks.png", width: 2508 * scale, height: 1410 * scale))
})

#let _horizontal-logo(self) = layout(size => {
  let unit = calc.min(size.width / 4283, size.height / 1408)
  let row = _palettes.at(self.store.palette).row
  box(width: 4283 * unit, height: 1408 * unit, align(center + horizon,
    _mark-part(0, row, 1133, 303, 3.45 * unit)))
})

#let _vertical-logo(self) = layout(size => {
  let unit = size.width / 3567
  let row = _palettes.at(self.store.palette).row
  box(width: 3567 * unit, height: 2500 * unit, {
    place(top + center, dy: 155 * unit, _mark-part(0, row, 303, 303, 4 * unit))
    place(top + center, dy: 1510 * unit, _mark-part(351, row + 25, 782, 253, 3.35 * unit))
  })
})

#let _skyline(self, height) = image(
  bytes(read("vi/xjtu-skyline.svg").replace("#00467f", self.colors.primary.to-hex())),
  format: "svg", height: height,
)

// Keep the panorama at its natural aspect ratio within the slide canvas.
#let _campus-background(self, solid: false) = {
  let width = if self.show-notes-on-second-screen == right { 50% } else { 100% }
  let file = "vi/" + self.store.campus + _palettes.at(self.store.palette).suffix + ".png"
  align(left + (if solid { top } else { bottom }), box(width: width, {
    image(file, width: 100%)
    place(left + bottom, rect(width: 100%, height: 100%, stroke: none,
      fill: white.transparentize(if solid { 72% } else { self.store.campus-opacity })))
  }))
}

// Touying's default formatter reads the original number and body. Returning
// the heading element itself would insert a new counted heading in the header.
#let _header-title(self, section: false) = {
  let hidden = _get-last-heading-label(self.headings) == "touying:hidden"
  let depth = if hidden and not section { self.slide-level - 1 } else { self.slide-level }
  align(left + horizon, text(
    size: if section { 1.9em } else { 1.4em },
    weight: "bold",
    // KaiTi has no separate bold face on Windows.
    stroke: if section { none } else { .018em + self.colors.primary },
    fill: self.colors.primary,
    utils.display-current-heading(depth: depth),
  ))
}

#let xjtu-header(self) = {
  if self.store.navigation == "sidebar" {
    place(left + top, dy: 3em, context {
      let nav = self.store.sidebar
      let sections = query(heading.where(level: 1)).filter(h => h.outlined != false)
      let current = sections.filter(h => h.location().page() <= here().page()).len()
      box(width: nav.width, height: 22em, inset: (left: .5em + nav.indent, right: 1.5em), {
        set par(justify: false, leading: .55em)
        set text(size: .85em)
        for (i, hd) in sections.enumerate() {
          let color = self.colors.primary
          if i + 1 != current { color = utils.update-alpha(color, self.store.alpha) }
          block(width: 100%, below: .7em, text(fill: color, link(hd.location(), {
            if nav.numbered { str(i + 1) + ". " }
            if nav.short-heading { utils.short-heading(self: self, hd) } else { hd.body }
            if nav.at("paged", default: false) {
              box(width: 1fr, inset: (x: .3em), if nav.filled { nav.at("fill", default: _typst-builtin-repeat[.]) })
              str(counter(page).at(hd.location()).first())
            }
          })))
        }
      })
    })
  } else if self.store.navigation == "mini-slides" {
    mini-slides(
      self: self,
      fill: self.colors.primary,
      alpha: self.store.alpha,
      display-section: self.store.mini-slides.at("display-section", default: false),
      display-subsection: self.store.mini-slides.at("display-subsection", default: true),
      linebreaks: self.store.mini-slides.at("linebreaks", default: true),
      short-heading: self.store.mini-slides.at("short-heading", default: true),
    )
    grid(
      inset: (x: 1.9em),
      rows: (auto, auto),
      row-gutter: .5em,
      grid(
        columns: (75%, 25%),
        _header-title(self),
        align(right + horizon, _skyline(self, 0.9cm)),
      ),
      align(center + top, line(length: 100%, stroke: (paint: self.colors.primary, thickness: 1.5pt))),
    )
  } else {
    grid(
      inset: (x: 1.9em),
      rows: (auto, auto),
      row-gutter: 15%,
      grid(
        columns: (75%, 25%),
        _header-title(self),
      ),
      align(center + horizon, line(length: 100%, stroke: (paint: self.colors.primary, thickness: 1.5pt))),
      v(1em),
    )
  }
}

#let xjtu-footer(self) = {
  set align(bottom)
  set text(size: if self.appendix { 0em } else { 0.8em })
  show: pad.with(.5em)
  components.left-and-right(
    block(inset: (left: 0.5em, bottom: 0.5em), text(
      fill: self.colors.neutral-darkest.lighten(40%),
      size: 0.7em,
      utils.call-or-display(self, self.store.footer),
    )),
    block(inset: (right: 0.5em, bottom: 0.5em), text(
      fill: self.colors.neutral-darkest.lighten(20%),
      utils.call-or-display(self, self.store.footer-right),
    )),
  )
}

/// Default slide function for the presentation.
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - repeat (int, auto): The number of subslides. Default is `auto`, which means touying will automatically calculate the number of subslides.
///
///   The `repeat` argument is necessary when you use `#slide(repeat: 3, self => [ .. ])` style code to create a slide. The callback-style `uncover` and `only` cannot be detected by touying automatically.
///
/// - setting (function): The setting of the slide. You can use it to add some set/show rules for the slide.
///
/// - composer (function, array): The composer of the slide. You can use it to set the layout of the slide.
///
///   For example, `#slide(composer: (1fr, 2fr, 1fr))[A][B][C]` to split the slide into three parts. The first and the last parts will take 1/4 of the slide, and the second part will take 1/2 of the slide.
///
///   If you pass a non-function value like `(1fr, 2fr, 1fr)`, it will be assumed to be the first argument of the `components.side-by-side` function.
///
///   The `components.side-by-side` function is a simple wrapper of the `grid` function. It means you can use the `grid.cell(colspan: 2, ..)` to make the cell take 2 columns.
///
///   For example, `#slide(composer: 2)[A][B][#grid.cell(colspan: 2)[Footer]]` will make the `Footer` cell take 2 columns.
///
///   If you want to customize the composer, you can pass a function to the `composer` argument. The function should receive the contents of the slide and return the content of the slide, like `#slide(composer: grid.with(columns: 2))[A][B]`.
///
/// - bodies (array): The contents of the slide. You can call the `slide` function with syntax like `#slide[A][B][C]` to create a slide.
#let slide(
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  let margin = if self.store.navigation == "sidebar" {
    (left: self.store.sidebar.width, right: 2em, top: 3em, bottom: 3em)
  } else if self.store.navigation == none {
    (x: 2em, top: 5em, bottom: 3em)
  } else {
    (x: self.store.mini-slides.x, top: self.store.mini-slides.height, bottom: 3em)
  }
  let self = utils.merge-dicts(
    self,
    config-page(header: xjtu-header, footer: xjtu-footer, margin: margin),
    config-common(subslide-preamble: self.store.subslide-preamble),
  )
  // Resolve heading colors after the slide's palette override.
  show heading: set text(size: 1.1em, fill: self.colors.primary)
  touying-slide(self: self, config: config, repeat: repeat, setting: setting, composer: composer, ..bodies)
})


/// Title slide for the presentation. You should update the information in the `config-info` function. You can also pass the information directly to the `title-slide` function.
///
/// Example:
///
/// ```typst
/// #show: xjtu-theme.with(
///   config-info(
///     title: [Title],
///     institution: [西安交通大学],
///   ),
/// )
///
/// #title-slide(subtitle: [Subtitle], extra: [Extra information])
/// ```
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - extra (string, none): The extra information you want to display on the title slide.
#let title-slide(
  config: (:),
  extra: none,
  ..args,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  self = utils.merge-dicts(self, config-common(freeze-slide-counter: true), config-page(
    header: align(right + horizon, block(inset: (right: 0.3em, top: 0.3em), _horizontal-logo(self))),
    margin: (top: 3.5em, bottom: 1.5em, x: 2em),
  ))
  let info = self.info + args.named()
  let body = {
    set par(leading: 1.6em)
    set align(center + horizon)
    set page(background: _campus-background(self))
    block(width: 100%, inset: 3em, {
      v(0.2fr)
      block(
        if info.subtitle == none {
          linebreak()
        }
          + text(
            size: if info.subtitle == none { 2.2em } else { 1.9em },
            fill: self.colors.primary,
            weight: "bold",
            info.title,
          )
          + (
            if info.subtitle != none {
              linebreak()
              text(
                size: 1.3em,
                fill: self.colors.primary,
                weight: "bold",
                info.subtitle,
              )
            }
          ),
      )
      v(1fr)
      set text(size: 1.1em, fill: self.colors.neutral-dark, weight: "medium")
      if info.author != none {
        block(spacing: 1em, info.author)
      }
      v(1em)
      if info.date != none {
        block(spacing: 1em, utils.display-info-date(self))
      }
      set text(size: .8em)
      if info.institution != none {
        block(spacing: 1em, info.institution)
      }
      if extra != none {
        block(spacing: 1em, extra)
      }
      v(0.3fr)
    })
  }
  touying-slide(self: self, body)
})

#let title-slide-solid(
  config: (:),
  extra: none,
  ..args,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config, config-common(freeze-slide-counter: true), config-page(margin: (
    top: 3.5em,
    bottom: 0em,
    x: 0em,
  )))
  let info = self.info + args.named()
  let body = {
    set par(leading: 1.6em)
    set align(left + bottom)
    set page(background: _campus-background(self, solid: true))
    line(length: 100%, stroke: (paint: self.colors.neutral-light, thickness: 1.5pt))
    v(-1.15em)
    block(fill: _palettes.at(self.store.palette).solid, width: 100%, {
      block(
        inset: (y: 1.6em, x: 3em),
        text(
          size: 1.8em,
          fill: self.colors.neutral-light,
          weight: "bold",
          info.title,
        )
          + (
            if info.subtitle != none {
              linebreak()
              text(
                size: 1.2em,
                fill: self.colors.neutral-light,
                weight: "bold",
                info.subtitle,
              )
            }
          ),
      )
      grid(
        columns: (65%, 35%),
        block({
          set text(size: 1.1em, fill: self.colors.neutral-light, weight: "semibold")
          if info.author != none {
            block(inset: (x: 2.8em), spacing: 0.8em, info.author)
          }
          if info.date != none {
            block(inset: (x: 2.8em), spacing: 0.8em, utils.display-info-date(self))
          }
          set text(size: .8em)
          if info.institution != none {
            block(inset: (x: 3.4em), spacing: 0.8em, info.institution)
          }
          if extra != none { block(inset: (x: 3.4em), extra) }
          v(0.5em)
        }),
        align(right, block(inset: (x: 2em), image("vi/xjtu-white.png"))),
      )
      v(2em)
    })
  }
  touying-slide(self: self, body)
})


/// Outline slide for the presentation.
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - title (string): The title of the slide. Default is `utils.i18n-outline-title`.
#let outline-slide(config: (:), title: utils.i18n-outline-title, ..args) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  self = utils.merge-dicts(self, config-common(freeze-slide-counter: true), config-page(footer: xjtu-footer, margin: (
    top: 3em,
  )))
  touying-slide(self: self, config: config, components.adaptive-columns(
    start: text(1.7em, fill: self.colors.primary, weight: "bold", utils.call-or-display(self, title) + v(0.5em)),
    text(fill: self.colors.neutral-darkest, outline(title: none, indent: 1em, depth: self.slide-level, ..args)),
  ))
})


#let new-section-mini-slides(
  self: none,
  fill: rgb("000000"),
  alpha: 60%,
  display-section: false,
  display-subsection: true,
  linebreaks: true,
  short-heading: true,
) = (
  context {
    let headings = query(heading.where(level: 1).or(heading.where(level: 2)))
    let sections = headings.filter(it => it.level == 1)
    if sections == () {
      return
    }
    let first-page = sections.at(0).location().page()
    headings = headings.filter(it => it.location().page() >= first-page)
    let slides = query(<touying-metadata>).filter(it => (
      utils.is-kind(it, "touying-new-slide") and it.location().page() >= first-page
    ))
    let current-page = here().page()
    let current-index = sections.filter(it => it.location().page() <= current-page).len() - 1
    let cols = ()
    let col = ()
    for (hd, next-hd) in headings.zip(headings.slice(1) + (none,)) {
      if hd.outlined == false {
        continue
      }

      let next-page = if next-hd != none {
        next-hd.location().page()
      } else {
        calc.inf
      }
      if hd.level == 1 {
        if col != () {
          cols.push(align(left, col.sum()))
          col = ()
        }
        col.push({
          let body = if short-heading {
            utils.short-heading(self: self, hd) + linebreak()
          } else {
            hd.body + linebreak()
          }
          [#link(hd.location(), body)<touying-link>]
          linebreak()
          while slides.len() > 0 and slides.at(0).location().page() < next-page {
            let slide = slides.remove(0)
            if display-section {
              let next-slide-page = if slides.len() > 0 {
                slides.at(0).location().page()
              } else {
                calc.inf
              }
              if slide.location().page() <= current-page and current-page < next-slide-page {
                [#link(slide.location(), sym.circle.filled)<touying-link>]
              } else {
                [#link(slide.location(), sym.circle)<touying-link>]
              }
            }
          }
          if display-section and display-subsection and linebreaks {
            linebreak()
          }
        })
      } else {
        col.push({
          // A subsection can include several slides. List the heading just once.
          while slides.len() > 0 and slides.at(0).location().page() < next-page {
            let _ = slides.remove(0)
          }
          if display-subsection {
            let dot = if hd.location().page() <= current-page { sym.circle.filled } else { sym.circle }
            let title = if short-heading { utils.short-heading(self: self, hd) } else { hd.body }
            link(hd.location(), text(size: .7em, v(0em) + box(height: .8em, dot) + "  " + title))
          }
          if display-subsection and linebreaks {
            linebreak()
          }
        })
      }
    }
    if col != () {
      cols.push(align(left, col.sum()))
      col = ()
    }
    if current-index < 0 or current-index >= cols.len() {
      cols = cols.map(body => text(fill: fill, body))
    } else {
      cols = cols
        .enumerate()
        .map(pair => {
          let (idx, body) = pair
          if idx == current-index {
            text(fill: fill, size: 1.1em, body)
          } else {
            text(fill: utils.update-alpha(fill, alpha), body)
          }
        })
    }
    set align(top)
    show: block.with(inset: (top: .5em, x: 2em))
    show linebreak: it => it + v(-1em)
    set text(size: .7em)
    grid(columns: cols.map(_ => auto).intersperse(1fr), ..cols.intersperse([]))
  }
)

/// New section slide for the presentation. You can update it by updating the `new-section-slide-fn` argument for `config-common` function.
///
/// Example: `config-common(new-section-slide-fn: new-section-slide.with(numbered: false))`
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
///
/// - title (string): The title of the slide. Default is `utils.i18n-outline-title`.
///
/// - body (array): The contents of the slide.
#let new-section-slide(config: (:), title: utils.i18n-outline-title, ..args, body) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  self = utils.merge-dicts(self, config-page(
    header: grid(
      inset: (x: 1.9em),
      rows: (auto, auto),
      row-gutter: 15%,
      grid(
        columns: (1fr, 35%),
        _header-title(self, section: true),
        align(right + horizon, _skyline(self, 1.5cm)),
      ),
      v(-2cm),
      align(center + horizon, line(length: 100%, stroke: (paint: self.colors.primary, thickness: 1.5pt))),
    ),
    footer: xjtu-footer,
    margin: (top: 8cm, left: 0cm),
  ))
  touying-slide(self: self, config: config, components.adaptive-columns(text(
    hyphenate: false,
    size: 1.2em,
    fill: self.colors.neutral-darkest,
    new-section-mini-slides(
      self: self,
      fill: self.colors.primary,
      alpha: self.store.alpha,
      display-section: false,
      display-subsection: true,
      linebreaks: false,
      short-heading: true,
    ),
  )))
})


/// Focus on some content.
///
/// Example: `#focus-slide[Wake up!]`
///
/// - config (dictionary): The configuration of the slide. You can use `config-xxx` to set the configuration of the slide. For more several configurations, you can use `utils.merge-dicts` to merge them.
#let focus-slide(config: (:), body) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  self = utils.merge-dicts(self, config-common(freeze-slide-counter: true), config-page(
    fill: _palettes.at(self.store.palette).solid,
    margin: 2em,
  ))
  set text(fill: self.colors.neutral-lightest, size: 1.5em)
  touying-slide(self: self, config: config, align(horizon + center, body))
})


#let end-slide(config: (:), body) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self, config,
    config-common(freeze-slide-counter: true, new-section-slide-fn: none),
    config-page(
      margin: 2em,
    ),
  )
  set text(fill: self.colors.primary, size: 1.65em, weight: "bold", hyphenate: false)
  set par(justify: false, leading: .6em)
  let body = {
    set page(background: _campus-background(self))
    // Keep the logo at 32% of the available width and give the text 64%.
    block(width: 96%, grid(
      columns: (1fr, 2fr),
      align: center + horizon,
      _vertical-logo(self), body,
    ))
  }
  touying-slide(self: self, config: config, align(horizon + center, body))
})


#let end-slide-solid(config: (:), body) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(self, config)
  self = utils.merge-dicts(self, config-common(freeze-slide-counter: true), config-page(
    fill: _palettes.at(self.store.palette).solid,
    margin: 2em,
  ))
  set text(fill: white, size: 1.75em, weight: "bold")
  let body = {
    image("vi/xjtu-white.png", width: 23%)
    v(1fr)
    body
    v(1.25fr)
  }
  touying-slide(self: self, config: config, align(top + center, body))
})

/// XJTU theme. Use palette: "red" or "blue", campus: "gate" or "library".
/// campus-opacity controls the linework on light covers and closing slides.
/// navigation accepts "mini-slides", "sidebar", or none.
#let xjtu-theme(
  aspect-ratio: "16-9",
  navigation: "mini-slides",
  font: ("Fira Sans", "KaiTi"),
  font-size: 20pt,
  font-weight: "light",
  math-font: "Fira Math",
  sidebar: (
    width: 10em,
    filled: false,
    numbered: false,
    indent: .5em,
    short-heading: true,
  ),
  mini-slides: (
    height: 6em,
    x: 2em,
    display-section: false,
    display-subsection: true,
    linebreaks: false,
    short-heading: true,
  ),
  footer: none,
  footer-right: context utils.slide-counter.display() + " / " + utils.last-slide-number,
  palette: "red",
  campus: "gate",
  campus-opacity: 15%,
  alpha: 40%,
  subslide-preamble: none,
  ..args,
  body,
) = {
  assert(navigation in ("mini-slides", "sidebar", none), message: "unknown navigation mode")
  let style = xjtu-style(palette: palette, campus: campus)
  assert(0% <= campus-opacity and campus-opacity <= 100%, message: "campus-opacity must be 0% to 100%")
  sidebar = utils.merge-dicts(
    (width: 10em, filled: false, numbered: false, indent: .5em, short-heading: true),
    sidebar,
  )
  mini-slides = utils.merge-dicts(
    (height: 6em, x: 2em, display-section: false, display-subsection: true, linebreaks: false, short-heading: true),
    mini-slides,
  )
  set text(size: font-size, weight: font-weight)
  set par(justify: true, leading: 1.25em)

  set cite(style: "chicago-notes")
  show footnote.entry: set text(.8em)

  show: touying-slides.with(
    config-page(paper: "presentation-" + aspect-ratio, header-ascent: 1.5em, footer-descent: 0em, margin: if navigation
      == "sidebar" {
      (top: 2em, bottom: 1em, x: sidebar.width)
    } else if navigation == "mini-slides" {
      (top: if mini-slides.linebreaks { mini-slides.height } else { 6em }, bottom: 3em, x: mini-slides.x)
    } else {
      (top: 5em, bottom: 2em, x: mini-slides.x)
    }),
    config-common(
      handout: true,
      slide-level: 2,
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
    ),
    config-methods(
      init: (self: none, body) => {
        set text(font: font)
        show math.equation: set text(font: math-font)
        show outline.entry: set block(above: 1em)

        body
      },
      alert: utils.alert-with-primary-color,
    ),
    config-colors(
      neutral-darkest: rgb("#000000"),
      neutral-dark: rgb("#202020"),
      neutral-light: rgb("#f3f3f3"),
      neutral-lightest: rgb("#ffffff"),
    ),
    style,
    config-store(
      campus-opacity: campus-opacity,
      navigation: navigation,
      sidebar: sidebar,
      mini-slides: mini-slides,
      footer: footer,
      footer-right: footer-right,
      alpha: alpha,
      subslide-preamble: subslide-preamble,
    ),
    ..args,
  )

  body
}
