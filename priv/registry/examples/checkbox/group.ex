defmodule MojaUI.Examples.Checkbox.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Group")

  def description,
    do: dgettext("examples", "Several boxes under one legend, sent as a list.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <fieldset class="grid gap-3">
        <legend class="mb-3 text-sm font-medium">{dgettext("examples", "Tell me about")}</legend>
        <div
          :for={
            {value, label} <- [
              {"missed", dgettext("examples", "Missed calls")},
              {"voicemail", dgettext("examples", "Voice messages")},
              {"billing", dgettext("examples", "Bills and receipts")}
            ]
          }
          class="flex items-center gap-3"
        >
          <.checkbox
            id={"checkbox-group-" <> value}
            name="about[]"
            value={value}
            checked={value != "billing"}
          />
          <.label for={"checkbox-group-" <> value}>{label}</.label>
        </div>
      </fieldset>
    </div>
    """
  end
end
