defmodule MojaUI.Examples.ScrollSpy.Horizontal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollSpy

  @impl true
  def title, do: dgettext("examples", "In a row")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "A row above the text. On a phone it scrolls sideways and keeps the marked link in sight."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: nil)}

  @impl true
  def handle_event("section", %{"value" => value}, socket),
    do: {:noreply, assign(socket, value: value)}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, sections: sections())

    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-3">
      <.scroll_spy
        id="row-spy"
        orientation="horizontal"
        label={dgettext("examples", "House rules")}
        items={for {id, label, _text} <- @sections, do: {label, id}}
        root="#row-text"
        offset={24}
        on_change="section"
        target={@myself}
      />
      <div
        id="row-text"
        tabindex="0"
        role="region"
        aria-label={dgettext("examples", "The text")}
        class="h-64 overflow-y-auto"
      >
        <section :for={{id, label, text} <- @sections} id={id} class="grid gap-2 py-4">
          <h3 class="font-medium">{label}</h3>
          <p class="text-sm text-muted-foreground">{text}</p>
          <div class="h-32 rounded-md bg-muted"></div>
        </section>
      </div>
      <p class="text-xs text-muted-foreground">
        {dgettext("examples", "On the server:")} <code id={"#{@id}-kept"}>{@value}</code>
      </p>
    </div>
    """
  end

  defp sections do
    [
      {"row-rent", dgettext("examples", "Rent"),
       dgettext(
         "examples",
         "The rent is paid before the fifth of the month, by phone or at the office."
       )},
      {"row-deposit", dgettext("examples", "Deposit"),
       dgettext("examples", "The deposit is one month's rent. It comes back when the keys do.")},
      {"row-repairs", dgettext("examples", "Repairs"),
       dgettext("examples", "Tell us what is broken. Water and power come first, the same day.")},
      {"row-guests", dgettext("examples", "Guests"),
       dgettext("examples", "Guests are welcome. Tell the guard who stays the night.")},
      {"row-leaving", dgettext("examples", "Leaving"),
       dgettext("examples", "Give notice a month before, and we look at the rooms together.")}
    ]
  end
end
