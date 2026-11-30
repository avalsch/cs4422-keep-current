#import "@preview/touying:0.8.0" as touying: *

#import themes.metropolis: *

#import "@preview/octique:0.1.1": octique-inline
#import "@preview/presio:0.3.0": media, speaker-notes

#import "@preview/pinit:0.2.2": *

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
  secondary-light: rgb("#d0e6f2"),

  tertiary: rgb("#5e5b7d"),
  tertiary-light: rgb("#e4dfff"),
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

#let arr = sym.arrow

#let center-smallcaps(fill: colors.primary, ..args) = align(center, smallcaps(strong(text(
  size: 1.1em,
  fill: fill,
  ..args,
))))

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
  The retriever follows the content, not the intent.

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
            stroke: 1pt + colors.primary,
            inset: 1em,
            radius: 1em,
          )[
            #center-smallcaps[User Request]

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
              fill: colors.tertiary-light.transparentize(70%),
              stroke: 1pt + colors.tertiary,
              inset: 1em,
              radius: 1em,
            )[
              #center-smallcaps(fill: colors.tertiary)[Baseline Retriever]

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

== Two Inputs, One Ranked Tool List

#import "@preview/fletcher:0.5.8" as fletcher: edge, node

#let fletcher-diagram = touying-reduce.with(fletcher)

#align(center, fletcher-diagram(
  spacing: (2.8em, 3.5em),
  node-stroke: 0.8pt + colors.secondary,
  node-corner-radius: 0.2em,
  node-inset: 0.6em,
  node-outset: 0.6em,
  edge-stroke: 1.6pt + colors.neutral-darkest,
  {
    node((0, 0), fill: colors.tertiary-light)[Tool Documents]
    edge("-|>")
    node((1, 0), fill: colors.tertiary-light)[Generate 10 queries]
    edge("-|>")
    node(
      (2, 0),
      stroke: 1.4pt + colors.tertiary,
      extrude: (0, 1.4),
      fill: colors.tertiary-light,
      strong(text(fill: colors.tertiary)[Tool Index]),
    )

    node(
      enclose: ((0, 0), (1, 0), (2, 0)),
      fill: colors.tertiary-light.transparentize(70%),
      stroke: 1pt,
      inset: 1.2em,
      corner-radius: 1em,
      snap: -1,
      place(
        top + center,
        dy: -2.2em,
        box(
          inset: 0.4em,
          radius: 0.4em,
          fill: colors.tertiary-light,
          stroke: 1pt + colors.tertiary,
          center-smallcaps(fill: colors.tertiary)[Prepare the Tool Catalog],
        ),
      ),
    )

    pause

    node((0, 3), fill: colors.primary-light)[User Request]
    edge("-|>")
    node((1, 3), fill: colors.primary-light)[Extract Intents]
    edge("-|>")
    node((2, 3), stroke: 1.4pt + colors.primary, extrude: (0, 1.4), fill: colors.primary-light)[*Intents*]

    node(
      enclose: ((0, 3), (1, 3), (2, 3)),
      fill: colors.primary-light.transparentize(70%),
      stroke: 1pt,
      inset: 1.2em,
      corner-radius: 1em,
      snap: -1,
      place(
        top + center,
        dy: -2.2em,
        box(
          inset: 0.4em,
          radius: 0.4em,
          fill: colors.primary-light,
          stroke: 1pt + colors.primary,
          center-smallcaps(fill: colors.primary)[Process Each Request],
        ),
      ),
    )
  },
))

// ---

// #place(
//   top + center,
//   dy: 1.4em,
//   box(
//     fill: colors.primary-light.transparentize(70%),
//     stroke: 1pt + colors.secondary,
//     inset: 1em,
//     radius: 0.4em,
//   )[
//     #place(
//       center,
//       dy: -2em,
//       box(
//         inset: 0.4em,
//         radius: 0.4em,
//         fill: colors.primary-light,
//         stroke: 1pt + colors.secondary,
//         center-smallcaps(fill: colors.primary)[Prepare the Tool Catalog],
//       ),
//     )

//     #v(0.2em)

//     Tool documents #arr.r Generate 10 queries per tool #arr.r *TOOL INDEX*  ],
// )

// #pause

// #place(
//   bottom + center,
//   dy: -1em,
//   box(
//     fill: colors.tertiary-light.transparentize(70%),
//     stroke: 1pt + colors.tertiary,
//     inset: 1em,
//     radius: 0.4em,
//   )[
//     #place(
//       center,
//       dy: -2em,
//       box(
//         inset: 0.4em,
//         radius: 0.4em,
//         fill: colors.tertiary-light,
//         stroke: 1pt + colors.tertiary,
//         center-smallcaps(fill: colors.tertiary)[Process Each Request],
//       ),
//     )

//     #v(0.2em)

//     User request #arr.r Extract distinct intents #arr.r *INTENT 1, INTENT 2, ...*

//   ],
// )

// #pause

// #place(
//   horizon + center,
//   dx: 6em,
//   box(
//     fill: colors.secondary-light,
//     stroke: 1pt + colors.secondary,
//     inset: 1em,
//     radius: 0.4em,
//   )[
//     Match each intent to the index
//   ]
// )


// #pause

// #place(horizon + center,
// dx: -10em,
//  box(
//   stroke: 1pt + colors.neutral-dark,
//   inset: 1em,
//   radius: 0.4em
// )[
//   Top-$k$ tools
// ])
