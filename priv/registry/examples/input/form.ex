defmodule MojaUI.Examples.Input.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "In a form")

  def description,
    do:
      dgettext(
        "examples",
        "The server checks as you type and on submit, and shows errors under the field."
      )

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:form, fn -> to_form(%{}, as: "contact") end)
     |> assign_new(:saved, fn -> false end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-4"
      >
        <.field :let={c} field={@form[:email]} label={dgettext("examples", "Email")}>
          <.input {c} type="email" />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Send link")}</.button>
        <p :if={@saved} role="status" class="text-sm font-medium">
          {dgettext("examples", "Check your inbox.")}
        </p>
      </.form>
    </div>
    """
  end

  @impl true
  def handle_event("validate", %{"contact" => params}, socket),
    do: {:noreply, assign(socket, saved: false, form: check(params))}

  def handle_event("save", %{"contact" => params}, socket) do
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    form = check(params)
    {:noreply, assign(socket, form: form, saved: form.errors == [])}
  end

  defp check(params) do
    errors =
      if String.contains?(params["email"] || "", "@"),
        do: [],
        else: [email: {"has invalid format", [validation: :format]}]

    to_form(params, as: "contact", errors: errors)
  end
end
