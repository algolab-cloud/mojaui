defmodule MojaUI.Examples.SignInSimple.CodeStep do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInSimple

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A second step")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "two") end)
     |> assign_new(:step, fn -> "credentials" end)
     |> assign_new(:error, fn -> nil end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("change", %{"two" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "two"))}
  end

  def handle_event("sign_in", %{"two" => %{"code" => code} = params}, socket) do
    if code == "123456" do
      {:noreply, assign(socket, form: to_form(params, as: "two"), done: true, error: nil)}
    else
      error = dgettext("examples", "That code is not right.")
      {:noreply, assign(socket, form: to_form(params, as: "two"), done: false, error: error)}
    end
  end

  def handle_event("sign_in", %{"two" => _params}, socket) do
    # The host would check the password here, and send the code.
    {:noreply, assign(socket, step: "code", form: to_form(%{}, as: "two"), error: nil)}
  end

  def handle_event("back", _params, socket) do
    {:noreply,
     assign(socket, step: "credentials", form: to_form(%{}, as: "two"), error: nil, done: false)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_simple
        id={"#{@id}-block"}
        form={@form}
        step={@step}
        error={@error}
        on_change="change"
        on_submit="sign_in"
        on_back="back"
        target={@myself}
        description={
          @step == "credentials" && dgettext("examples", "The code of this example is 123456.")
        }
      />
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host signs the person in.")}
      </p>
    </div>
    """
  end
end
