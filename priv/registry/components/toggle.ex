defmodule MojaUI.Components.Toggle do
  @moduledoc """
  A two-state button that is on or off.

  Markup only, no JavaScript of ours. It is a `<button>` with `aria-pressed`,
  which is what a screen reader announces as "pressed". The variants and sizes
  are shadcn/ui new-york v4's.

      <.toggle label="Bold" value="bold" on_change="format" target={@myself} pressed={@bold}>
        <.icon name="bold" />
      </.toggle>

  Two ways to own the state:

    * With `on_change`, the server owns it. A click pushes the event with
      `%{"value" => value, "pressed" => "true" | "false"}` (the state the click
      asks for, as a string), and your handler assigns `pressed`, which the next
      render shows. The server may also set `pressed` itself.
    * Without it, the browser owns it. `pressed` is only the starting state: a
      click flips `aria-pressed` with a LiveView JS command
      (`JS.toggle_attribute`) and LiveView leaves that attribute alone in later
      patches (`phx-mounted={JS.ignore_attributes("aria-pressed")}`).

  A toggle with no visible text has no name, so it raises an `ArgumentError`
  at render time unless it has a `label` (its `aria-label`).

  `toggle_variants/1` returns the same classes as a string, so another component
  can borrow them.

  ## Keyboard

  Pattern: Button

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | Flips the toggle between pressed and not pressed |
  """
  use MojaUI.Component

  @moja_ui_name "toggle"
  @default_size MojaUI.default(:size, "default")

  @variants ~w(default outline)
  @sizes ~w(default sm lg)

  # The class strings of the shadcn/ui new-york v4 `toggle` registry item, in
  # order. Removed on purpose (CONVENTIONS.md, "Focus"): `outline-none`,
  # `focus-visible:border-ring`, `focus-visible:ring-[3px]` and
  # `focus-visible:ring-ring/50`. The pressed colours follow `aria-pressed`
  # instead of Radix's `data-state="on"`.
  @styles [
    base:
      "inline-flex items-center justify-center gap-2 rounded-md text-sm font-medium whitespace-nowrap " <>
        "transition-[color,background-color,box-shadow,scale] duration-(--motion-fast) ease-enter active:scale-(--press) hover:bg-muted hover:text-muted-foreground " <>
        "disabled:pointer-events-none disabled:opacity-50 " <>
        "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
        "dark:aria-invalid:ring-destructive/40 " <>
        "aria-pressed:bg-accent aria-pressed:text-accent-foreground " <>
        "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
    variants: [
      variant: %{
        "default" => "bg-transparent",
        "outline" =>
          "border border-input bg-transparent shadow-xs hover:bg-accent hover:text-accent-foreground"
      },
      size: %{
        "default" => "h-9 min-w-9 px-2",
        "sm" => "h-8 min-w-8 px-1.5",
        "lg" => "h-10 min-w-10 px-2.5"
      }
    ],
    defaults: [variant: "default", size: @default_size]
  ]

  @doc """
  The classes of a variant and size, as one merged string.

      toggle_variants(variant: "outline", size: "sm")

  `nil` or a missing key takes the default. An unknown value raises
  `ArgumentError`.
  """
  @spec toggle_variants(keyword() | map()) :: String.t()
  def toggle_variants(opts \\ []), do: variants(@styles, opts)

  attr :pressed, :boolean,
    default: false,
    doc: "Whether the toggle is on. The starting state, or the server's state with `on_change`."

  attr :value, :string,
    default: nil,
    doc:
      "The button's `value`. LiveView sends it as `value` with the event, so one handler can " <>
        "serve many toggles."

  attr :on_change, :any,
    default: nil,
    doc:
      "Event name or `%JS{}`; the server then owns `pressed`. Receives `%{\"value\" => value, " <>
        "\"pressed\" => \"true\" | \"false\"}`, the state the click asks for."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :variant, :string, default: "default", values: @variants
  attr :size, :string, default: @default_size, values: @sizes
  attr :disabled, :boolean, default: false

  attr :label, :string,
    default: nil,
    doc: "The accessible name (`aria-label`). Required when the toggle has no visible text."

  attr :id, :string,
    default: nil,
    doc: "Required with no `on_change` (the browser then owns the state)."

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(form name)
  slot :inner_block, required: true

  def toggle(assigns) do
    require_label!(assigns)

    server_owned = assigns.on_change != nil
    pressed = assigns.pressed

    assigns =
      assigns
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:server_owned, server_owned)
      |> assign(:click, if(server_owned, do: assigns.on_change, else: client_flip()))
      |> assign(:next_pressed, to_string(!pressed))

    ~H"""
    <button
      type="button"
      id={@id}
      aria-pressed={to_string(@pressed)}
      aria-label={@label}
      disabled={@disabled}
      phx-click={@click}
      phx-target={@server_owned && @target}
      value={@value}
      phx-value-pressed={@server_owned && @next_pressed}
      phx-mounted={!@server_owned && JS.ignore_attributes("aria-pressed")}
      data-slot="toggle"
      data-variant={@variant}
      data-size={@size}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  defp client_flip, do: JS.toggle_attribute({"aria-pressed", "true", "false"})

  # A toggle needs a name: its own text, or a label. The slot is rendered once
  # here to see whether it has any text outside its tags.
  defp require_label!(%{label: label} = assigns) when label in [nil, ""] do
    text =
      ~H"{render_slot(@inner_block)}"
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()
      |> String.replace(~r/<[^>]*>/, "")
      |> String.trim()

    if text == "" do
      raise ArgumentError,
            "<.toggle> has no visible text, so it needs a `label` (its accessible name). " <>
              "Add label={dgettext(\"moja_ui\", \"…\")}."
    end
  end

  defp require_label!(_assigns), do: :ok
end
