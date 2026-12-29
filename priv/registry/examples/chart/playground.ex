defmodule MojaUI.Examples.Chart.Playground do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Label
  import MojaUI.Components.NativeSelect
  import MojaUI.Components.Segmented
  import MojaUI.Components.Switch

  @kinds ~w(area bar line pie radar)
  # What each choice may be. The first is what the chart does without it.
  @choices [
    fill: ~w(solid gradient fade duotone outline dots lines hatched checks blocks),
    stroke: ~w(solid dashed flowing),
    dots: ~w(none dot ring square diamond halo),
    legend: ~w(bottom top start end none),
    legend_shape: ~w(dot square bar ring),
    tooltip: ~w(card glass inverse none),
    background: ~w(none dots grid lines checks),
    reveal: ~w(none start end center edges up sweep)
  ]
  @start %{
    "fill" => "gradient",
    "stroke" => "solid",
    "dots" => "none",
    "legend" => "bottom",
    "legend_shape" => "dot",
    "tooltip" => "glass",
    "background" => "dots",
    "reveal" => "start",
    "glow" => "false",
    "highlight" => "false"
  }

  def title, do: dgettext("examples", "Playground")

  def description,
    do: dgettext("examples", "Every look is a name. Choose, watch the chart, and take the line.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, kind: "area", look: @start, run: 0)}

  @impl true
  def handle_event("kind", %{"value" => kind}, socket) when kind in @kinds,
    do: {:noreply, assign(socket, kind: kind)}

  def handle_event("look", params, socket) do
    before = socket.assigns.look
    look = Map.merge(before, Map.filter(params, &allowed?/1))
    # The entrance is played once for each chart, so another one needs a new chart.
    run = if look["reveal"] == before["reveal"], do: 0, else: 1
    {:noreply, assign(socket, look: look, run: socket.assigns.run + run)}
  end

  def handle_event("again", _params, socket),
    do: {:noreply, assign(socket, run: socket.assigns.run + 1)}

  defp allowed?({name, value}) when name in ~w(glow highlight), do: value in ~w(true false)

  defp allowed?({name, value}),
    do: Enum.any?(@choices, &(to_string(elem(&1, 0)) == name and value in elem(&1, 1)))

  # Which choices do something for which kind of chart.
  defp off?(kind, :fill), do: kind == "line"
  defp off?(kind, :stroke), do: kind in ~w(bar pie)
  defp off?(kind, :dots), do: kind in ~w(bar pie)
  defp off?(_kind, _name), do: false

  @impl true
  def render(assigns) do
    %{kind: kind, look: look} = assigns

    months = [
      dgettext("examples", "Jan"),
      dgettext("examples", "Feb"),
      dgettext("examples", "Mar"),
      dgettext("examples", "Apr"),
      dgettext("examples", "May"),
      dgettext("examples", "Jun")
    ]

    series = [
      {dgettext("examples", "Staff"), [290, 345, 258, 350, 335, 354]},
      {dgettext("examples", "Assistant"), [130, 165, 210, 240, 305, 348]},
      {dgettext("examples", "Partners"), [84, 72, 96, 118, 104, 131]}
    ]

    assigns =
      assign(assigns,
        kinds:
          for {value, label} <- [
                {"area", dgettext("examples", "Area")},
                {"bar", dgettext("examples", "Bar")},
                {"line", dgettext("examples", "Line")},
                {"pie", dgettext("examples", "Pie")},
                {"radar", dgettext("examples", "Radar")}
              ] do
            %{value: value, label: label}
          end,
        selects:
          for {name, values} <- @choices do
            {name, name_of(name), Enum.map(values, &{word(name, &1), &1}), off?(kind, name)}
          end,
        headers: [dgettext("examples", "Month") | Enum.map(series, &elem(&1, 0))],
        rows: Enum.zip_with([months | Enum.map(series, &elem(&1, 1))], & &1),
        options: options(kind, look["legend"], months, series),
        code: code(kind, look)
      )

    ~H"""
    <div id={@id} class="w-full p-6">
      <.card class="gap-0 overflow-hidden py-0">
        <div class="flex flex-wrap items-center justify-between gap-4 border-b px-6 py-4">
          <.card_header class="flex-1 basis-64 px-0">
            <.card_title>{title()}</.card_title>
            <.card_description>{description()}</.card_description>
          </.card_header>
          <.segmented_tabs
            id={"#{@id}-kind"}
            label={dgettext("examples", "Kind of chart")}
            items={@kinds}
            value={@kind}
            on_change="kind"
            target={@myself}
          />
        </div>
        <div class="grid md:grid-cols-[minmax(0,1fr)_20rem] lg:grid-cols-[minmax(0,1fr)_22rem]">
          <div class="flex min-w-0 flex-col justify-between gap-6 p-6">
            <.chart
              id={"#{@id}-chart-#{@run}"}
              class="h-80 md:h-100"
              label={dgettext("examples", "Answered calls, January to June")}
              headers={@headers}
              rows={@rows}
              options={@options}
              fill={@look["fill"]}
              stroke={@look["stroke"]}
              dots={@look["dots"]}
              glow={@look["glow"] == "true"}
              highlight={@look["highlight"] == "true"}
              legend={@look["legend"]}
              legend_shape={@look["legend_shape"]}
              tooltip={@look["tooltip"]}
              background={@look["background"]}
              reveal={@look["reveal"]}
            />
            <.code_block
              id={"#{@id}-code"}
              code={@code}
              wrap
              size="sm"
              copy_label={dgettext("examples", "Copy the line")}
            />
          </div>
          <form
            id={"#{@id}-look"}
            phx-change="look"
            phx-submit="look"
            phx-target={@myself}
            class="grid content-start gap-3 border-t p-6 md:border-s md:border-t-0"
          >
            <div
              :for={{name, label, options, off} <- @selects}
              class="grid grid-cols-[6.5rem_minmax(0,1fr)] items-center gap-3"
            >
              <.label for={"#{@id}-#{name}"} class="text-xs">{label}</.label>
              <.native_select
                id={"#{@id}-#{name}"}
                name={name}
                size="sm"
                value={@look[to_string(name)]}
                options={options}
                disabled={off}
                wrapper_class="w-full"
              />
            </div>
            <div
              :for={
                {name, label} <- [
                  {"glow", dgettext("examples", "Glow")},
                  {"highlight", dgettext("examples", "Dim the others")}
                ]
              }
              class="grid h-8 grid-cols-[6.5rem_minmax(0,1fr)] items-center gap-3"
            >
              <.label for={"#{@id}-#{name}"} class="text-xs">{label}</.label>
              <.switch id={"#{@id}-#{name}"} name={name} size="sm" checked={@look[name] == "true"} />
            </div>
            <.button
              id={"#{@id}-again"}
              variant="outline"
              size="sm"
              class="mt-1"
              disabled={@look["reveal"] == "none"}
              phx-click="again"
              phx-target={@myself}
            >
              {dgettext("examples", "Play again")}
            </.button>
          </form>
        </div>
      </.card>
    </div>
    """
  end

  defp name_of(:fill), do: dgettext("examples", "Fill")
  defp name_of(:stroke), do: dgettext("examples", "Stroke")
  defp name_of(:dots), do: dgettext("examples", "Dots")
  defp name_of(:legend), do: dgettext("examples", "Legend")
  defp name_of(:legend_shape), do: dgettext("examples", "Legend marks")
  defp name_of(:tooltip), do: dgettext("examples", "Tooltip")
  defp name_of(:background), do: dgettext("examples", "Background")
  defp name_of(:reveal), do: dgettext("examples", "Entrance")

  # From which side it comes, not where it stands.
  defp word(:reveal, "start"), do: dgettext("examples", "From the start side")
  defp word(:reveal, "end"), do: dgettext("examples", "From the end side")
  defp word(_name, value), do: word(value)

  defp word("solid"), do: dgettext("examples", "Solid")
  defp word("gradient"), do: dgettext("examples", "Gradient")
  defp word("fade"), do: dgettext("examples", "Fade")
  defp word("duotone"), do: dgettext("examples", "Two tones")
  defp word("outline"), do: dgettext("examples", "Outline")
  defp word("dots"), do: dgettext("examples", "Dots")
  defp word("lines"), do: dgettext("examples", "Lines")
  defp word("hatched"), do: dgettext("examples", "Stripes")
  defp word("checks"), do: dgettext("examples", "Checks")
  defp word("blocks"), do: dgettext("examples", "Blocks")
  defp word("dashed"), do: dgettext("examples", "Dashed")
  defp word("flowing"), do: dgettext("examples", "Flowing")
  defp word("none"), do: dgettext("examples", "None")
  defp word("dot"), do: dgettext("examples", "Dot")
  defp word("ring"), do: dgettext("examples", "Ring")
  defp word("square"), do: dgettext("examples", "Square")
  defp word("halo"), do: dgettext("examples", "Halo")
  defp word("diamond"), do: dgettext("examples", "Diamond")
  defp word("bar"), do: dgettext("examples", "Bar")
  defp word("grid"), do: dgettext("examples", "Grid")
  defp word("bottom"), do: dgettext("examples", "Below")
  defp word("top"), do: dgettext("examples", "Above")
  defp word("start"), do: dgettext("examples", "At the start")
  defp word("end"), do: dgettext("examples", "At the end")
  defp word("center"), do: dgettext("examples", "From the middle")
  defp word("edges"), do: dgettext("examples", "From both edges")
  defp word("up"), do: dgettext("examples", "From below")
  defp word("sweep"), do: dgettext("examples", "Like a clock hand")
  defp word("card"), do: dgettext("examples", "Card")
  defp word("glass"), do: dgettext("examples", "Frosted glass")
  defp word("inverse"), do: dgettext("examples", "Opposite tone")

  defp options("pie", legend, _months, series) do
    %{
      tooltip: %{trigger: "item"},
      series: [
        %{
          name: dgettext("examples", "Answered"),
          type: "pie",
          radius: ["42%", "72%"],
          center: center(legend),
          padAngle: 3,
          itemStyle: %{borderRadius: 8},
          label: %{show: false},
          data: for({name, calls} <- series, do: %{name: name, value: Enum.sum(calls)})
        }
      ]
    }
  end

  defp options("radar", legend, months, series) do
    %{
      tooltip: %{trigger: "item"},
      radar: %{
        indicator: Enum.map(months, &%{name: &1, max: 360}),
        radius: "60%",
        center: center(legend)
      },
      series: [
        %{
          type: "radar",
          data: for({name, calls} <- series, do: %{name: name, value: calls})
        }
      ]
    }
  end

  defp options(kind, _legend, months, series) do
    %{
      tooltip: %{
        trigger: "axis",
        axisPointer: %{type: if(kind == "bar", do: "shadow", else: "line")}
      },
      xAxis: %{
        type: "category",
        data: months,
        boundaryGap: kind == "bar",
        axisLine: %{show: false}
      },
      yAxis: %{type: "value", splitNumber: 3},
      series: for({name, calls} <- series, do: series(kind, name, calls))
    }
  end

  defp series("bar", name, calls) do
    %{
      name: name,
      type: "bar",
      data: calls,
      barGap: "12%",
      itemStyle: %{borderRadius: [4, 4, 0, 0]}
    }
  end

  defp series(kind, name, calls) do
    line = %{name: name, type: "line", data: calls, smooth: true, lineStyle: %{width: 2}}
    if kind == "area", do: Map.put(line, :areaStyle, %{}), else: line
  end

  # A round chart makes room for its legend by moving its middle.
  defp center("bottom"), do: ["50%", "46%"]
  defp center("top"), do: ["50%", "54%"]
  defp center("start"), do: ["60%", "50%"]
  defp center("end"), do: ["40%", "50%"]
  defp center("none"), do: ["50%", "50%"]

  # Only what differs from the chart's own defaults has to be written.
  defp code(kind, look) do
    names =
      for {name, _} <- @choices,
          value = look[to_string(name)],
          value != default(name),
          not off?(kind, name),
          do: ~s(#{name}="#{value}")

    flags = for name <- ~w(glow highlight), look[name] == "true", do: name

    Enum.join([~s(<.chart id="calls" label="Calls" options={@options}) | names ++ flags], " ") <>
      " />"
  end

  defp default(:legend), do: "auto"
  defp default(:legend_shape), do: "dot"
  defp default(:tooltip), do: "card"
  defp default(:fill), do: "solid"
  defp default(:stroke), do: "solid"
  defp default(_name), do: "none"
end
