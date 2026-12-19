defmodule MojaUI.Components.Collapsible do
  @moduledoc """
  A section that one trigger shows and hides.

  Class A: markup only, no JavaScript. It is a native `<details>`: the trigger is
  its `<summary>`, so the browser opens and closes it, and Enter and Space work
  with no code of ours.

      <.collapsible id="more">
        <.collapsible_trigger class={button_variants(variant: "ghost", size: "sm")}>
          Show more
        </.collapsible_trigger>
        <.collapsible_content>The rest of the list</.collapsible_content>
      </.collapsible>

  A `<summary>` must be the first child of its `<details>`, so the trigger is a
  `<summary>` that you style (`button_variants/1` gives the classes of a button),
  not a button inside one. With only an icon in it, give the trigger a `label`.

  ## Who owns the open state

  Without `on_open_change` the browser owns it. `open` is only the starting
  state, and LiveView leaves the element's `open` attribute alone in later
  patches (`phx-mounted={JS.ignore_attributes("open")}`), so a section a person
  opened stays open while the server updates what is inside it.

  With `on_open_change` the server owns it. A click on the trigger pushes the
  event with `%{"id" => id, "open" => "true" | "false"}` (the new state, as a
  string), and your handler assigns `open`, which the next render shows. The
  trigger needs the same event, so spread the root's `:let` map onto it:

      <.collapsible :let={c} id="more" open={@open} on_open_change="toggle_more">
        <.collapsible_trigger {c}>Show more</.collapsible_trigger>
        <.collapsible_content>…</.collapsible_content>
      </.collapsible>

  A server-owned section that a patch reaches in the instant between the click
  and your handler's answer can flicker once.

  ## Keyboard

  Pattern: Disclosure (Show/Hide)

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | Opens or closes the section the focused trigger controls |
  | `Tab`, `Shift+Tab` | Moves focus to the next or the previous focusable element |
  """
  use MojaUI.Component

  @moja_ui_name "collapsible"

  ## Root

  attr :id, :string,
    default: nil,
    doc: "Required with `on_open_change`, which sends it back as `id`."

  attr :open, :boolean,
    default: false,
    doc: "The open state: the starting state, or the server's state with `on_open_change`."

  attr :on_open_change, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`; the server then owns `open`. Receives `%{\"id\" => id, " <>
        "\"open\" => \"true\" | \"false\"}`, the state the click asks for."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc:
      "A `collapsible_trigger` and a `collapsible_content`. `:let` gives " <>
        "`%{for:, open:, on_open_change:, target:}`: spread it on the trigger."

  def collapsible(assigns) do
    if assigns.on_open_change != nil and assigns.id in [nil, ""] do
      raise ArgumentError,
            "<.collapsible on_open_change=…> sends an event, so it needs an `id`"
    end

    server_owned = assigns.on_open_change != nil

    assigns =
      assigns
      |> assign(:server_owned, server_owned)
      |> assign(:trigger, %{
        for: assigns.id,
        open: assigns.open,
        on_open_change: assigns.on_open_change,
        target: assigns.target
      })

    ~H"""
    <details
      id={@id}
      open={@open}
      phx-mounted={!@server_owned && JS.ignore_attributes("open")}
      data-slot="collapsible"
      class={cn(@class)}
      {@rest}
    >
      {render_slot(@inner_block, @trigger)}
    </details>
    """
  end

  ## Trigger

  attr :label, :string,
    default: nil,
    doc: "The accessible name (`aria-label`). Required when the trigger holds only an icon."

  attr :for, :string, default: nil, doc: "The root's id, from the root's `:let`."
  attr :open, :boolean, default: false, doc: "The server's open state, from the root's `:let`."
  attr :on_open_change, :any, default: nil, doc: "From the root's `:let`."
  attr :target, :any, default: nil, doc: "From the root's `:let`."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def collapsible_trigger(assigns) do
    ~H"""
    <summary
      aria-label={@label}
      phx-click={@on_open_change}
      phx-target={@on_open_change && @target}
      phx-value-id={@on_open_change && @for}
      phx-value-open={@on_open_change && to_string(!@open)}
      data-slot="collapsible-trigger"
      class={cn(["cursor-pointer list-none [&::-webkit-details-marker]:hidden", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </summary>
    """
  end

  ## Content

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def collapsible_content(assigns) do
    ~H"""
    <div data-slot="collapsible-content" class={cn(@class)} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
