defmodule MojaUI.Components.Swap do
  @moduledoc """
  One of several contents in one place, with a small movement when it changes.

      <.swap value={if @muted, do: "off", else: "on"}>
        <:item value="on"><.icon name="bell" /></:item>
        <:item value="off"><.icon name="x" /></:item>
      </.swap>

  Markup and CSS only, no JavaScript. Every item is in the page from the start, in one
  cell, so the place is as large as the largest and nothing around it moves. Those that
  do not show are `visibility: hidden`: a screen reader does not read them, and nothing
  in them takes focus.

  The server owns `value`. `effect` says how it changes: `fade`, `scale` (for an icon)
  or `slide`, where a later item comes from below and an earlier one from above.

  Inside a button with a name of its own (`aria-label`), change that name too. Where the
  change itself is news, put the swap in a `role="status"` region.

  A `button` has this built in for its own states: see its `state`.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "swap"

  @item "invisible col-start-1 row-start-1 inline-flex items-center gap-2 opacity-0 " <>
          "transition-[opacity,scale,translate,visibility] duration-(--motion-base) ease-enter " <>
          "data-shown:visible data-shown:opacity-100"

  attr :id, :string, default: nil

  attr :value, :any,
    required: true,
    doc: "The `value` of the item that shows (a string or an atom)."

  attr :effect, :string, default: "scale", values: ~w(fade scale slide)

  attr :align, :string,
    default: "center",
    values: ~w(start center end),
    doc: "Where a narrower item stands in the place of the widest."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :item, required: true, doc: "One content." do
    attr :value, :any, required: true
    attr :class, :any
  end

  def swap(assigns) do
    value = to_string(assigns.value)
    at = Enum.find_index(assigns.item, &(to_string(&1.value) == value))

    unless at do
      known = Enum.map(assigns.item, &to_string(&1.value))

      raise ArgumentError,
            "<.swap value=#{inspect(value)}> has no such item, expected one of #{inspect(known)}"
    end

    assigns = assign(assigns, at: at, base: @item)

    ~H"""
    <span
      id={@id}
      data-slot="swap"
      class={cn(["inline-grid items-center", align(@align), @class])}
      {@rest}
    >
      <span
        :for={{item, i} <- Enum.with_index(@item)}
        data-slot="swap-item"
        data-shown={i == @at}
        class={cn([@base, away(@effect, i < @at), item[:class]])}
      >
        {render_slot(item)}
      </span>
    </span>
    """
  end

  defp align("start"), do: "justify-items-start"
  defp align("center"), do: "justify-items-center"
  defp align("end"), do: "justify-items-end"

  # Where an item is while it does not show.
  defp away("fade", _before), do: nil
  defp away("scale", _before), do: "scale-50 data-shown:scale-100"
  defp away("slide", true), do: "-translate-y-2 data-shown:translate-y-0"
  defp away("slide", false), do: "translate-y-2 data-shown:translate-y-0"
end
