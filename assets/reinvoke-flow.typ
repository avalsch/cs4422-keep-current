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
      node("idx", (4, 0))[Tool Index],
      edge("doc", "idx"),
      stroke: (paint: pallete.tertiary, dash: "dashed"),
    )
  }

  let online = {
    let node = show-node(pallete.secondary-container, pallete.on-secondary-container)

    group(
      title[Online][query intent extraction],
      node(
        "req",
        (0, 3),
      )[User Request],
      node(
        "int",
        (4, 3),
      )[Tool Intents],
      edge("req", "int"),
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
        (1.8, 1.5),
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
        (3.8, 1.5),
        inset: 1.4em,
        text(size: 1.2em)[Top-$k$ tools],
      ),
      stroke: (paint: pallete.error, dash: "dashed"),
    )
  }

  let arrows = (
    edge("idx", "tid", via: ((4, 0.6), (-0.4, 0.6), (-0.4, 0))),
    edge("int", "tiq", via: ((4, 2.4), (-0.4, 2.4), (-0.4, 0))),
    edge("ret", "tools"),
  )

  flowchart(offline, online, retriever, output, arrows, gap: (4.5em, 4.4em))
}
