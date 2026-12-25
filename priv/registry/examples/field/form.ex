defmodule MojaUI.Examples.Field.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "A form with validation")

  def description,
    do: dgettext("examples", "A form validated on the server as it is filled.")

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "account") end)
     |> assign_new(:saved, fn -> nil end)}
  end

  def handle_event("validate", %{"account" => params}, socket) do
    {:noreply,
     assign(socket, form: to_form(params, as: "account", errors: errors(params)), saved: nil)}
  end

  def handle_event("save", %{"account" => params}, socket) do
    # A submit counts every field as used, so every error shows.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] ->
        {:noreply, assign(socket, form: to_form(%{}, as: "account"), saved: params["name"])}

      errors ->
        {:noreply,
         assign(socket, form: to_form(params, as: "account", errors: errors), saved: nil)}
    end
  end

  defp errors(params) do
    [
      name: blank(params["name"]),
      email: blank(params["email"]) || format(params["email"]),
      password: blank(params["password"]) || short(params["password"])
    ]
    |> Enum.flat_map(fn
      {_field, nil} -> []
      {field, error} -> [{field, error}]
    end)
  end

  defp blank(value) when value in [nil, ""], do: {"can't be blank", []}
  defp blank(_value), do: nil

  defp format(value), do: if(value =~ "@", do: nil, else: {"has invalid format", []})

  defp short(value) do
    if String.length(value) >= 8,
      do: nil,
      else:
        {"should be at least %{count} character(s)", [count: 8, validation: :length, kind: :min]}
  end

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
        <.field :let={c} field={@form[:name]} label={dgettext("examples", "Name")}>
          <.input {c} autocomplete="name" />
        </.field>
        <.field
          :let={c}
          field={@form[:email]}
          label={dgettext("examples", "Email")}
          description={dgettext("examples", "We use it to send your receipt.")}
        >
          <.input {c} type="email" autocomplete="email" />
        </.field>
        <.field :let={c} field={@form[:password]} label={dgettext("examples", "Password")}>
          <.input {c} type="password" autocomplete="new-password" />
        </.field>
        <.button type="submit">
          {dgettext("examples", "Create account")}
        </.button>
        <p :if={@saved} id={"#{@id}-saved"} role="status" class="text-sm text-muted-foreground">
          {dgettext("examples", "Account created for %{name}.", name: @saved)}
        </p>
      </.form>
    </div>
    """
  end
end
