defmodule MojaUI.Examples.Collapsible.Settings do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Collapsible
  import MojaUI.Components.Field
  import MojaUI.Components.Icon
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Settings panel")

  def description,
    do: dgettext("examples", "The everyday settings show; the rest wait behind a heading.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.card>
        <.card_header>
          <.card_title>{dgettext("examples", "Call settings")}</.card_title>
        </.card_header>
        <.card_content class="grid gap-4">
          <.field
            :let={c}
            id="collapsible-settings-ring"
            name="ring"
            label={dgettext("examples", "Ring for (seconds)")}
          >
            <.input {c} type="number" value="20" />
          </.field>
          <.collapsible id="collapsible-settings" class="group grid gap-4">
            <.collapsible_trigger class="flex w-full items-center justify-between rounded-md text-sm font-medium">
              {dgettext("examples", "Advanced")} <.icon name="chevrons-up-down" />
            </.collapsible_trigger>
            <.collapsible_content class="grid gap-4">
              <.field
                :let={c}
                id="collapsible-settings-retry"
                name="retry"
                label={dgettext("examples", "Retry after (minutes)")}
              >
                <.input {c} type="number" value="5" />
              </.field>
              <.field
                :let={c}
                id="collapsible-settings-limit"
                name="limit"
                label={dgettext("examples", "Calls at once")}
              >
                <.input {c} type="number" value="3" />
              </.field>
            </.collapsible_content>
          </.collapsible>
        </.card_content>
      </.card>
    </div>
    """
  end
end
