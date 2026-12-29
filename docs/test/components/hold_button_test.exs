defmodule MojaUIDocs.Components.HoldButtonTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.HoldButton
  alias Phoenix.LiveView.JS

  defp confirm(on_confirm, target \\ nil) do
    assigns = %{on_confirm: on_confirm, target: target}

    ~H|<HoldButton.hold_button id="h" on_confirm={@on_confirm} target={@target} duration={800}>Hold</HoldButton.hold_button>|
    |> rendered_to_string()
    |> attr_of("#h", "data-on-confirm")
    |> JSON.decode!()
  end

  test "an event name is pushed, to its target; a %JS{} is run as it is" do
    assert confirm("delete") == [["push", %{"event" => "delete"}]]
    assert confirm("delete", "#box") == [["push", %{"event" => "delete", "target" => "#box"}]]
    assert [["hide", %{"to" => "#x"}]] = confirm(JS.hide(to: "#x"))
  end

  test "the time is one number for the script and for the fill" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <HoldButton.hold_button id="h" on_confirm="x" duration={800}>Hold</HoldButton.hold_button>
      """)

    assert attr_of(html, "#h", "data-duration") == "800"
    assert attr_of(html, "#h", "style") == "--hold: 800ms"
    assert attr_of(html, "#h", "phx-click") == nil
    assert attr_of(html, "#h", "data-again") == "Press again to confirm"
  end
end
