defmodule MojaUI.Examples.SignUpSplit.Picture do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpSplit

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Picture and form")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "pictured") end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("check", %{"pictured" => params}, socket) do
    {:noreply, assign(socket, form: form_of(params), done: false)}
  end

  def handle_event("create", %{"pictured" => params}, socket) do
    # An example only: a host makes the account here.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    form = form_of(params)
    {:noreply, assign(socket, form: form, done: form.errors == [])}
  end

  defp form_of(params), do: to_form(params, as: "pictured", errors: errors(params))

  defp errors(params) do
    errors =
      if String.length(params["password"] || "") < 8,
        do: [password: {"should be at least %{count} character(s)", [count: 8]}],
        else: []

    errors
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_split
        id={"#{@id}-block"}
        class="min-h-144"
        form={@form}
        on_change="check"
        on_submit="create"
        target={@myself}
      >
        <:aside>
          <svg
            viewBox="0 0 400 600"
            preserveAspectRatio="xMidYMid slice"
            aria-hidden="true"
            class="absolute inset-0 size-full"
          >
            <circle cx="290" cy="150" r="60" class="fill-chart-4" />
            <path d="M0 420 L120 260 L230 420 Z" class="fill-chart-2" />
            <path d="M80 440 L250 230 L420 440 Z" class="fill-chart-3" />
            <path d="M0 400 Q100 370 200 410 T400 390 V600 H0 Z" class="fill-chart-1" />
          </svg>
        </:aside>
      </.sign_up_split>
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host makes the account.")}
      </p>
    </div>
    """
  end
end
