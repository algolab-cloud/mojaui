defmodule MojaUI.Examples.Form.Signup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Checkbox
  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.NativeSelect
  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Sign up")

  def description,
    do: dgettext("examples", "A sign-up form with `field`, validation and translated errors.")

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> initial_form() end)
     |> assign_new(:saved, fn -> nil end)}
  end

  def handle_event("validate", %{"signup" => params}, socket) do
    {:noreply,
     assign(socket,
       form: to_form(params, as: "signup", errors: errors(params)),
       saved: nil
     )}
  end

  def handle_event("save", %{"signup" => params}, socket) do
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] ->
        {:noreply, assign(socket, form: initial_form(), saved: params["name"])}

      errors ->
        {:noreply,
         assign(socket, form: to_form(params, as: "signup", errors: errors), saved: nil)}
    end
  end

  defp initial_form, do: to_form(%{"plan" => "free"}, as: "signup")

  defp errors(params) do
    [
      name: blank(params["name"]),
      email: blank(params["email"]) || format(params["email"]),
      password: blank(params["password"]) || short(params["password"]),
      country: blank(params["country"]),
      terms: accepted(params["terms"])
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

  defp accepted("true"), do: nil
  defp accepted(_value), do: dgettext("examples", "You must accept the terms.")

  def render(assigns) do
    assigns =
      assign(assigns, :countries, [
        {dgettext("examples", "Kenya"), "ke"},
        {dgettext("examples", "Tanzania"), "tz"},
        {dgettext("examples", "Uganda"), "ug"}
      ])

    ~H"""
    <div id={@id} class="w-full max-w-xl">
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
        <.field :let={c} field={@form[:country]} label={dgettext("examples", "Country")}>
          <.native_select
            {c}
            options={@countries}
            prompt={dgettext("examples", "Choose a country")}
          />
        </.field>
        <.field
          :let={c}
          field={@form[:plan]}
          label={dgettext("examples", "Plan")}
          description={dgettext("examples", "You can change it later.")}
        >
          <.radio_group {c} aria-labelledby={"#{c.id}-label"}>
            <:item value="free" label={dgettext("examples", "Free")} />
            <:item value="pro" label={dgettext("examples", "Pro")} />
          </.radio_group>
        </.field>
        <.field
          :let={c}
          field={@form[:terms]}
          orientation="horizontal"
          label={dgettext("examples", "Accept terms and conditions")}
          description={dgettext("examples", "You can read them at any time.")}
        >
          <.checkbox {c} />
        </.field>
        <.button type="submit">
          {dgettext("examples", "Create account")}
        </.button>
        <p :if={@saved} id="signup-saved" role="status" class="text-sm text-muted-foreground">
          {dgettext("examples", "Account created for %{name}.", name: @saved)}
        </p>
      </.form>
    </div>
    """
  end
end
