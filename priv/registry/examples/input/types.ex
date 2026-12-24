defmodule MojaUI.Examples.Input.Types do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Input types")

  def description,
    do: dgettext("examples", "One component covers the text-like input types of the browser.")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :types, [
        {"text", dgettext("examples", "Text"), dgettext("examples", "Your name")},
        {"email", dgettext("examples", "Email"), dgettext("examples", "name@example.com")},
        {"password", dgettext("examples", "Password"),
         dgettext("examples", "At least 8 characters")},
        {"number", dgettext("examples", "Number"), "0"},
        {"search", dgettext("examples", "Search"), dgettext("examples", "Search…")},
        {"tel", dgettext("examples", "Telephone"), "+255 700 000 000"},
        {"url", dgettext("examples", "Website"), "https://"},
        {"date", dgettext("examples", "Date"), nil},
        {"time", dgettext("examples", "Time"), nil},
        {"file", dgettext("examples", "File"), nil}
      ])

    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-6 sm:grid-cols-2">
      <div :for={{type, label, placeholder} <- @types} class="grid gap-2">
        <.label for={"#{@id}-#{type}"}>{label}</.label>
        <.input id={"#{@id}-#{type}"} type={type} placeholder={placeholder} />
      </div>
    </div>
    """
  end
end
