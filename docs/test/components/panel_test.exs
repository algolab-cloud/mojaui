defmodule MojaUIDocs.Components.PanelTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Panel

  defp boxed(assigns) do
    ~H"""
    <.panel id="p" framed={@framed} heading={@heading} class="mt-2">
      <:header title="Estimate" description="Up to 2 Dec"><button>Go</button></:header>
      body
      <:footer>Footer</:footer>
    </.panel>
    """
  end

  defp render_boxed(framed, heading \\ "h2"),
    do: rendered_to_string(boxed(%{framed: framed, heading: heading}))

  test "a framed panel is a rounded-xl bordered card" do
    html = render_boxed(true)
    assert attr_of(html, "section", "id") == "p"
    classes = classes(html, "section")
    for c <- ~w(rounded-xl border bg-card mt-2), do: assert(c in classes)
    assert "px-5" in classes(html, "[data-slot=panel-header]")
    assert "p-5" in classes(html, "[data-slot=panel-body]")
    assert html =~ "<h2"
  end

  test "an open panel has no box and no side padding" do
    html = render_boxed(false, "h3")
    classes = classes(html, "section")
    refute "border" in classes
    refute "rounded-xl" in classes
    refute "bg-card" in classes
    assert attr_of(html, "section", "data-framed") == "false"
    refute "px-5" in classes(html, "[data-slot=panel-header]")
    assert "border-b" in classes(html, "[data-slot=panel-header]")
    assert "border-t" in classes(html, "[data-slot=panel-footer]")
    assert html =~ "<h3"
  end

  test "facts, band and frame parts" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.band title="Today" note="now" />
      <.facts>
        <:row label="Plan">TZS 1</:row><:row label="Total">TZS 2</:row>
      </.facts>
      <.frame>
        <.frame_panel>x</.frame_panel>
      </.frame>
      """)

    assert html =~ "Today"
    assert html =~ ~r/<dt[^>]*>Plan<\/dt>/
    assert "text-end" in classes(html, "dd")
    assert "bg-muted/70" in classes(html, "[data-slot=frame]")
    assert "rounded-md" in classes(html, "[data-slot=frame-panel]")
  end
end
