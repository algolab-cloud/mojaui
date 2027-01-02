defmodule Parity.Cases.Marker do
  use Parity.Cases
  import MojaUI.Components.{Icon, Marker}

  def cases do
    variants =
      for variant <- ~w(default separator border) do
        assigns = %{variant: variant}

        {"variant #{variant}", ~H|<.marker id="m1" variant={@variant}>
  <.marker_content>Note</.marker_content>
</.marker>|}
      end

    assigns = %{}

    variants ++
      [
        {"button", ~H|<.marker type="button" class="font-medium">
  <.marker_icon><.icon name="info" /></.marker_icon><.marker_content>More</.marker_content>
</.marker>|},
        {"link", ~H|<.marker href="/all">
  <.marker_content>All</.marker_content>
</.marker>|},
        {"shimmer", ~H|<.marker role="status">
  <.marker_content shimmer>Working…</.marker_content>
</.marker>|}
      ]
  end
end
