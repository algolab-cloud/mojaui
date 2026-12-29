defmodule MojaUI.Examples.Questionnaire.Bar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Questionnaire

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "With a bar")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A bar moves with the step, and each question rises into its place.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, form: to_form(%{}, as: "visit"), step: 1)}

  @impl true
  def handle_event("change", params, socket), do: {:noreply, answer(socket, params)}

  def handle_event("step", %{"step" => step} = params, socket),
    do: {:noreply, socket |> answer(params) |> assign(:step, String.to_integer(step))}

  defp answer(socket, %{"visit" => answers}),
    do: assign(socket, :form, to_form(answers, as: "visit"))

  defp answer(socket, _params), do: socket

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.questionnaire
        id="visit-questions"
        for={@form}
        step={@step}
        progress="bar"
        animate
        on_change="change"
        on_step="step"
        on_submit="change"
        target={@myself}
      >
        <:question
          field={:work}
          title={dgettext("examples", "What do you work on most?")}
          options={[
            {dgettext("examples", "Design"), "design"},
            {dgettext("examples", "Engineering"), "engineering"}
          ]}
        />
        <:question
          field={:tools}
          type="multiple"
          title={dgettext("examples", "Which tools do you use today?")}
          options={[
            {dgettext("examples", "Spreadsheets"), "spreadsheets"},
            {dgettext("examples", "Calendar"), "calendar"}
          ]}
        />
        <:question
          field={:notes}
          type="text"
          title={dgettext("examples", "Is there anything else we should know?")}
        />
      </.questionnaire>
    </div>
    """
  end
end
