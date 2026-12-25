defmodule MojaUI.Examples.Questionnaire.Validation do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Questionnaire

  def title, do: dgettext("examples", "Validated on the server")

  def description,
    do: dgettext("examples", "The server keeps the step until the answer is good, and says why.")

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
          field={:note}
          title={dgettext("examples", "What is your order number?")}
          type="text"
          required
          placeholder="1042"
        />
        <:question
          field={:when}
          title={dgettext("examples", "When should we call?")}
          options={[
            {dgettext("examples", "Morning"), "am"},
            {dgettext("examples", "Afternoon"), "pm"},
            {dgettext("examples", "Evening"), "eve"}
          ]}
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
    errors = if step > socket.assigns.step, do: errors(socket.assigns.form.params), else: []

    if errors == [],
      do: {:noreply, assign(socket, step: step)},
      else:
        {:noreply,
         assign(socket, form: to_form(socket.assigns.form.params, as: "a", errors: errors))}
  end

  def handle_event("save", params, socket),
    do: {:noreply, socket |> answer(params) |> assign(done: true)}

  defp answer(socket, params) do
    answers = Map.get(params, "a", socket.assigns.form.params)
    answers = if field = params["skip"], do: Map.delete(answers, field), else: answers
    assign(socket, form: to_form(answers, as: "a"))
  end

  defp errors(%{"note" => note}) do
    if note =~ ~r/\A\d{4}\z/,
      do: [],
      else: [note: dgettext("examples", "Use the four digits on your receipt.")]
  end

  defp errors(_), do: [note: dgettext("examples", "Use the four digits on your receipt.")]
end
