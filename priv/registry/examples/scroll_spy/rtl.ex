defmodule MojaUI.Examples.ScrollSpy.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollSpy

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The line stands on the right, and the row begins there."
      )

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        sections: [
          {"الإيجار", "rtl-rent"},
          {"التأمين", "rtl-deposit"},
          {"الإصلاحات", "rtl-repairs"},
          {"الضيوف", "rtl-guests"}
        ]
      )

    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="grid w-full max-w-lg gap-4">
      <.scroll_spy
        id="rtl-row"
        orientation="horizontal"
        label="أقسام في صف"
        items={@sections}
        root="#rtl-text"
        offset={24}
      />
      <div class="grid grid-cols-[8rem_1fr] gap-4">
        <.scroll_spy
          id="rtl-list"
          label="الأقسام"
          items={@sections}
          root="#rtl-text"
          offset={24}
        />
        <div
          id="rtl-text"
          tabindex="0"
          role="region"
          aria-label="النص"
          class="h-56 overflow-y-auto rounded-lg border px-4"
        >
          <section :for={{label, id} <- @sections} id={id} class="grid gap-2 py-4">
            <h3 class="font-medium">{label}</h3>
            <div class="h-32 rounded-md bg-muted"></div>
          </section>
        </div>
      </div>
    </div>
    """
  end
end
