## Usage

```heex
<.time_chart
  id="orders"
  title="Orders this week"
  series={[%{name: "Orders", color: "chart-1"}]}
  data={[%{label: "Mon", values: [4]}, %{label: "Tue", values: [7]}]}
/>
```

Each row of `data` has one value for each series, in order.

## Which chart

`time_chart/1` is for counts over time with no chart library. For lines, areas and pies see `chart/1`.
