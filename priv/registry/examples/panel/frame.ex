defmodule MojaUI.Examples.Panel.Frame do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Panel

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A frame around panels")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A soft frame around one or more inner panels.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.frame id="frame" class="max-w-xl">
        <.frame_header>
          <.frame_title>{dgettext("examples", "Create your account")}</.frame_title>
          <.frame_description>
            {dgettext("examples", "We will send you a code.")}
          </.frame_description>
        </.frame_header>
        <.frame_panel>
          <.panel framed={false}>
            <.facts>
              <:row label={dgettext("examples", "Plan")}>{"TZS 350,000"}</:row>
            </.facts>
          </.panel>
        </.frame_panel>
        <.frame_footer class="text-sm text-muted-foreground">
          {dgettext("examples", "You can change this later.")}
        </.frame_footer>
      </.frame>
    </div>
    """
  end
end
