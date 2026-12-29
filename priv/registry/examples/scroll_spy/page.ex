defmodule MojaUI.Examples.ScrollSpy.Page do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollSpy

  @impl true
  def title, do: dgettext("examples", "The whole page, with levels")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "Without `root` it follows the page. A map with a level sets a section in under the one before."
      )

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        items: [
          %{label: dgettext("examples", "Before you move in"), id: "page-before", level: 1},
          %{label: dgettext("examples", "Keys"), id: "page-keys", level: 2},
          %{label: dgettext("examples", "Meters"), id: "page-meters", level: 2},
          %{label: dgettext("examples", "While you live here"), id: "page-while", level: 1},
          %{label: dgettext("examples", "Repairs"), id: "page-repairs", level: 2},
          %{label: dgettext("examples", "Leaving"), id: "page-leaving", level: 1}
        ]
      )

    ~H"""
    <div id={@id} class="grid w-full max-w-3xl grid-cols-[1fr_12rem] gap-8">
      <div class="grid gap-10">
        <section :for={item <- @items} id={item.id} class="grid scroll-mt-6 gap-3">
          <h3 class={["font-medium", item.level == 1 && "text-lg"]}>{item.label}</h3>
          <div class="h-72 rounded-lg bg-muted"></div>
        </section>
      </div>
      <div>
        <.scroll_spy
          id="page-spy"
          title={dgettext("examples", "On this page")}
          variant="fill"
          items={@items}
          class="sticky top-6"
        />
      </div>
    </div>
    """
  end
end
