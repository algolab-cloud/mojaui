defmodule MojaUI.Examples.InputOtp.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Separate boxes, accepted and refused")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "The server answers a full code: a tick when it is right, a shake when it is not. Here 1234 is right."
      )

  @impl true
  def update(assigns, socket) do
    {:ok, socket |> assign(assigns) |> assign_new(:result, fn -> nil end)}
  end

  @impl true
  def handle_event("check", %{"value" => "1234"}, socket),
    do: {:noreply, assign(socket, :result, :accepted)}

  def handle_event("check", _params, socket),
    do: {:noreply, assign(socket, :result, :refused)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-code"}>{dgettext("examples", "Verification code")}</.label>
        <.input_otp
          id={"#{@id}-code"}
          name="code"
          length={4}
          variant="separate"
          size="lg"
          animate
          invalid={@result == :refused}
          success={@result == :accepted}
          on_complete="check"
          target={@myself}
        />
        <p
          id={"#{@id}-result"}
          role="alert"
          class="text-sm text-destructive empty:hidden"
          phx-no-format
        >{if @result == :refused, do: dgettext("examples", "That code is not right.")}</p>
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-pin"}>{dgettext("examples", "PIN")}</.label>
        <.input_otp id={"#{@id}-pin"} name="pin" length={4} size="sm" value="12" mask />
      </div>
    </div>
    """
  end
end
