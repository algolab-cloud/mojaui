defmodule MojaUI.Examples.SignInSplit.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInSplit

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Form and message")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "split") end)
     |> assign_new(:error, fn -> nil end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("change", %{"split" => params}, socket) do
    # Keeps what is typed through a patch and a reconnect.
    {:noreply, assign(socket, form: to_form(params, as: "split"))}
  end

  def handle_event("sign_in", %{"split" => params}, socket) do
    # An example only: a host checks the email and the password here.
    form = to_form(params, as: "split")

    if String.length(params["password"] || "") < 8 do
      {:noreply,
       assign(socket,
         form: form,
         done: false,
         error: dgettext("examples", "Wrong email or password.")
       )}
    else
      {:noreply, assign(socket, form: form, done: true, error: nil)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_split
        id={"#{@id}-block"}
        class="min-h-144"
        form={@form}
        error={@error}
        on_change="change"
        on_submit="sign_in"
        target={@myself}
        forgot_href="#forgot"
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
