#let reinvoke-flow(pallete) = {
  import "@preview/typart:0.3.0" as ta

  let show-node(c1, c2) = (..args, it) => ta.node(
    fill: c1,
    stroke: 2pt + c2,
    ..args,
    strong(delta: 200, text(fill: c2, it)),
  )

  import ta: *

  typart-theme(line: pallete.on-surface-var)

  let title(..args) = {
    smallcaps(args.at(0))

    if args.len() > 1 {
      h(0.4em)
      text(fill: pallete.on-surface-var, sym.dot)
      h(0.4em)
      text(fill: pallete.on-surface, args.at(1))
    }
  }

  let offline = {
    let node = show-node(pallete.tertiary-container, pallete.on-tertiary-container)

    group(
      title[Offline][document indexing],
      node("doc", (0, 0))[Tool Documents],
      node("qug", (1.5, 0))[Query Generator],
      node("idx", (3, 0))[Tool Index],
      edge("doc", "qug", "idx"),
      stroke: (paint: pallete.tertiary, dash: "dashed"),
    )
  }

  let online = {
    let node = show-node(pallete.secondary-container, pallete.on-secondary-container)

    group(
      title[Online][query intent extraction],
      node("req", (0, 3))[User Request],
      node("imq", (1.5, 3))[Intent Extractor],
      node("int", (3, 3))[Tool Intents],
      edge("req", "imq", "int"),
      // edge("imq", "int", via: ((1.8, 2.85),)),
      // edge("imq", "int", via: ((1.8, 3.15),)),
      stroke: (paint: pallete.secondary, dash: "dashed"),
    )
  }

  let retriever = {
    let node = show-node(pallete.primary-container, pallete.on-primary-container)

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
      stroke: (paint: pallete.primary, dash: "dashed"),
    )
  }

  let output = {
    let node = show-node(pallete.error-container, pallete.on-error-container)

    group(
      title[Output],
      node(
        "tools",
        (2.7, 1.5),
        inset: 1.4em,
        text(size: 1.2em)[Top-$k$ tools],
      ),
      stroke: (paint: pallete.error, dash: "dashed"),
    )
  }

  let arrows = (
    edge("idx", "tid", via: ((4, 0.6), (-0.3, 0.6), (-0.3, 0))),
    edge("int", "tiq", via: ((4, 2.4), (-0.3, 2.4), (-0.3, 0))),
    edge("ret", "tools"),
  )

  flowchart(offline, online, retriever, output, arrows, gap: (7em, 4.4em))
}
