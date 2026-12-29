defmodule MojaUI.Examples.Card.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Surfaces")

  def description,
    do: dgettext("examples", "With a shadow, with a line only, as a quiet fill, and as a frame.")

  defp surfaces do
    [
      {"default", dgettext("examples", "Shadow")},
      {"outline", dgettext("examples", "Line")},
      {"muted", dgettext("examples", "Quiet")},
      {"frame", dgettext("examples", "Frame")}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-3xl gap-6 p-6 sm:grid-cols-2">
      <.card :for={{variant, title} <- surfaces()} variant={variant}>
        <.card_header>
          <.card_title>{title}</.card_title>
          <.card_description>
            {dgettext("examples", "Outstanding on the main account")}
          </.card_description>
        </.card_header>
        <.card_content>
          <p class="text-2xl font-semibold tabular-nums">{"TZS 1,240,000"}</p>
        </.card_content>
      </.card>
    </div>
    """
  end
end
