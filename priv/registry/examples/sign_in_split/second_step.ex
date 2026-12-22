defmodule MojaUI.Examples.SignInSplit.SecondStep do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInSplit

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "With a second step")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "step") end)
     |> assign_new(:step, fn -> "credentials" end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("change", %{"step" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "step"))}
  end

  def handle_event("sign_in", %{"step" => %{"code" => _} = params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "step"), done: true)}
  end

  def handle_event("sign_in", %{"step" => _params}, socket) do
    # The host would check the password here.
    {:noreply, assign(socket, step: "code", form: to_form(%{}, as: "step"))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_split
        id={"#{@id}-block"}
        class="min-h-144"
        form={@form}
        step={@step}
        on_change="change"
        on_submit="sign_in"
        target={@myself}
        description={
          @step == "code" && dgettext("examples", "The code is in your authenticator app.")
        }
      >
        <:aside>
          <p class="text-2xl font-semibold tracking-tight">
            {dgettext("examples", "Invoices, quotes and receipts in one place.")}
          </p>
          <p class="text-sm text-muted-foreground">
            {dgettext("examples", "See what is paid and what is still owed.")}
          </p>
        </:aside>
      </.sign_in_split>
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host signs the person in.")}
      </p>
    </div>
    """
  end
end
