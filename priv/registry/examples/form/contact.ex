defmodule MojaUI.Examples.Form.Contact do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.Textarea
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Contact form")

  def description,
    do:
      dgettext(
        "examples",
        "The server checks each field once it has been used, and confirms the send."
      )

  def mount(socket),
    do: {:ok, assign(socket, tick: 0, sent: false, form: to_form(%{}, as: "contact"))}

  def handle_event("validate", %{"contact" => params}, socket),
    do: {:noreply, assign(socket, form: build_form(params), sent: false)}

  def handle_event("send", %{"contact" => params}, socket) do
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    if errors(params) == [] do
      {:noreply, assign(socket, form: to_form(%{}, as: "contact"), sent: true)}
    else
      {:noreply, assign(socket, form: build_form(params), sent: false)}
    end
  end

  defp build_form(params), do: to_form(params, as: "contact", errors: errors(params))

  defp errors(params) do
    for key <- ~w(name message)a, params[Atom.to_string(key)] in [nil, ""] do
      {key, {"can't be blank", []}}
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.form
        for={@form}
        id="form-contact"
        phx-change="validate"
        phx-submit="send"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field :let={c} field={@form[:name]} label={dgettext("examples", "Name")}>
          <.input {c} autocomplete="name" />
        </.field>
        <.field :let={c} field={@form[:message]} label={dgettext("examples", "Message")}>
          <.textarea {c} rows="4" />
        </.field>
        <.button type="submit">{dgettext("examples", "Send message")}</.button>
        <p :if={@sent} role="status" class="text-sm text-muted-foreground">
          {dgettext("examples", "Message sent.")}
        </p>
      </.form>
    </div>
    """
  end
end
