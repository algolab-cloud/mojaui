defmodule Parity.Cases.Sheet do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.Sheet

  def cases do
    assigns = %{}

    [
      {"closed", sample(%{open: false, side: "end"})},
      {"open start", sample(%{open: true, side: "start"})},
      {"no close button",
       ~H"""
       <.sheet id="sh" side="bottom">
         <.sheet_trigger for="sh" size="icon" label="Open">x</.sheet_trigger>
         <.sheet_content for="sh" show_close={false}>
           <.sheet_title for="sh">T</.sheet_title>
         </.sheet_content>
       </.sheet>
       """}
    ]
  end

  defp sample(assigns) do
    ~H"""
    <.sheet id="panel" side={@side} open={@open} class="me-2">
      <.sheet_trigger for="panel" variant="outline">Open</.sheet_trigger>
      <.sheet_content for="panel" class="p-6">
        <.sheet_header>
          <.sheet_title for="panel">Filters</.sheet_title>
          <.sheet_description for="panel">Narrow the list.</.sheet_description>
        </.sheet_header>
        <.sheet_footer>
          <.sheet_close for="panel"><.button variant="outline">Done</.button></.sheet_close>
        </.sheet_footer>
      </.sheet_content>
    </.sheet>
    """
  end
end
