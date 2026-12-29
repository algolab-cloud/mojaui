defmodule MojaUIDocs.Components.MessageTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Message

  test "the default message has the shadcn classes, data attributes and no role" do
    assigns = %{}
    html = rendered_to_string(~H|<Message.message id="m">x</Message.message>|)
    classes = classes(html, "#m")

    assert attr_of(html, "#m", "data-slot") == "message"
    assert attr_of(html, "#m", "data-align") == "start"
    refute attr_of(html, "#m", "role")

    for class <- ~w(group/message relative flex w-full min-w-0 gap-2 text-sm) do
      assert class in classes, "message lacks #{class}"
    end
  end

  test "align=end flips the row through data-align" do
    assigns = %{}
    html = rendered_to_string(~H|<Message.message id="m" align="end">x</Message.message>|)
    assert attr_of(html, "#m", "data-align") == "end"
    assert "data-[align=end]:flex-row-reverse" in classes(html, "#m")
  end

  test "message_group packs a run of messages" do
    assigns = %{}
    html = rendered_to_string(~H|<Message.message_group id="g">x</Message.message_group>|)
    assert attr_of(html, "#g", "data-slot") == "message-group"

    for class <- ~w(flex min-w-0 flex-col gap-2) do
      assert class in classes(html, "#g"), "message_group lacks #{class}"
    end
  end

  test "message_avatar is a muted round tile that lifts over a footer" do
    assigns = %{}
    html = rendered_to_string(~H|<Message.message_avatar id="a">x</Message.message_avatar>|)
    assert attr_of(html, "#a", "data-slot") == "message-avatar"

    for class <- ~w(flex w-fit min-w-8 shrink-0 items-center justify-center self-end
                    overflow-hidden rounded-full bg-muted
                    group-has-data-[slot=message-footer]/message:-translate-y-8) do
      assert class in classes(html, "#a"), "message_avatar lacks #{class}"
    end
  end

  test "message_content is the bubble column" do
    assigns = %{}
    html = rendered_to_string(~H|<Message.message_content id="c">x</Message.message_content>|)
    assert attr_of(html, "#c", "data-slot") == "message-content"

    for class <- ~w(flex w-full min-w-0 flex-col gap-2.5 wrap-break-word
                    group-data-[align=end]/message:*:data-slot:self-end) do
      assert class in classes(html, "#c"), "message_content lacks #{class}"
    end
  end

  test "message_header and message_footer are small muted rows" do
    assigns = %{}
    html = rendered_to_string(~H|<Message.message_header id="h">x</Message.message_header>|)
    assert attr_of(html, "#h", "data-slot") == "message-header"
    assert "px-3" in classes(html, "#h")
    assert "group-has-data-[variant=ghost]/message:px-0" in classes(html, "#h")

    html = rendered_to_string(~H|<Message.message_footer id="f">x</Message.message_footer>|)
    assert attr_of(html, "#f", "data-slot") == "message-footer"

    for class <- ~w(text-xs font-medium text-muted-foreground
                    group-data-[align=end]/message:justify-end) do
      assert class in classes(html, "#f"), "message_footer lacks #{class}"
    end
  end

  test "it moves at first show only when asked" do
    for on <- [true, false] do
      assigns = %{on: on}

      html =
        rendered_to_string(~H"""
        <MojaUI.Components.Message.message id="x" animate={@on}>A</MojaUI.Components.Message.message>
        """)

      assert html =~ "animate-enter" == on
    end
  end
end
