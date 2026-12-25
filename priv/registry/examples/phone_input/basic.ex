defmodule MojaUI.Examples.PhoneInput.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.PhoneInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A phone number")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A country code and a number sent as one international value.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-phone"}>{dgettext("examples", "Phone number")}</.label>
        <.phone_input id={"#{@id}-phone"} name="phone" value="+255712345678" />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-other"}>{dgettext("examples", "Another number")}</.label>
        <.phone_input id={"#{@id}-other"} name="other" placeholder="712 345 678" />
      </div>
    </div>
    """
  end
end
