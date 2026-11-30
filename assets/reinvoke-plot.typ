#import "@preview/lilaq:0.6.0" as lq

#let diagram = lq.diagram.with(
  ylim: (0.2, 0.9),
  legend: (position: top + left),
  xlabel: [Benchmark split],
  ylabel: [nDCG\@5],
  xaxis: (
    ticks: ("I1", "I2", "I3", "E-S", "E-M").enumerate(),
    subticks: none,
  ),
  lq.bar(
    range(5),
    (0.5962, 0.3880, 0.4633, 0.6522, 0.5296),
    offset: -0.2,
    width: 0.35,
    label: [Dense baseline],
  ),
  lq.bar(
    range(5),
    (0.6110, 0.5379, 0.5955, 0.7821, 0.7231),
    offset: 0.2,
    width: 0.35,
    label: [Re-Invoke],
  ),
)