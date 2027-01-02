defmodule Parity.Cases.Segmented do
  use Parity.Cases
  import MojaUI.Components.Segmented

  def cases do
    assigns = %{}

    [
      {"tabs links none chosen",
       ~H"""
       <.segmented_tabs
         label="Tabs"
         items={[%{value: "a", label: "A", patch: "?t=a"}, %{value: "b", label: "B", patch: "?t=b"}]}
       />
       """},
      {"tabs buttons with item rest",
       ~H"""
       <.segmented_tabs
         label="Mode"
         value="a"
         on_change="pick"
         class="w-full"
         items={[
           %{value: "a", label: "A", rest: %{"phx-value-view" => "day"}},
           %{value: "b", label: "B"}
         ]}
       />
       """},
      {"tabs empty", ~H|<.segmented_tabs label="Empty" items={[]} />|},
      {"range none chosen", ~H|<.range_buttons
  label="Range"
  items={[%{value: "1", label: "1D"}, %{value: "7", label: "7D"}]}
  class="gap-2"
/>|},
      {"live dot custom label", ~H|<.live_dot label="Streaming" />|},
      {"live dot bare default", ~H|<.live_dot />|},
      {"live dot with text", ~H|<.live_dot class="text-xs">Online</.live_dot>|}
    ]
  end
end
