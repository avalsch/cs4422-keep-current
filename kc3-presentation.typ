#import "@preview/touying:0.8.0" as touying: *

#import themes.metropolis: *

#import "@preview/octique:0.1.1": octique-inline
#import "@preview/presio:0.3.0": media, speaker-notes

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
