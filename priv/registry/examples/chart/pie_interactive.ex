defmodule MojaUI.Examples.Chart.PieInteractive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.NativeSelect

  @keys ~w(phone whatsapp web sms other)

  def title, do: dgettext("examples", "Donut with a choice of channel")
  def description, do: dgettext("examples", "900 calls in June, by channel")

  @impl true
  def mount(socket), do: {:ok, assign(socket, channel: "phone")}

  @impl true
  def handle_event("channel", %{"channel" => channel}, socket) when channel in @keys,
    do: {:noreply, assign(socket, channel: channel)}

  @impl true
  def render(assigns) do
    channels = [
      {"phone", dgettext("examples", "Phone"), 312},
      {"whatsapp", dgettext("examples", "WhatsApp"), 268},
      {"web", dgettext("examples", "Web chat"), 174},
      {"sms", dgettext("examples", "SMS"), 96},
      {"other", dgettext("examples", "Other"), 50}
    ]

    {_, _, calls} = List.keyfind(channels, assigns.channel, 0)

    assigns =
      assign(assigns,
        choices: Enum.map(channels, fn {key, name, _} -> {name, key} end),
        headers: [dgettext("examples", "Channel"), dgettext("examples", "Calls")],
        rows: Enum.map(channels, fn {_, name, value} -> [name, value] end),
        options: %{
          tooltip: %{trigger: "item"},
          legend: %{show: false},
          series: [
            %{
              name: dgettext("examples", "Calls"),
              type: "pie",
              radius: ["52%", "78%"],
              selectedMode: "single",
              selectedOffset: 10,
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2},
              label: %{
                show: false,
                position: "center",
                formatter: "{number|#{calls}}\n{unit|#{dgettext("examples", "Calls")}}",
                rich: %{
                  number: %{
                    fontSize: 30,
                    fontWeight: 700,
                    lineHeight: 36,
                    color: "var(--foreground)"
                  },
                  unit: %{fontSize: 12, color: "var(--muted-foreground)"}
                }
              },
              data:
                Enum.map(channels, fn {key, name, value} ->
                  chosen? = key == assigns.channel
                  %{name: name, value: value, selected: chosen?, label: %{show: chosen?}}
                end)
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.card>
        <.card_header>
          <.card_title>{title()}</.card_title>
          <.card_description>{description()}</.card_description>
        </.card_header>
        <.card_content class="flex flex-col gap-4">
          <form id={"#{@id}-form"} phx-change="channel" phx-target={@myself}>
            <.native_select
              id={"#{@id}-channel"}
              name="channel"
              size="sm"
              aria-label={dgettext("examples", "Channel")}
              value={@channel}
              options={@choices}
            />
          </form>
          <.chart
            id={"#{@id}-chart"}
            class="h-64"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
      </.card>
    </div>
    """
  end
end
