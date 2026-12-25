defmodule MojaUI.Examples.Questionnaire.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Questionnaire

  @form "setup"

  def title, do: dgettext("examples", "Three questions")

  def description,
    do: dgettext("examples", "Three questions, one at a time, with the step held by the server.")

  @impl true
  def mount(socket), do: {:ok, start(socket)}

  @impl true
  def handle_event("change", params, socket), do: {:noreply, answer(socket, params)}

  # Next, Previous, Skip, and the form's recovery after a reconnect.
  def handle_event("step", %{"step" => step} = params, socket) do
    socket = answer(socket, params)
    step = String.to_integer(step)
    missing? = step > 1 and socket.assigns.form.params["role"] in [nil, ""]

    if missing?,
      do: {:noreply, role_error(socket)},
      else: {:noreply, assign(socket, step: step)}
  end

  def handle_event("save", params, socket),
    do: {:noreply, socket |> answer(params) |> assign(done: true)}

  def handle_event("restart", _params, socket), do: {:noreply, start(socket)}

  defp start(socket), do: assign(socket, form: to_form(%{}, as: @form), step: 1, done: false)

  defp answer(socket, params) do
    answers = Map.get(params, @form, socket.assigns.form.params)
    answers = if field = params["skip"], do: Map.delete(answers, field), else: answers
    assign(socket, form: to_form(answers, as: @form))
  end

  defp role_error(socket) do
    errors = [role: dgettext("examples", "Choose an answer to continue.")]
    assign(socket, form: to_form(socket.assigns.form.params, as: @form, errors: errors), step: 1)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.questionnaire
        :if={!@done}
        id="setup-questions"
        for={@form}
        step={@step}
        on_change="change"
        on_step="step"
        on_submit="save"
        target={@myself}
      >
        <:question
          field={:role}
          title={dgettext("examples", "What do you work on most?")}
          options={roles()}
          required
        />
        <:question
          field={:tools}
          type="multiple"
          title={dgettext("examples", "Which tools do you use today?")}
          description={dgettext("examples", "Choose as many as you like.")}
          options={tools()}
        />
        <:question
          field={:notes}
          type="text"
          title={dgettext("examples", "Is there anything else we should know?")}
          placeholder={dgettext("examples", "Type your answer")}
        />
      </.questionnaire>
      <div :if={@done} id="setup-done" role="status" class="grid justify-items-start gap-4 text-sm">
        <p class="text-base font-medium">{dgettext("examples", "Thank you for your answers.")}</p>
        <dl class="grid grid-cols-[auto_1fr] gap-x-4 gap-y-1">
          <dt class="text-muted-foreground">{dgettext("examples", "Work")}</dt>
          <dd>{labels(roles(), @form.params["role"])}</dd>
          <dt class="text-muted-foreground">{dgettext("examples", "Tools")}</dt>
          <dd>{labels(tools(), @form.params["tools"])}</dd>
          <dt class="text-muted-foreground">{dgettext("examples", "Notes")}</dt>
          <dd>{labels([], @form.params["notes"])}</dd>
        </dl>
        <.button variant="outline" phx-click="restart" phx-target={@myself}>
          {dgettext("examples", "Start again")}
        </.button>
      </div>
    </div>
    """
  end

  defp roles do
    [
      %{
        label: dgettext("examples", "Design"),
        value: "design",
        description: dgettext("examples", "Screens, flows and drawings")
      },
      %{
        label: dgettext("examples", "Engineering"),
        value: "engineering",
        description: dgettext("examples", "Code and the systems it runs on")
      },
      %{
        label: dgettext("examples", "Support"),
        value: "support",
        description: dgettext("examples", "Answers for customers")
      }
    ]
  end

  defp tools do
    [
      {dgettext("examples", "Spreadsheets"), "spreadsheets"},
      {dgettext("examples", "Chat"), "chat"},
      {dgettext("examples", "Calendar"), "calendar"}
    ]
  end

  defp labels(options, answer) do
    names = Map.new(options, fn option -> pair(option) end)

    case answer |> List.wrap() |> Enum.reject(&(&1 == "")) do
      [] -> "–"
      values -> Enum.map_join(values, ", ", &Map.get(names, &1, &1))
    end
  end

  defp pair(%{label: label, value: value}), do: {value, label}
  defp pair({label, value}), do: {value, label}
end
