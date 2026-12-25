defmodule MojaUI.Examples.Textarea.WithField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "In a field")

  def description,
    do: dgettext("examples", "With a label, help text and an error.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :errors, [dgettext("examples", "Write at least a sentence.")])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field
        :let={c}
        id={"#{@id}-bio"}
        label={dgettext("examples", "Bio")}
        description={dgettext("examples", "A few words about you.")}
      >
        <.textarea {c} name="bio" placeholder={dgettext("examples", "Tell us about yourself.")} />
      </.field>

      <.field :let={c} id={"#{@id}-reason"} label={dgettext("examples", "Reason")} errors={@errors}>
        <.textarea {c} name="reason" value="Hi" />
      </.field>
    </div>
    """
  end
end
