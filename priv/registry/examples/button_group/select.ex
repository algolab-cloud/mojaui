defmodule MojaUI.Examples.ButtonGroup.Select do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Input
  import MojaUI.Components.Select

  def title, do: dgettext("examples", "With a select")

  def description,
    do: dgettext("examples", "A currency picker joined to an amount.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.button_group class="w-full" label={dgettext("examples", "Amount to send")}>
        <.button_group_text>
          <label for="group-amount">{dgettext("examples", "Amount")}</label>
        </.button_group_text>
        <.input id="group-amount" name="amount" inputmode="numeric" placeholder="45,000" />
        <.select
          id="group-currency"
          name="currency"
          label={dgettext("examples", "Currency")}
          value="TZS"
          options={[{"TZS", "TZS"}, {"KES", "KES"}, {"UGX", "UGX"}, {"USD", "USD"}]}
        />
      </.button_group>
    </div>
    """
  end
end
