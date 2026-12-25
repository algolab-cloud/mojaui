defmodule MojaUI.Examples.Collapsible.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Collapsible
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Show more")

  def description,
    do: dgettext("examples", "Shows more of a list; the browser keeps it open.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm flex-col gap-2 p-6">
      <h3 class="text-sm font-semibold">{dgettext("examples", "Starred repositories")}</h3>
      <div class="rounded-md border px-4 py-2 font-mono text-sm">{"acme/ui"}</div>
      <div class="rounded-md border px-4 py-2 font-mono text-sm">{"acme/docs"}</div>
      <.collapsible id="collapsible-basic" class="group flex flex-col gap-2">
        <.collapsible_trigger
          id="collapsible-basic-trigger"
          class={button_variants(variant: "ghost", size: "sm") <> " self-start"}
        >
          <span class="group-open:hidden">{dgettext("examples", "Show 3 more")}</span>
          <span class="hidden group-open:inline">{dgettext("examples", "Show less")}</span>
          <.icon name="chevrons-up-down" />
        </.collapsible_trigger>
        <.collapsible_content class="flex flex-col gap-2">
          <div class="rounded-md border px-4 py-2 font-mono text-sm">{"acme/billing"}</div>
          <div class="rounded-md border px-4 py-2 font-mono text-sm">{"acme/sms-gateway"}</div>
          <div class="rounded-md border px-4 py-2 font-mono text-sm">{"acme/dashboards"}</div>
        </.collapsible_content>
      </.collapsible>
    </div>
    """
  end
end
