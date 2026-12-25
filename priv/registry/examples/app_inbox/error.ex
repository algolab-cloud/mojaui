defmodule MojaUI.Examples.AppInbox.Error do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AppInbox

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "When they do not load")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.app_inbox
        id={"#{@id}-block"}
        folders={folders()}
        folder="inbox"
        messages={[]}
        error
        on_retry="again"
        class="h-full"
      >
        <:body></:body>
      </.app_inbox>
    </div>
    """
  end

  defp folders do
    [
      %{id: "inbox", label: dgettext("examples", "Inbox"), icon: "inbox", patch: "?folder=inbox"},
      %{
        id: "starred",
        label: dgettext("examples", "Starred"),
        icon: "star",
        patch: "?folder=starred"
      },
      %{id: "sent", label: dgettext("examples", "Sent"), icon: "send", patch: "?folder=sent"},
      %{
        id: "archive",
        label: dgettext("examples", "Archive"),
        icon: "archive",
        patch: "?folder=archive"
      },
      %{id: "bin", label: dgettext("examples", "Bin"), icon: "trash-2", patch: "?folder=bin"}
    ]
  end
end
