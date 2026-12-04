#import "@preview/touying:0.8.0" as touying: *

#import themes.metropolis: *

#import "@preview/octique:0.1.1": octique-inline
#import "@preview/presio:0.3.0": media, speaker-notes

#import "@preview/pinit:0.2.2": *

#let title = [Finding the Right Tool]
#let subtitle = [Re-Invoke and Zero-Shot Retrieval for Large LLM Tool Catalogs]

#let palette = (
  primary: rgb("#006973"),
  primary-container: rgb("#9ef0fc"),
  on-primary: white,
  on-primary-container: rgb("#004f57"),

  secondary: rgb("#4a6266"),
  secondary-container: rgb("#cde7ec"),
  on-secondary: white,
  on-secondary-container: rgb("#334b4e"),

  tertiary: rgb("#525e7d"),
  tertiary-container: rgb("#d9e2ff"),
  on-tertiary: white,
  on-tertiary-container: rgb("#3a4664"),

  error: rgb("#ba1a1a"),
  error-container: rgb("#ffdad6"),
  on-error: white,
  on-error-container: rgb("#93000a"),

  surface-dim: rgb("#d5dbdc"),
  surface: rgb("#f5fafb"),
  surface-bright: rgb("#f5fafb"),

  on-surface: rgb("#171d1e"),
  on-surface-var: rgb("#3f484a"),
  outline: rgb("#6f797a"),
  outline-variant: rgb("#bfc8ca"),

  inverse-surface: rgb("#2b3132"),
  inverse-on-surface: rgb("#ecf2f3"),
  inverse-primary: rgb("#81d3df"),

  scrim: black,
  shadow: black,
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
    touying.config-colors(
      primary: palette.primary,
      primary-light: palette.primary-container,

      secondary: palette.secondary,
      secondary-light: palette.secondary-container,

      neutral-lightest: palette.surface,
      neutral-dark: palette.on-surface-var,
      neutral-darkest: palette.on-surface,
    ),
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

#let center-smallcaps(fill: palette.primary, ..args) = align(
  center,
  smallcaps(strong(text(
    size: 1.1em,
    fill: fill,
    ..args,
  ))),
)


#title-slide(author: [
  Adrian Valcarcel-Schott \ #{
    octique-inline("mark-github", width: 0.8em, baseline: 15%)
    h(0.1em)
    text(fill: palette.on-surface-var, baseline: 0.1em)[/]
    h(0.1em)
    link("https://github.com/avalsch")[avalsch]
  }
])


== When Context Wins

#slide(self => [
  #let (uncover, alternatives-match) = utils.methods(self)

  The retriever follows the content, not the intent.

  #v(67%) // reserve space for the canvas

  #let highlight(fill: color, it) = alternatives-match(
    ("1-2": it, "3-": std.highlight(fill: fill, it)),
  )

  #place(top + left, dx: 3em, dy: 4.5em, box(
    fill: palette.secondary-container,
    stroke: 1pt + palette.secondary,
    inset: 1em,
    radius: 1em,
  )[
    #center-smallcaps[User Request]

    #quote[
      I'm planning a #highlight(fill: palette.error-container)[trip to France]. \
      I want to #highlight(fill: palette.primary-container)[improve my French].
    ]
  ])

  #uncover("2-", place(center + horizon, simple-arrow(
    stroke: 0.2em + palette.on-surface-var,
    start: (2.5em, -2em),
    end: (6em, -2em),
  )))

  #uncover("2-", place(top + right, dx: -4em, dy: 4.5em, align(top + left, box(
    fill: palette.tertiary-container,
    stroke: 1pt + palette.tertiary,
    inset: 1em,
    radius: 1em,
  )[
    #center-smallcaps(fill: palette.tertiary)[Baseline Retriever]

    Returns: \  #strong(delta: 500, text(fill: palette.error, sym.crossmark))
    #highlight(fill: palette.error-container)[`travel_assistant`]

    #{ pause * 3 }

    #v(0.4em)

    Misses: \ #strong(delta: 500, text(fill: palette.primary, sym.checkmark))
    #highlight(fill: palette.primary-container)[`language_learning`]

  ])))

  #pause

  The retriever incorrectly matches the travel context, not the request to learn.

  #speaker-notes[
    - talking to agent

    - explain LLM tools, large corpus

    - explain LLM context limit briefly

    - RAG for tools

    - intents vs context
  ]
])


== One Request, Multiple Tool Intents

#align(center, emph[
  #set text(size: 1.1em)

  "I want to book a flight to New York City and rent a sedan in New York City."
])

#pause

#v(2em)

#let card(
  fill: color,
  title-fill: color,
  title-bg-fill: color,
  width: 80%,
  height: auto,
  title,
  content,
) = {
  box(
    width: width,
    height: height,
    radius: (top: 1em, bottom: 0.4em),
    fill: fill,
    {
      box(
        width: 100%,
        inset: 1em,
        radius: (top: 1em),
        fill: title-bg-fill,
        text(
          size: 1.1em,
          weight: 400,
          fill: title-fill,
          title,
        ),
      )

      align(left, box(inset: (top: 0em, rest: 1em), content))
    },
  )
}

#side-by-side(
  align: center,
  card(
    fill: palette.primary-container,
    title-fill: palette.on-primary,
    title-bg-fill: palette.primary,
  )[Intent 1][Book a flight to New York City],
  card(
    fill: palette.tertiary-container,
    title-fill: palette.on-tertiary,
    title-bg-fill: palette.tertiary,
  )[Intent 2][Rent a sedan in New York City],
)

#pause
#v(2em)

#align(center)[Separate the needs before matching them to tools.]

#speaker-notes[
  - extract intents from query

  - also filters irrelevant context
]

== User Phrasing $!=$ Documentation

#import "@preview/typart:0.3.0" as ta

#align(
  center,
  text(size: 1.4em)[User requests often don't align with a tool's documentation.],
)

#pause
#v(0.4em)

#ta.opposing(
  text-size: 0.8em,
  width: 100%,
  item-height: 6em,
  palette: (palette.primary, palette.tertiary),
  shadow: false,
  list(
    box[
      #smallcaps[Tool Document]

      #set align(left)
      #set text(size: 0.8em, weight: 400)

      #text(weight: 500, `search_flights`):

      Find all flights between origin and destination.

    ],
    box(inset: (x: 0.6em))[
      #smallcaps[User Query]

      #set align(left)
      #set text(size: 0.8em, weight: 400)
      #set par(justify: true)

      _"I want to fly from NYC to San Francisco tomorrow between 8 and 10 AM."_

      #v(0.8em)
    ],
  ),
)

#pause
#v(0.4em)

#align(center, text(size: 1.4em)[_What can we do?_])

#focus-slide(text(size: 1.2em, weight: 500)[Generate User Queries])

#align(center, text(size: 1.2em, ta.flow(
  palette: (palette.primary, palette.tertiary, palette.error, palette.secondary),
  accent: palette.on-surface-var,
  width: 100%,
  item-width: 8em,
)[
  - Tool Document
  - Generate User Queries
  - Append Query To Document
  - Combine Each Document Copy
]))

#pause
#v(2em)

#align(center)[_For dense retrieval, embed each copy, then average the embeddings._]

#speaker-notes[
  - user queries generated via LLM

  - add user-like phrasing, keep original documentation

  - create multiple copies of each document, appending query at end

  - combine copies into single document (averaged) for retrieval, used to represent the tool
]

== Two Inputs, One Ranked Tool List

#import "assets/reinvoke-flow.typ": reinvoke-flow

#align(center + horizon, reinvoke-flow(palette))

#v(0.4em)

#speaker-notes[
  walk through diagram

  lead into how rankings works
]


== Ranking Tools

#ta.hlist(
  palette: (palette.primary, palette.tertiary),
  list(
    [$I_1$: Book a flight to New York City],
    [$I_2$: Rent a sedan in New York City],
  ),
)

#pause
#v(1em)


#show table.header: set table.cell(align: center)

#align(center, table(
  align: center,
  stroke: none,
  columns: 6,
  row-gutter: 0.4em,
  column-gutter: 1.6em,
  table.header([*Candidate Tool*], [*$I_1$*], [*$I_2$*], [*$I_1$ tuple*], [*$I_2$ tuple*], [*best tuple*]),
  table.hline(),
  align(left)[Book flight], [*0.90*], [0.20], [(3, 0.90)], [(1, 0.20)], [(3, 0.90)],
  align(left)[Travel assistant], [0.75], [0.70], [(2, 0.75)], [(2, 0.70)], [(2, 0.75)],
  align(left)[Car rental], [0.30], [*0.85*], [(1, 0.30)], [(3, 0.85)], [(3, 0.85)],
))

#pause
#v(1em)

#align(center, text(
  size: 1.4em,
  fill: palette.error,
  weight: 400,
)[Top 2: #h(0.4em) Book flight #h(0.2em) #sym.dot #h(0.2em) Car rental])

#speaker-notes[
  - rank tools separately for each intent

  - ranking uses (reversed rank, similarity) tuple

  - highest reversed rank wins, similarity tie-breaks

  - tool keeps its highest score across intents

  - lead into: but does it work?
]


== Evidence

#show figure.caption: set text(size: 0.53em)

#figure(
  {
    import "assets/reinvoke-plot.typ": diagram
    diagram(
      cycle: (palette.primary, palette.tertiary),
      width: 100%,
      height: 85%,
    )
  },
  caption: [
    nDCG\@5 on ToolBench I1–I3 and ToolE single- and multi-tool retrieval. The dense baseline uses Vertex AI text embeddings; Re-Invoke uses the same embedding retriever with text-bison for query generation and intent extraction. E-S and E-M denote ToolE single-tool and multi-tool. Values are from Table 1 of @chen-2024-reinvoke.
  ],
)

#speaker-notes[
  - Re-Invoke improves nDCG@5 on all 5 splits, gains vary

  - I1/I2/I3: ToolBench

  - E-S/E-M: ToolE

  - both benchmarks test tool retrieval only

  - on full-pipeline, ReInvoke: 56.07%, ToolLLM: 52.63%, 52.13% without retriever
]


#focus-slide[
  #text(weight: 500)[Re-Invoke improves nDCG\@5 on all five splits]
]


== Costs & Limits

#side-by-side(align: top)[
  #align(
    center,
    text(
      size: 1.4em,
      fill: palette.error,
      weight: 500,
    )[Added processing: #h(2em)],
  )

  #set terms(spacing: 2em)

  #v(1em)

  / Offline: generate 10 queries per tool

  / Online: LLM call to extract intents

  / Not reported: per-query latency/cost
][
  #align(
    center,
    text(size: 1.4em, fill: palette.error, weight: 500)[Failure modes: #h(2em)],
  )

  #set par(spacing: 2em)

  #v(0.6em)

  Similar tools can be confused

  Incomplete API docs #sym.arrow.r.double weaker query gen

  Tool discovery #sym.arrow.r.double.not successful task
]

#v(1em)


== When To Reach For It

#side-by-side(
  align: top + center,
  card(
    width: 100%,
    height: 76%,
    fill: palette.tertiary-container,
    title-fill: palette.on-tertiary,
    title-bg-fill: palette.tertiary,
  )[Re-Invoke fits when...][
    - The catalog is large/unmanageable

    - Compound requests with multiple tool needs or extraneous context

    - No labeled retrieval examples

    - Clear/complete tool documentation

    - LLM call/indexing cost acceptable
  ],
  {
    card(
      width: 100%,
      fill: palette.error-container,
      title-fill: palette.on-error,
      title-bg-fill: palette.error,
    )[Prefer another option if...][
      - The catalog is small/manageable

      - Clear, user-like documentation

      - Requests are simple, single-intent

      - Low latency or cost are high priority
    ]

    pause
    v(0.4em)

    align(left, block(inset: (x: 1.2em))[
      Labeled retrieval data: *ToolLLM*

      Hierarchical exploration: *AnyTool*
    ])
  },
)

#speaker-notes[
  - Re-Invoke fits large catalogs, requests have many tool intents or distracting context, no query-tool examples

  - assumes tool docs useful enough to generate good queries

  - tradeoff: extra work - query generation + indexing offline, LLM call for intent extraction @ request time

  - if catalog manageable, descriptions clear, or most requests one tool, Re-Invoke overkill

  - labeled examples available: ToolLLM (trained retriever)

  - hierarchical exploration/retries: AnyTool (but more calls)

  - challenge = producing correct API calls: Gorilla
]


#slide(
  align: top + left,
  title: [References],
  {
    v(0.6em)
    text(
      size: 0.76em,
      bibliography("refs.yml", style: "ieee", full: true, title: none),
    )
  },
)


#focus-slide[
  #text(size: 2.8em, weight: 400)[Questions?]

  #v(-1.2em)

  #import "@preview/zebra:0.1.0": qrcode

  #let item(url, content) = {
    qrcode(width: 5em, fill: palette.on-secondary, url)
    v(-0.6em)
    link(url, text(size: 0.8em, content))
  }

  #grid(
    align: top + center,
    columns: (8em, 8em),
    item(
      "https://doi.org/10.48550/arXiv.2408.01875",
    )[Re-Invoke \ arXiv],
    item(
      "https://github.com/avalsch/cs4422-keep-current",
    )[Paper/Slides \ GitHub],
  )

  #speaker-notes[
    - zero-shot: no trained retriever, uses pretrained LLMs + embeddings

    - intent extractor: returns natural-language tool intents; splits needs and removes irrelevant context

    - why synthetic queries: add user-like phrasing to tool docs while retaining original doc

    - why 10 queries per tool: paper's selected setup, ablation generally improved from 1-5-10

    - models used: text-bison for query/intent extraction, Vertex AI text embeddings for dense retrieval. also tested others
  ]
]
