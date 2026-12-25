defmodule MojaUI.Examples.Select.Position do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Select

  def title, do: dgettext("examples", "Where the list opens")

  def description,
    do:
      dgettext(
        "examples",
        "Another edge, or another end of it. It turns round when there is no room."
      )

  def render(assigns) do
    assigns =
      assign(assigns, :zones, [
        {"Dar es Salaam", "dar"},
        {"Nairobi", "nairobi"},
        {"Kampala", "kampala"}
      ])

    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-4 p-6 py-40">
      <.select
        id="select-end"
        label={dgettext("examples", "Ends together")}
        placeholder={dgettext("examples", "Ends together")}
        options={@zones}
        align="end"
        class="w-[180px]"
        content_class="min-w-64"
      />
      <.select
        id="select-top"
        label={dgettext("examples", "Opens upwards")}
        placeholder={dgettext("examples", "Opens upwards")}
        options={@zones}
        side="top"
        class="w-[180px]"
      />
    </div>
    """
  end
end
