defmodule MojaUI.Examples.Field.Errors do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Errors")

  def description,
    do: dgettext("examples", "A field with an error marks its control.")

  def render(assigns) do
    # Pairs are `{message, options}`, as Ecto gives them. The field translates
    # them from the host's `errors` domain; the last one carries a count.
    assigns =
      assign(assigns,
        blank: [{"can't be blank", []}],
        several: [
          {"has invalid format", []},
          {"should be at least %{count} character(s)",
           [count: 8, validation: :length, kind: :min]}
        ]
      )

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field
        :let={c}
        id={"#{@id}-name"}
        label={dgettext("examples", "Name")}
        errors={@blank}
      >
        <.input {c} value="" />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-email"}
        label={dgettext("examples", "Email")}
        description={dgettext("examples", "We use it to send your receipt.")}
        errors={@several}
      >
        <.input {c} type="email" value="amina" />
      </.field>
    </div>
    """
  end
end
