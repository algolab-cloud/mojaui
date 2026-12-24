defmodule MojaUI.Examples.Accordion.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Opened by the server")

  def description,
    do:
      dgettext(
        "examples",
        "The server decides which section is open: each button assigns a new value."
      )

  def mount(socket), do: {:ok, assign(socket, tick: 0, open: "delivery")}

  def handle_event("open", %{"item" => item}, socket), do: {:noreply, assign(socket, :open, item)}
  def handle_event("close-all", _params, socket), do: {:noreply, assign(socket, :open, nil)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <div class="flex flex-wrap gap-2">
        <.button
          id="accordion-open-returns"
          variant="outline"
          size="sm"
          phx-click="open"
          phx-value-item="returns"
          phx-target={@myself}
        >
          {dgettext("examples", "Open returns")}
        </.button>
        <.button
          id="accordion-open-support"
          variant="outline"
          size="sm"
          phx-click="open"
          phx-value-item="support"
          phx-target={@myself}
        >
          {dgettext("examples", "Open support")}
        </.button>
        <.button
          id="accordion-close-all"
          variant="ghost"
          size="sm"
          phx-click="close-all"
          phx-target={@myself}
        >
          {dgettext("examples", "Close all")}
        </.button>
      </div>
      <p id="accordion-server-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server opens: %{item}", item: @open),
          else: dgettext("examples", "The server opens nothing.")}
      </p>
      <.accordion :let={a} id="accordion-server" type="single" value={@open} class="w-full max-w-lg">
        <.accordion_item {a} value="delivery">
          <.accordion_trigger>
            {dgettext("examples", "How long does delivery take?")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Orders arrive within 3 to 5 working days. You get a tracking link by SMS the day your order ships."
            )}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="returns">
          <.accordion_trigger>{dgettext("examples", "Can I return an item?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Yes. You can return anything you have not used within 30 days, and we refund the full price."
            )}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="support">
          <.accordion_trigger>{dgettext("examples", "How do I reach support?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Write to the support team from your account, or call us on weekdays between 8:00 and 17:00."
            )}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
