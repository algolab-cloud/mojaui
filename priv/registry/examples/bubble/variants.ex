defmodule MojaUI.Examples.Bubble.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble

  def title, do: dgettext("examples", "Variants")

  def description,
    do: dgettext("examples", "The seven surfaces, from primary to a plain ghost for long text.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-8 p-6">
      <.bubble_group>
        <.bubble
          :for={variant <- ~w(default secondary muted tinted outline ghost destructive)}
          variant={variant}
        >
          <.bubble_content>{label(variant)}</.bubble_content>
        </.bubble>
      </.bubble_group>
      <.bubble variant="tinted" align="end">
        <.bubble_content>{dgettext("examples", "Aligned to the end.")}</.bubble_content>
      </.bubble>
    </div>
    """
  end

  defp label("default"), do: dgettext("examples", "Default")
  defp label("secondary"), do: dgettext("examples", "Secondary")
  defp label("muted"), do: dgettext("examples", "Muted")
  defp label("tinted"), do: dgettext("examples", "Tinted")
  defp label("outline"), do: dgettext("examples", "Outline")
  defp label("ghost"), do: dgettext("examples", "Ghost")
  defp label("destructive"), do: dgettext("examples", "Destructive")
end
