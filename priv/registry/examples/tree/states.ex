defmodule MojaUI.Examples.Tree.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tree

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Disabled, wrong and empty")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Disabled, wrong and empty trees.")

  defp items do
    [
      %{value: "monthly", label: dgettext("examples", "Monthly")},
      %{value: "yearly", label: dgettext("examples", "Yearly"), disabled: true},
      %{
        value: "older",
        label: dgettext("examples", "Plans"),
        children: [%{value: "weekly", label: dgettext("examples", "Weekly")}]
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-6">
      <.tree
        id="tree-states"
        label={dgettext("examples", "Plans, one not offered")}
        choice="multiple"
        items={items()}
        value={["monthly"]}
      />
      <.tree
        id="tree-disabled"
        label={dgettext("examples", "Plans, closed for changes")}
        items={items()}
        value="monthly"
        disabled
      />
      <div class="grid gap-1">
        <.tree
          id="tree-invalid"
          label={dgettext("examples", "Plan to renew")}
          items={items()}
          aria-describedby="tree-invalid-error"
          invalid
          class="rounded-md border border-destructive p-1"
        />
        <p id="tree-invalid-error" class="text-sm text-destructive">
          {dgettext("examples", "Choose a plan.")}
        </p>
      </div>
      <.tree id="tree-empty" label={dgettext("examples", "Saved searches")} items={[]} />
    </div>
    """
  end
end
