defmodule MojaUI.Examples.PhoneInput.Countries do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.PhoneInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A short list, another first")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Offer only the countries you serve.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-2">
      <.label for={"#{@id}-mobile"}>{dgettext("examples", "Mobile money number")}</.label>
      <.phone_input
        id={"#{@id}-mobile"}
        name="mobile"
        default_country="KE"
        countries={~w(KE TZ UG RW)}
      />
    </div>
    """
  end
end
