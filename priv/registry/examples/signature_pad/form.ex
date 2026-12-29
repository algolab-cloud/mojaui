defmodule MojaUI.Examples.SignaturePad.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.SignaturePad

  @impl true
  def title, do: dgettext("examples", "In a form")

  @impl true
  def description,
    do:
      dgettext("examples", "The server takes the ink or a typed name, and asks for one of them.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, form: to_form(%{}, as: "contract"), signed: false)}

  @impl true
  def handle_event("change", %{"contract" => params}, socket),
    do: {:noreply, assign(socket, form: to_form(params, as: "contract"), signed: false)}

  def handle_event("save", %{"contract" => params}, socket) do
    signed? = valid?(params["signature"]) or String.trim(params["signature_typed"] || "") != ""

    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _value} -> String.starts_with?(key, "_unused_") end)
    errors = if signed?, do: [], else: [signature: {"can't be blank", []}]

    {:noreply,
     assign(socket, form: to_form(params, as: "contract", errors: errors), signed: signed?)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="change"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field
          :let={c}
          field={@form[:signature]}
          label={dgettext("examples", "Signature of the tenant")}
          description={dgettext("examples", "By signing you accept the terms of the lease.")}
        >
          <.signature_pad
            {c}
            typed_value={@form.params["signature_typed"]}
            guide="cross"
          />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Sign the lease")}</.button>
        <p :if={@signed} id={"#{@id}-signed"} role="status" class="text-sm font-medium">
          {dgettext("examples", "The lease is signed.")}
        </p>
      </.form>
    </div>
    """
  end
end
