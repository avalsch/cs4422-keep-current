#import "@preview/typart:0.3.0": *


#let reinvoke-flow(palette) = {
  let show-node(c1, c2) = (..args, it) => node(
    fill: c1,
    stroke: 2pt + c2,
    ..args,
    strong(delta: 200, text(fill: c2, it)),
  )

  typart-theme(line: palette.on-surface-var)

  let title(..args) = {
    smallcaps(args.at(0))

    if args.len() > 1 {
      h(0.4em)
      text(fill: palette.on-surface-var, sym.dot)
      h(0.4em)
      text(fill: palette.on-surface, args.at(1))
    }
  }

  let offline = {
    let node = show-node(palette.tertiary-container, palette.on-tertiary-container)

    group(
      title[Offline][document indexing],
      node("doc", (0, 0))[Tool Documents],
      node("qug", (1, 0))[Query Generator],
      node("qud", (2, 0))[Doc + Query],
      node("idx", (3, 0))[Tool Index],
      edge("doc", "qug", "qud", "idx"),
      stroke: (paint: palette.tertiary, dash: "dashed"),
    )
  }

  let online = {
    let node = show-node(palette.secondary-container, palette.on-secondary-container)

    group(
      title[Online][query intent extraction],
      node("req", (0, 3))[User Request],
      node("imq", (1.5, 3))[Intent Extractor],
      node("int", (3, 3))[Tool Intents],
      edge("req", "imq", "int"),
      // edge("imq", "int", via: ((1.8, 2.85),)),
      // edge("imq", "int", via: ((1.8, 3.15),)),
      stroke: (paint: palette.secondary, dash: "dashed"),
    )
  }

  let retriever = {
    let node = show-node(palette.primary-container, palette.on-primary-container)

    group(
      title[Retriever][rank tools],
      node("tid", (0.4, 1.2))[Tool Index (Document)],
      node("tiq", (0.4, 1.8))[Tool Intents (Query)],

      node(
        "ret",
        (1.5, 1.5),
        inset: 1.2em,
      )[
        #text(size: 1.2em)[Scoring] \ BM25 / Dense
      ],
      edge("tid", "ret"),
      edge("tiq", "ret"),
      stroke: (paint: palette.primary, dash: "dashed"),
    )
  }

  let output = {
    let node = show-node(palette.error-container, palette.on-error-container)

    group(
      title[Output],
      node(
        "tools",
        (2.7, 1.5),
        inset: 1.4em,
        text(size: 1.2em)[Top-$k$ tools],
      ),
      stroke: (paint: palette.error, dash: "dashed"),
    )
  }

  let arrows = (
    edge("idx", "tid", via: ((4, 0.6), (-0.3, 0.6), (-0.3, 0))),
    edge("int", "tiq", via: ((4, 2.4), (-0.3, 2.4), (-0.3, 0))),
    edge("ret", "tools"),
  )

  flowchart(offline, online, retriever, output, arrows, gap: (0em, 4.4em))
}
