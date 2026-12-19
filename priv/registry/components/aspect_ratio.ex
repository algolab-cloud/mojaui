defmodule MojaUI.Components.AspectRatio do
  @moduledoc """
  A box that keeps a width-to-height ratio, for an image, a video or a map.

  Class A: markup only, no JavaScript. It sets the CSS `aspect-ratio` property on
  a block as wide as its parent, so the height follows the width. Nothing is
  measured in the browser.

      <.aspect_ratio ratio="16/9" class="overflow-hidden rounded-lg bg-muted">
        <img src={@cover} alt={@title} class="size-full object-cover" />
      </.aspect_ratio>

  `ratio` is a width and a height written `"16/9"`, `"4/3"` or `"1/1"`, or one
  number (`"1.5"`, `1.5`). Anything else raises an `ArgumentError`, because the
  value goes into a `style` attribute. The content is not sized for you: give an
  image `size-full` and `object-cover`, or `object-contain` to keep all of it.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "aspect_ratio"

  @ratio ~r/\A\s*\d+(?:\.\d+)?(?:\s*\/\s*\d+(?:\.\d+)?)?\s*\z/

  attr :ratio, :any,
    default: "16/9",
    doc: "The width and height as `\"16/9\"`, or one number such as `\"1.5\"` or `1.5`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def aspect_ratio(assigns) do
    assigns = assign(assigns, :ratio_css, ratio_css!(assigns.ratio))

    ~H"""
    <div
      data-slot="aspect-ratio"
      style={"aspect-ratio: #{@ratio_css}"}
      class={cn(["relative w-full", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp ratio_css!(ratio) when is_number(ratio) and ratio > 0, do: to_string(ratio)

  defp ratio_css!(ratio) when is_binary(ratio) do
    if Regex.match?(@ratio, ratio) and not zero?(ratio) do
      String.trim(ratio)
    else
      bad_ratio!(ratio)
    end
  end

  defp ratio_css!(ratio), do: bad_ratio!(ratio)

  defp zero?(ratio) do
    ratio
    |> String.split("/")
    |> Enum.any?(fn part ->
      {number, _} = Float.parse(String.trim(part))
      number == 0
    end)
  end

  defp bad_ratio!(ratio) do
    raise ArgumentError,
          "<.aspect_ratio ratio=#{inspect(ratio)}> is not a ratio. " <>
            ~s(Use "16/9", "4/3", "1/1" or one number such as "1.5".)
  end
end
