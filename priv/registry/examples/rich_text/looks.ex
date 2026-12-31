defmodule MojaUI.Examples.RichText.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RichText

  def title, do: dgettext("examples", "Looks")

  def description,
    do: dgettext("examples", "`variant` is `outline`, `filled` or `plain`, and `tools` is yours.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-6">
      <.rich_text
        :for={
          {variant, label, tools} <- [
            {"outline", dgettext("examples", "Outline"), ~w(block | bold italic | bullets numbers)},
            {"filled", dgettext("examples", "Filled"), ~w(bold italic strike | quote code)},
            {"plain", dgettext("examples", "Plain"), ~w(bold italic | start center end)}
          ]
        }
        id={"#{@id}-#{variant}"}
        name={variant}
        label={label}
        placeholder={label}
        variant={variant}
        tools={tools}
        content_class="min-h-20"
      />
      <.rich_text
        id={"#{@id}-disabled"}
        name="disabled"
        label={dgettext("examples", "Disabled")}
        value={MojaUI.RichText.from_text(dgettext("examples", "This text cannot be changed."))}
        tools={~w(bold italic link)}
        content_class="min-h-0"
        disabled
      />
    </div>
    """
  end
end
