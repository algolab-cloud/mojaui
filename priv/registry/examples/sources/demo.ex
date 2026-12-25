defmodule MojaUI.Examples.Sources.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Where it comes from")

  def description,
    do: dgettext("examples", "The pages an answer used, folded under it.")

  defp sources do
    [
      {dgettext("examples", "Planting calendar for the highlands"), "planting"},
      {dgettext("examples", "Rain in March, ten years"), "rain"},
      {dgettext("examples", "Maize seed and how deep to sow it"), "seeds"}
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :sources, sources())

    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4">
      <p class="text-sm leading-relaxed">
        {dgettext(
          "examples",
          "Sow in the second week of March, when the rain has come for three days in a row. Put the seed 5 cm deep."
        )}
      </p>
      <.trace>
        <.trace_step
          id={"#{@id}-sources"}
          icon="globe"
          title={dgettext("examples", "Used 3 sources")}
          open
        >
          <ul class="grid gap-2">
            <li :for={{title, page} <- @sources}>
              <a
                href={"https://example.com/?page=" <> page}
                target="_blank"
                rel="noreferrer"
                class="inline-flex max-w-full items-center gap-1.5 rounded-sm hover:text-foreground hover:underline hover:underline-offset-4"
              >
                <span class="truncate">{title}</span>
                <span class="shrink-0 max-sm:sr-only">{"example.com"}</span>
                <.icon name="external-link" class="size-3.5" />
              </a>
            </li>
          </ul>
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
