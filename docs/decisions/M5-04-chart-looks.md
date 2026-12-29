# M5-04: the looks of a chart are names

Written on 29 Dec 2026. It builds on M4-05 (the chart colours) and M5-03 (movement and its switch).

## Decision

**A look is a named attribute of `chart`, and a series can name its own.** `fill`, `stroke`, `glow` and `dots` hold for
the whole chart; the same key inside one series of `options` holds for that one. A typo raises on the server. The rest
belongs to the chart as a whole: `reveal`, `highlight`, `trace`, `legend`, `legend_shape`, `tooltip`, `background`,
`brush`, `group`, `loading`, `on_select`. Without them a chart is drawn as before.

**One component, no component per kind of chart.** The option map stays an ordinary ECharts map, so whatever ECharts
can do can still be written. The names are turned into ordinary options in the hook.

**The entrance uncovers the finished drawing.** ECharts grows each part of a stack from its own base, and a growing bar
shows a value that is not true. `reveal` moves a clip or a mask over a chart that is already right. It runs once, when
the chart is first seen, follows `--motion`, and is absent under reduced motion. A page that is printed does not wait.

**`flowing` dashes run for four seconds,** then rest, and run again under the pointer. Nothing moves for longer than five
seconds on its own.

**`pending` is one series.** The line has every value, and gaps in the colour of the page are laid over its last part. With a
second, dashed series the tooltip, the legend and the highlight would each have shown two. A line in a stack is not
dashed: a second line would be added to the sum.

**A heatmap has one colour, from faint to full.** It says more or less, not which kind. **A flow colours its first
column** and leaves the rest grey: a colour for each node needs more hues than anyone can tell apart, and the
question is where something came from.

**A glow is left out on a line without height.** An SVG filter on a flat line hides the line. After a zoom it is checked again.

**Three repairs on the way**, for every chart: on a page that runs from right to left the browser anchored each label at its
other end, over the bars; a label below a chart without room under it lost the tails of its letters; and the edge of a name
beside a slice was white in dark mode.

## Taken as an idea, and what is different

The abilities follow an open-source gallery of React charts on the same library. No code was taken: its charts are
React components with their own option builders. Named fills, the open end of a line, the entrances, the strip and the
flowing dashes are ideas from there. Different here: names the server can choose and check, the entrance, the four seconds,
the heat scale, the colours of a flow, Kiswahili month names, and a hidden table with the numbers.

## Left out

- **Two value axes side by side.** Where two lines cross then depends on the scales, not on the data. Two charts with
  the same `group` say it honestly.
- **A bar that widens under the pointer.** At rest it shows less, and `highlight` does the same work.
- **A series that stays chosen after a click.** `on_select` tells the server, which can redraw with another `fill`; a press
  in the legend already hides a series.
- **A function that writes labels.** Options are data; `formatterKind` and `valueKind` name the two that are needed.

## Known limits

The blocks of `blocks` share one raster over the whole drawing, so the top block of a bar is cut where its value is. It can
be thin. Rounding it up to a whole block would show a wrong value.

## How to check it again

`e2e/tests/chart_looks.spec.ts`, `e2e/tests/chart_reveal.spec.ts` and `docs/test/components/chart_test.exs`.
