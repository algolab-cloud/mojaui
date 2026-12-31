defmodule MojaUI.Examples.RichText.Floating do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RichText

  def title, do: dgettext("examples", "Tools over the selection")

  def description,
    do: dgettext("examples", "Nothing but the text. Select some words and the tools appear.")

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :value,
        MojaUI.RichText.from_text(
          dgettext(
            "examples",
            "The market is busiest on Saturday morning. Come early, bring a basket, and ask for the price twice."
          )
        )
      )

    ~H"""
    <div id={@id} class="w-full max-w-lg pt-12">
      <.rich_text
        id={"#{@id}-story"}
        name="story"
        label={dgettext("examples", "Story")}
        value={@value}
        variant="plain"
        toolbar="floating"
        tools={~w(block | bold italic underline highlight link)}
      />
    </div>
    """
  end
end
