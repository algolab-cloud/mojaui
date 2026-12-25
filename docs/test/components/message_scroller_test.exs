defmodule MojaUIDocs.Components.MessageScrollerTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.MessageScroller

  test "the root wires the colocated hook and the scroll knobs" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<MessageScroller.message_scroller id="s">x</MessageScroller.message_scroller>|
      )

    classes = classes(html, "#s")

    assert attr_of(html, "#s", "phx-hook") ==
             "MojaUI.Components.MessageScroller.MessageScroller"

    assert attr_of(html, "#s", "data-slot") == "message-scroller"
    assert attr_of(html, "#s", "data-auto-scroll") == "true"
    assert attr_of(html, "#s", "data-threshold") == "40"
    refute html =~ "data-anchor-turns"

    for class <- ~w(group/message-scroller relative flex size-full min-h-0 flex-col
                    overflow-hidden) do
      assert class in classes, "scroller lacks #{class}"
    end

    assigns = %{}

    html =
      rendered_to_string(
        ~H|<MessageScroller.message_scroller id="s2" auto_scroll={false} threshold={80} anchor_turns>
  x
</MessageScroller.message_scroller>|
      )

    assert attr_of(html, "#s2", "data-auto-scroll") == "false"
    assert attr_of(html, "#s2", "data-threshold") == "80"
    assert attr_of(html, "#s2", "data-anchor-turns") == "true"
  end

  test "the viewport is hidden until the hook positions it" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<MessageScroller.message_scroller_viewport id="v">x</MessageScroller.message_scroller_viewport>|
      )

    classes = classes(html, "#v")

    assert attr_of(html, "#v", "data-slot") == "message-scroller-viewport"
    assert attr_of(html, "#v", "data-pending-scroll") == ""

    for class <- ~w(size-full min-h-0 min-w-0 scrollbar-thin scrollbar-gutter-stable
                    overflow-y-auto overscroll-contain contain-content
                    data-autoscrolling:scrollbar-none data-pending-scroll:invisible) do
      assert class in classes, "viewport lacks #{class}"
    end
  end

  test "the content is a polite live log" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<MessageScroller.message_scroller_content id="c">x</MessageScroller.message_scroller_content>|
      )

    assert attr_of(html, "#c", "data-slot") == "message-scroller-content"
    assert attr_of(html, "#c", "role") == "log"
    assert attr_of(html, "#c", "aria-live") == "polite"
    assert attr_of(html, "#c", "aria-relevant") == "additions text"

    for class <- ~w(flex h-max min-h-full flex-col gap-8) do
      assert class in classes(html, "#c"), "content lacks #{class}"
    end
  end

  test "the log is quiet with announce={false}" do
    assigns = %{}

    html =
      rendered_to_string(~H|<MessageScroller.message_scroller_content id="c" announce={false}>
  x
</MessageScroller.message_scroller_content>|)

    assert attr_of(html, "#c", "role") == "log"
    assert attr_of(html, "#c", "aria-live") == "off"
  end

  test "items reserve offscreen space and can anchor the view" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<MessageScroller.message_scroller_item id="i">x</MessageScroller.message_scroller_item>|
      )

    refute attr_of(html, "#i", "data-scroll-anchor")

    for class <- ~w(min-w-0 shrink-0
                    [contain-intrinsic-size:auto_10rem] [content-visibility:auto]) do
      assert class in classes(html, "#i"), "item lacks #{class}"
    end

    html =
      rendered_to_string(~H|<MessageScroller.message_scroller_item id="i2" scroll_anchor={true}>
  x
</MessageScroller.message_scroller_item>|)

    assert attr_of(html, "#i2", "data-scroll-anchor") == "true"
  end

  test "the jump button rides the button component with translated labels" do
    assigns = %{}

    html =
      with_locale("en", fn ->
        rendered_to_string(~H|<MessageScroller.message_scroller_button id="b" />|)
      end)

    assert attr_of(html, "#b", "data-scroller-button") == ""
    assert attr_of(html, "#b", "data-direction") == "end"
    assert attr_of(html, "#b", "data-active") == "false"
    assert attr_of(html, "#b", "aria-label") == "Scroll to end"
    assert attr_of(html, "#b", "type") == "button"

    for class <- ~w(absolute inset-s-1/2 -translate-x-1/2 rtl:translate-x-1/2
                    data-[direction=end]:bottom-4
                    data-[direction=start]:top-4
                    data-[active=false]:opacity-0
                    data-[active=true]:opacity-100
                    motion-reduce:transition-none) do
      assert class in classes(html, "#b"), "button lacks #{class}"
    end

    html =
      with_locale("en", fn ->
        rendered_to_string(
          ~H|<MessageScroller.message_scroller_button id="b2" direction="start" />|
        )
      end)

    assert attr_of(html, "#b2", "data-direction") == "start"
    assert attr_of(html, "#b2", "aria-label") == "Scroll to start"
    assert "data-[direction=start]:data-[active=false]:-translate-y-full" in classes(html, "#b2")

    html =
      with_locale("sw", fn ->
        rendered_to_string(~H|<MessageScroller.message_scroller_button id="b3" />|)
      end)

    assert attr_of(html, "#b3", "aria-label") == "Sogeza mwishoni"
  end
end
