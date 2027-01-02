defmodule Parity.Cases.Popover do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.Popover

  def cases do
    assigns = %{}

    [
      {"closed", sample(%{open: false})},
      {"open", sample(%{open: true})},
      {"anchor and offsets",
       ~H"""
       <.popover id="pa" class="me-2">
         <.popover_anchor for="pa" class="inline-block">Anchor</.popover_anchor>
         <.popover_trigger for="pa" size="icon" label="Info">i</.popover_trigger>
         <.popover_content for="pa" side="top" align="end" side_offset={8} align_offset={-4} anchor>
           <p>Anchored</p>
           <.popover_close for="pa" id="pa-done"><.button size="sm">Done</.button></.popover_close>
         </.popover_content>
       </.popover>
       """}
    ]
  end

  defp sample(assigns) do
    ~H"""
    <.popover id="pop" open={@open}>
      <.popover_trigger for="pop" variant="secondary">Open</.popover_trigger>
      <.popover_content for="pop" class="w-64">
        <.popover_header>
          <.popover_title for="pop">Title</.popover_title>
          <.popover_description for="pop">Details</.popover_description>
        </.popover_header>
        <.popover_close for="pop"><.button variant="outline">Close</.button></.popover_close>
      </.popover_content>
    </.popover>
    """
  end
end
