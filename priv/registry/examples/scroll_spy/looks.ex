defmodule MojaUI.Examples.ScrollSpy.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollSpy

  @impl true
  def title, do: dgettext("examples", "Marks and sizes")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "A line, a line that fills, and a soft box, in three sizes."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, sections: sections())

    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-6">
      <div class="grid grid-cols-3 gap-6">
        <.scroll_spy
          :for={{variant, size} <- [{"line", "sm"}, {"fill", "default"}, {"soft", "lg"}]}
          id={"look-#{variant}"}
          variant={variant}
          size={size}
          label={"#{dgettext("examples", "House rules")} (#{variant})"}
          items={for {id, label, _text} <- @sections, do: {label, id}}
          root="#look-text"
          offset={24}
        />
      </div>
      <.scroll_spy
        id="look-row"
        variant="soft"
        orientation="horizontal"
        label={dgettext("examples", "House rules")}
        items={for {id, label, _text} <- @sections, do: {label, id}}
        root="#look-text"
        offset={24}
      />
      <div
        id="look-text"
        tabindex="0"
        role="region"
        aria-label={dgettext("examples", "The text")}
        class="h-56 overflow-y-auto rounded-lg border px-5"
      >
        <section :for={{id, label, text} <- @sections} id={id} class="grid gap-2 py-5">
          <h3 class="font-medium">{label}</h3>
          <p class="text-sm text-muted-foreground">{text}</p>
          <div class="h-32 rounded-md bg-muted"></div>
        </section>
      </div>
    </div>
    """
  end

  defp sections do
    [
      {"look-rent", dgettext("examples", "Rent"),
       dgettext(
         "examples",
         "The rent is paid before the fifth of the month, by phone or at the office."
       )},
      {"look-deposit", dgettext("examples", "Deposit"),
       dgettext("examples", "The deposit is one month's rent. It comes back when the keys do.")},
      {"look-repairs", dgettext("examples", "Repairs"),
       dgettext("examples", "Tell us what is broken. Water and power come first, the same day.")},
      {"look-guests", dgettext("examples", "Guests"),
       dgettext("examples", "Guests are welcome. Tell the guard who stays the night.")},
      {"look-leaving", dgettext("examples", "Leaving"),
       dgettext("examples", "Give notice a month before, and we look at the rooms together.")}
    ]
  end
end
