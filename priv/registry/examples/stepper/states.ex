defmodule MojaUI.Examples.Stepper.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Stepper

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Errors and optional steps")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A step that needs attention, and one that may be skipped.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-3xl">
      <.stepper id="stepper-states" value={3} label={dgettext("examples", "Loan request")}>
        <:step label={dgettext("examples", "Applicant")} href="#applicant" />
        <:step
          label={dgettext("examples", "Documents")}
          description={dgettext("examples", "A file is missing")}
          error
          href="#documents"
        />
        <:step label={dgettext("examples", "Guarantor")} optional />
        <:step label={dgettext("examples", "Review")} />
      </.stepper>
    </div>
    """
  end
end
