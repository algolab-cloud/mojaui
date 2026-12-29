defmodule MojaUI.Examples.ScrollSpy.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollSpy

  @impl true
  def title, do: dgettext("examples", "Beside the text")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The mark slides to the section in view. The last sections are short and get their turn too."
      )

  @impl true
  def tick?, do: true

  @impl true
  def render(assigns) do
    assigns = assign(assigns, sections: sections(), tick: assigns[:tick] || 0)

    ~H"""
    <div id={@id} data-tick={@tick} class="grid w-full max-w-2xl gap-6 sm:grid-cols-[10rem_1fr]">
      <.scroll_spy
        id="lease-spy"
        title={dgettext("examples", "House rules")}
        items={for {id, label, _text} <- @sections, do: {label, id}}
        root="#lease-text"
        offset={24}
      />
      <div
        id="lease-text"
        tabindex="0"
        role="region"
        aria-label={dgettext("examples", "House rules")}
        class="h-72 overflow-y-auto rounded-lg border px-5"
      >
        <section :for={{id, label, text} <- @sections} id={id} class="grid gap-2 py-5">
          <h3 class="font-medium">{label}</h3>
          <p class="text-sm text-muted-foreground">{text}</p>
          <div :if={id in ["lease-rent", "lease-deposit"]} class="h-40 rounded-md bg-muted"></div>
        </section>
      </div>
    </div>
    """
  end

  defp sections do
    [
      {"lease-rent", dgettext("examples", "Rent"),
       dgettext(
         "examples",
         "The rent is paid before the fifth of the month, by phone or at the office."
       )},
      {"lease-deposit", dgettext("examples", "Deposit"),
       dgettext("examples", "The deposit is one month's rent. It comes back when the keys do.")},
      {"lease-repairs", dgettext("examples", "Repairs"),
       dgettext("examples", "Tell us what is broken. Water and power come first, the same day.")},
      {"lease-guests", dgettext("examples", "Guests"),
       dgettext("examples", "Guests are welcome. Tell the guard who stays the night.")},
      {"lease-leaving", dgettext("examples", "Leaving"),
       dgettext("examples", "Give notice a month before, and we look at the rooms together.")}
    ]
  end
end
