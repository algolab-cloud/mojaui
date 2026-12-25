defmodule MojaUI.Examples.Questionnaire.Dialog do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Questionnaire

  def title, do: dgettext("examples", "In a dialog")

  def description,
    do: dgettext("examples", "A short survey opened from a button.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:form, fn -> to_form(%{}, as: "a") end)
     |> assign_new(:step, fn -> 1 end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.dialog id={"#{@id}-dialog"}>
        <.dialog_trigger for={"#{@id}-dialog"}>
          {dgettext("examples", "Ask for a call back")}
        </.dialog_trigger>
        <.dialog_content for={"#{@id}-dialog"}>
          <.dialog_header>
            <.dialog_title for={"#{@id}-dialog"}>
              {dgettext("examples", "Ask for a call back")}
            </.dialog_title>
            <.dialog_description for={"#{@id}-dialog"}>
              {dgettext("examples", "Two short questions.")}
            </.dialog_description>
          </.dialog_header>
          <.questionnaire
            :if={!@done}
            id={"#{@id}-q"}
            for={@form}
            step={@step}
            on_change="change"
            on_step="step"
            on_submit="save"
            target={@myself}
          >
            <:question
              field={:when}
              title={dgettext("examples", "When should we call?")}
              options={[
                {dgettext("examples", "Morning"), "am"},
                {dgettext("examples", "Afternoon"), "pm"},
                {dgettext("examples", "Evening"), "eve"}
              ]}
            />
            <:question
              field={:note}
              title={dgettext("examples", "Anything else we should know?")}
              type="text"
              placeholder={dgettext("examples", "Type your answer")}
            />
          </.questionnaire>
          <p :if={@done} role="status" class="text-sm font-medium">
            {dgettext("examples", "Thank you for your answers.")}
          </p>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end

  @impl true
  def handle_event("change", params, socket), do: {:noreply, answer(socket, params)}

  def handle_event("step", %{"step" => step} = params, socket) do
    socket = answer(socket, params)
    step = String.to_integer(step)
    {:noreply, assign(socket, step: step)}
  end

  def handle_event("save", params, socket),
    do: {:noreply, socket |> answer(params) |> assign(done: true)}

  defp answer(socket, params) do
    answers = Map.get(params, "a", socket.assigns.form.params)
    answers = if field = params["skip"], do: Map.delete(answers, field), else: answers
    assign(socket, form: to_form(answers, as: "a"))
  end
end
