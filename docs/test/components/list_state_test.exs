defmodule MojaUIDocs.Components.ListStateTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.ListState

  import MojaUI.Components.ListState

  defp text(html), do: html |> LazyHTML.from_fragment() |> LazyHTML.text()

  test "list_empty shows the icon, the title, the description and the action" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.list_empty id="e" class="p-4" title="No calls" description="They show up here.">
        <:action><button id="go">Go</button></:action>
      </.list_empty>
      """)

    assert "p-4" in classes(html, "#e")
    refute "p-6" in classes(html, "#e")
    assert attr_of(html, "#e svg", "aria-hidden") == "true"
    assert text(html) =~ "No calls"
    assert text(html) =~ "They show up here."
    assert attr_of(html, "#e [data-slot=empty-content] button", "id") == "go"
  end

  test "list_empty leaves out the description and the action when there are none" do
    assigns = %{}
    html = rendered_to_string(~H"<.list_empty />")
    refute html =~ "empty-description"
    refute html =~ "empty-content"
  end

  test "list_error is an alert, and its button sends on_retry to the target" do
    assigns = %{}
    html = rendered_to_string(~H|<.list_error id="x" on_retry="reload" target="#list" />|)
    assert attr_of(html, "#x", "role") == "alert"
    assert attr_of(html, "#x button", "phx-click") == "reload"
    assert attr_of(html, "#x button", "phx-target") == "#list"

    html = rendered_to_string(~H|<.list_error message="Gone" />|)
    refute html =~ "<button"
    assert text(html) =~ "Gone"
  end

  test "list_skeleton has the rows and the lines asked for, and is a status" do
    assigns = %{}
    html = rendered_to_string(~H|<.list_skeleton id="s" rows={3} cols={2} />|)
    assert attr_of(html, "#s", "role") == "status"
    assert html |> String.split(~s(data-slot="list-skeleton-row")) |> length() == 4
    assert html |> String.split(~s(data-slot="skeleton")) |> length() == 7
  end

  test "the default texts in English and in Kiswahili" do
    render = fn ->
      assigns = %{}

      text(
        rendered_to_string(~H"""
        <div><.list_empty /><.list_error on_retry="r" /><.list_skeleton /></div>
        """)
      )
    end

    en = with_locale("en", render)
    assert en =~ "Nothing here yet"
    assert en =~ "Could not load. Check the connection and try again."
    assert en =~ "Try again"
    assert en =~ "Loading"

    sw = with_locale("sw", render)
    assert sw =~ "Hakuna kitu hapa bado"
    assert sw =~ "Imeshindwa kupakia. Angalia mtandao kisha ujaribu tena."
    assert sw =~ "Jaribu tena"
    assert sw =~ "Inapakia"
  end

  test "a small empty list takes less room" do
    assigns = %{}
    small = classes(rendered_to_string(~H|<ListState.list_empty id="e" size="sm" />|), "#e")
    assert "p-4" in small
    refute "md:p-10" in small
    assert "md:p-10" in classes(rendered_to_string(~H|<ListState.list_empty id="e" />|), "#e")
  end
end
