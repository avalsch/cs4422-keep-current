#import "@preview/touying:0.8.0" as touying: *

#import themes.metropolis: *

#import "@preview/octique:0.1.1": octique-inline
#import "@preview/presio:0.3.0": media, speaker-notes

#import "@preview/cetz:0.5.3"

#let title = [Finding the Right Tool]
#let subtitle = [Re-Invoke and Zero-Shot Retrieval for Large LLM Tool Catalogs]

#let colors = (
  neutral-lightest: rgb("#ffffff"),
  neutral: rgb("#70787d"),
  neutral-dark: rgb("#40484c"),
  neutral-darkest: rgb("#171c1f"),

  primary: rgb("#146683"),
  primary-light: rgb("#bfe9ff"),

  secondary: rgb("#4d616c"),

  tertiary: rgb("#5e5b7d"),
)

#set document(title: title, author: "Adrian Valcarcel-Schott")

#show: body => {
  show: metropolis-theme.with(
    aspect-ratio: "16-9",
    footer: self => self.info.institution,
    touying.config-info(
      title: smallcaps(title),
      subtitle: subtitle,
      author: none,
      institution: [CS 4422 Information Retrieval],
    ),
    touying.config-colors(..colors),
    touying.config-methods(
      init: (self: none, body) => {
        // metropolis theme recommended styles
        set text(font: "Fira Sans", weight: "light", size: 20pt)
        show math.equation: set text(font: "Fira Math")
        show raw: set text(font: "Fira Mono")
        set strong(delta: 100)
        set par(justify: true)

        body
      },
    ),
  )

  body
}

#title-slide(author: [
  Adrian Valcarcel-Schott \ #{
    octique-inline("mark-github", width: 0.8em, baseline: 15%)
    h(0.1em)
    text(fill: colors.neutral, baseline: 0.1em)[/]
    h(0.1em)
    link("https://github.com/avalsch")[avalsch]
  }
])

== When Context Wins

#let frame(subslide) = [
  The retriever follows the content, not the intent

  #align(
    center,
    block(
      width: 80%,
      height: 60%,
      cetz.canvas({
        import cetz.draw: *

        let highlight(fill: color, it) = if subslide > 2 {
          std.highlight(fill: fill.saturate(50%).transparentize(67%), it)
        } else {
          it
        }

        content(
          anchor: "north",
          (0, 0),
          box(
            fill: colors.primary-light.transparentize(70%),
            stroke: 1pt + colors.secondary,
            inset: 1em,
            radius: 1em,
          )[
            #align(center)[*USER REQUEST*]

            #quote[
              I'm planning a #highlight(fill: colors.tertiary)[trip to France]. \
              I want to #highlight(fill: colors.primary)[improve my French].
            ]
          ],
          name: "request",
        )

        let wait(it) = if subslide == 1 {
          hide(bounds: true, it)
        } else {
          it
        }

        wait({
          content(
            (14, 0),
            anchor: "north",
            box(
              fill: colors.primary-light.transparentize(70%),
              stroke: 1pt + colors.secondary,
              inset: 1em,
              radius: 1em,
            )[
              #align(center)[*BASELINE RETRIEVER*]

              Returns: \
              #strong(text(fill: red, sym.crossmark)) `travel_assistent`

              #v(0.8em)

              Misses: \
              #strong(text(fill: green, sym.checkmark)) `language-learning`
            ],
            name: "retrieved",
          )

          line(
            (to: "request.east", rel: (0.2, 0)),
            (to: "retrieved.92.825%", rel: (-0.2, 0)),
            stroke: 8pt + colors.primary,
            mark: (end: ">", fill: black),
          )
        })
      }),
    ),
  )

  #let hide(it) = if subslide < 3 {
    std.hide(it)
  } else {
    it
  }

  #hide[
    The retriever incorrectly matches the travel context, not the request to learn.
  ]
]

// stupid touying bug breaks alternatives-fn :(
#alternatives-match(
  range(3).map(i => i + 1).map(i => (str(i), frame(i))).to-dict(),
)
