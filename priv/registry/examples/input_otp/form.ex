defmodule MojaUI.Examples.InputOtp.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.InputOtp

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server validates the code and shows the error under the field.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "verify") end)
     |> assign_new(:verified, fn -> false end)}
  end

  @impl true
  def handle_event("validate", %{"verify" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "verify", errors: errors(params)))}
  end

  def handle_event("save", %{"verify" => params}, socket) do
    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] ->
        {:noreply, assign(socket, verified: true, form: to_form(params, as: "verify"))}

      errors ->
        {:noreply,
         assign(socket, verified: false, form: to_form(params, as: "verify", errors: errors))}
    end
  end

  defp errors(%{"code" => code}) when byte_size(code) >= 6, do: []
  defp errors(%{"code" => ""}), do: [code: {"can't be blank", []}]

  defp errors(_params),
    do: [
      code:
        {"should be at least %{count} character(s)", [count: 6, validation: :length, kind: :min]}
    ]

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
        class="grid gap-6"
      >
        <.field
          :let={c}
          field={@form[:code]}
          label={dgettext("examples", "Verification code")}
          description={dgettext("examples", "We sent it to your phone.")}
        >
          <.input_otp {c} length={6} groups={[3, 3]} />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Verify")}</.button>
        <p :if={@verified} id={"#{@id}-verified"} role="status" class="text-sm font-medium">
          {dgettext("examples", "Code accepted.")}
        </p>
      </.form>
    </div>
    """
  end
end
