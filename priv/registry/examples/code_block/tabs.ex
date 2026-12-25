defmodule MojaUI.Examples.CodeBlock.Tabs do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Tabs

  def title, do: dgettext("examples", "In tabs")

  def description,
    do: dgettext("examples", "One tab for each way of doing the same thing.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.tabs id="code-block-tabs" value="mix">
        <.tabs_list for="code-block-tabs" label={dgettext("examples", "Ways to install")}>
          <.tabs_trigger for="code-block-tabs" value="mix">{"Mix"}</.tabs_trigger>
          <.tabs_trigger for="code-block-tabs" value="npm">{"npm"}</.tabs_trigger>
        </.tabs_list>
        <.tabs_content for="code-block-tabs" value="mix">
          <.code_block id="code-block-tab-mix" code="mix deps.get" />
        </.tabs_content>
        <.tabs_content for="code-block-tabs" value="npm">
          <.code_block id="code-block-tab-npm" code="npm install" />
        </.tabs_content>
      </.tabs>
    </div>
    """
  end
end
