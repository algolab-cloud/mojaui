defmodule MojaUI.Examples.Questionnaire.Skip do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Questionnaire

  def title, do: dgettext("examples", "Optional question")

  def description,
    do:
      dgettext(
        "examples",
        "A question that is not required can be skipped, and its answer is dropped."
      )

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
          required
        />
        <:question
          field={:note}
          title={dgettext("examples", "Anything else we should know?")}
          type="text"
          placeholder={dgettext("examples", "Type your answer")}
        />
        <:question
          field={:topics}
          title={dgettext("examples", "What is it about?")}
          type="multiple"
          options={[
            {dgettext("examples", "Orders"), "orders"},
            {dgettext("examples", "Payments"), "payments"},
            {dgettext("examples", "Delivery"), "delivery"}
          ]}
          description={dgettext("examples", "Choose all that apply.")}
        />
      </.questionnaire>
      <p :if={@done} role="status" class="text-sm font-medium">
        {dgettext("examples", "Thank you for your answers.")}
      </p>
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
