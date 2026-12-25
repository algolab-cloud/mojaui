defmodule MojaUI.Examples.Tree.Lazy do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tree

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Children from the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Children are loaded from the server when a branch opens.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, loaded: %{}, failed: %{}, asked: 0)}

  @impl true
  def handle_event("load", %{"value" => value}, socket) do
    %{loaded: loaded, failed: failed, asked: asked} = socket.assigns
    asked = asked + 1

    # The last branch fails the first time, to show what that looks like.
    if value == "west" and not Map.has_key?(failed, value) do
      {:noreply, assign(socket, asked: asked, failed: Map.put(failed, value, asked))}
    else
      {:noreply,
       assign(socket,
         asked: asked,
         loaded: Map.put(loaded, value, villages(value)),
         failed: Map.delete(failed, value)
       )}
    end
  end

  defp villages(region) do
    for n <- 1..3,
        do: %{value: "#{region}-#{n}", label: dgettext("examples", "Village %{n}", n: n)}
  end

  defp items(loaded, failed) do
    for {value, label} <- [
          {"north", dgettext("examples", "Northern region")},
          {"south", dgettext("examples", "Southern region")},
          {"west", dgettext("examples", "Western region")}
        ] do
      case loaded do
        %{^value => children} -> %{value: value, label: label, children: children}
        _ -> %{value: value, label: label, lazy: true, failed: failed[value]}
      end
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.tree
        id="tree-lazy"
        label={dgettext("examples", "Regions")}
        items={items(@loaded, @failed)}
        on_load="load"
        target={@myself}
      />
    </div>
    """
  end
end
