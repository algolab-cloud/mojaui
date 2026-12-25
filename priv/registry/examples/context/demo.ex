defmodule MojaUI.Examples.Context.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover
  import MojaUI.Components.Progress

  @limit 200_000

  def title, do: dgettext("examples", "How much is used")

  def description,
    do:
      dgettext(
        "examples",
        "A small button says how full the conversation is; it opens to what takes the space."
      )

  @impl true
  def render(assigns) do
    parts = [
      {dgettext("examples", "Messages"), 31_400},
      {dgettext("examples", "Files"), 12_250},
      {dgettext("examples", "Instructions"), 4_350}
    ]

    used = parts |> Enum.map(&elem(&1, 1)) |> Enum.sum()

    assigns =
      assign(assigns,
        parts: parts,
        used: used,
        limit: @limit,
        percent: round(used * 100 / @limit)
      )

    ~H"""
    <div id={@id}>
      <.popover id={"#{@id}-context"}>
        <.popover_trigger for={"#{@id}-context"} size="sm">
          {dgettext("examples", "%{percent}% of the context", percent: @percent)}
        </.popover_trigger>
        <.popover_content for={"#{@id}-context"} class="grid w-64 gap-3">
          <.popover_header>
            <.popover_title for={"#{@id}-context"}>{dgettext("examples", "Context")}</.popover_title>
            <.popover_description for={"#{@id}-context"}>
              {dgettext("examples", "%{used} of %{limit} tokens",
                used: number(@used),
                limit: number(@limit)
              )}
            </.popover_description>
          </.popover_header>
          <.progress value={@percent} label={dgettext("examples", "Context used")} />
          <dl class="grid gap-1.5 text-sm">
            <div :for={{name, tokens} <- @parts} class="flex justify-between gap-4">
              <dt class="text-muted-foreground">{name}</dt>
              <dd class="tabular-nums">{number(tokens)}</dd>
            </div>
          </dl>
        </.popover_content>
      </.popover>
    </div>
    """
  end

  defp number(n), do: n |> to_string() |> String.replace(~r/(?<=\d)(?=(\d{3})+$)/, ",")
end
