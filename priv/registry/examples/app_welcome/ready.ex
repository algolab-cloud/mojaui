defmodule MojaUI.Examples.AppWelcome.Ready do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AppWelcome
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Item

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Every step done")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, done: ~w(shop product people order))}

  @impl true
  # An example only: a host opens the step's page, and knows when it is done.
  def handle_event("step", %{"id" => id}, socket),
    do: {:noreply, update(socket, :done, &[id | &1])}

  def handle_event("skip", _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.app_welcome
        id={"#{@id}-block"}
        title={dgettext("examples", "Welcome, Asha")}
        description={dgettext("examples", "Four short steps, and the shop is open.")}
        steps={steps(@done)}
        on_step="step"
        on_skip="skip"
        target={@myself}
      >
        <:ready>
          <.button size="sm">{dgettext("examples", "Open the shop")}</.button>
        </:ready>
        <:help>
          <div class="grid gap-2 sm:grid-cols-2">
            <.item variant="outline" size="sm" href="#guide">
              <.item_media variant="icon"><.icon name="scroll-text" /></.item_media>
              <.item_content>
                <.item_title>{dgettext("examples", "Read the guide")}</.item_title>
                <.item_description>
                  {dgettext("examples", "Every step, with pictures.")}
                </.item_description>
              </.item_content>
            </.item>
            <.item variant="outline" size="sm" href="#ask">
              <.item_media variant="icon"><.icon name="life-buoy" /></.item_media>
              <.item_content>
                <.item_title>{dgettext("examples", "Ask us")}</.item_title>
                <.item_description>{dgettext("examples", "A person answers.")}</.item_description>
              </.item_content>
            </.item>
          </div>
        </:help>
      </.app_welcome>
    </div>
    """
  end

  defp steps(done) do
    [
      %{
        id: "shop",
        title: dgettext("examples", "Name your shop"),
        description: dgettext("examples", "It stands on every receipt."),
        action: dgettext("examples", "Give a name"),
        icon: "building-2",
        note: dgettext("examples", "1 minute"),
        done: "shop" in done
      },
      %{
        id: "product",
        title: dgettext("examples", "Add what you sell"),
        description: dgettext("examples", "A name and a price are enough to begin."),
        action: dgettext("examples", "Add a product"),
        icon: "package",
        note: dgettext("examples", "2 minutes"),
        done: "product" in done
      },
      %{
        id: "people",
        title: dgettext("examples", "Invite the people you work with"),
        description: dgettext("examples", "Each one gets a sign-in of their own."),
        action: dgettext("examples", "Invite"),
        icon: "users",
        note: dgettext("examples", "1 minute"),
        done: "people" in done
      },
      %{
        id: "order",
        title: dgettext("examples", "Make a first order"),
        description: dgettext("examples", "Try it with a small one. You can delete it after."),
        action: dgettext("examples", "New order"),
        icon: "shopping-cart",
        note: dgettext("examples", "1 minute"),
        done: "order" in done
      }
    ]
  end
end
