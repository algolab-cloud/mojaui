defmodule MojaUI.Examples.DatePicker.RangeForm do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DatePicker
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "Range in a form")

  def description,
    do: dgettext("examples", "The first and the last day are two fields of the form.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, form: form(%{}, nil), saved: nil)}

  def handle_event("validate", %{"leave" => params}, socket),
    do: {:noreply, assign(socket, form: form(params, :validate), saved: nil)}

  def handle_event("save", %{"leave" => params}, socket) do
    form = form(params, :validate)
    saved = if form.errors == [], do: {params["starts_on"], params["ends_on"]}
    {:noreply, assign(socket, form: form, saved: saved)}
  end

  defp form(params, action) do
    errors =
      if action && params["starts_on"] in [nil, ""],
        do: [starts_on: {dgettext("examples", "Choose the days you are away."), []}],
        else: []

    to_form(params, as: :leave, errors: errors)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.form
        for={@form}
        id="range-form"
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="flex w-full max-w-sm flex-col gap-6"
      >
        <.field
          :let={c}
          field={@form[:starts_on]}
          label={dgettext("examples", "Leave")}
          description={dgettext("examples", "At most 21 days at a time.")}
        >
          <.date_picker {c} mode="range" end_field={@form[:ends_on]} max_days={21} />
        </.field>
        <.button type="submit" id="range-form-save" class="self-start">
          {dgettext("examples", "Ask for leave")}
        </.button>
        <p :if={@saved} id="range-form-saved" role="status" class="text-sm text-muted-foreground">
          {elem(@saved, 0)} – {elem(@saved, 1)}
        </p>
      </.form>
    </div>
    """
  end
end
