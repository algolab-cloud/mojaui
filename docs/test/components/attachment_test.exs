defmodule MojaUIDocs.Components.AttachmentTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Attachment

  test "the root carries state, size and orientation and the classes of its variants" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Attachment.attachment id="a" class="mt-2">x</Attachment.attachment>
      """)

    assert attr_of(html, "#a", "data-slot") == "attachment"
    assert attr_of(html, "#a", "data-state") == "done"
    assert attr_of(html, "#a", "data-size") == "default"
    assert attr_of(html, "#a", "data-orientation") == "horizontal"
    assert attr_of(html, "#a", "aria-busy") == nil

    for class <- ~w(group/attachment relative flex w-fit max-w-full shrink-0 flex-wrap
                    rounded-xl border bg-card text-card-foreground gap-2 text-sm min-w-40
                    items-center mt-2 data-[state=idle]:border-dashed) do
      assert class in classes(html, "#a"), "attachment lacks #{class}"
    end

    html =
      rendered_to_string(~H"""
      <Attachment.attachment id="b" size="xs" orientation="vertical" state="error">
        x
      </Attachment.attachment>
      """)

    for class <- ~w(rounded-lg gap-1.5 w-24 flex-col) do
      assert class in classes(html, "#b"), "attachment lacks #{class}"
    end

    refute "rounded-xl" in classes(html, "#b")
    assert attr_of(html, "#b", "data-state") == "error"
  end

  test "uploading and processing are busy" do
    assigns = %{}

    for state <- ~w(uploading processing) do
      assigns = %{state: state}

      html =
        rendered_to_string(
          ~H|<Attachment.attachment id="a" state={@state}>x</Attachment.attachment>|
        )

      assert attr_of(html, "#a", "aria-busy") == "true"
    end

    html =
      rendered_to_string(~H|<Attachment.attachment id="a" state="idle">x</Attachment.attachment>|)

    assert attr_of(html, "#a", "aria-busy") == nil
  end

  test "an unknown state, size or orientation raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/state="sleeping"/, fn ->
      rendered_to_string(~H|<Attachment.attachment state="sleeping">x</Attachment.attachment>|)
    end

    assert_raise ArgumentError, ~r/invalid value "huge"/, fn ->
      rendered_to_string(~H|<Attachment.attachment size="huge">x</Attachment.attachment>|)
    end

    assert_raise ArgumentError, ~r/invalid value "diagonal"/, fn ->
      rendered_to_string(
        ~H|<Attachment.attachment orientation="diagonal">x</Attachment.attachment>|
      )
    end
  end

  test "the parts carry their slots and classes" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Attachment.attachment_media id="m" variant="image">x</Attachment.attachment_media>
      <Attachment.attachment_content id="c">x</Attachment.attachment_content>
      <Attachment.attachment_title id="t">x</Attachment.attachment_title>
      <Attachment.attachment_description id="d">x</Attachment.attachment_description>
      <Attachment.attachment_actions id="s">x</Attachment.attachment_actions>
      <Attachment.attachment_group id="g">x</Attachment.attachment_group>
      """)

    assert attr_of(html, "#m", "data-slot") == "attachment-media"
    assert attr_of(html, "#m", "data-variant") == "image"
    assert "bg-muted" in classes(html, "#m")
    assert "opacity-60" in classes(html, "#m")
    assert attr_of(html, "#c", "data-slot") == "attachment-content"
    assert attr_of(html, "#t", "data-slot") == "attachment-title"
    assert "truncate" in classes(html, "#t")
    # The media pulses, never the title: faded text fails the contrast rule.
    assert "group-data-[state=uploading]/attachment:animate-pulse" in classes(html, "#m")
    assert "motion-reduce:animate-none" in classes(html, "#m")
    refute Enum.any?(classes(html, "#t"), &(&1 =~ "animate-pulse"))
    assert attr_of(html, "#d", "data-slot") == "attachment-description"
    assert "text-muted-foreground" in classes(html, "#d")
    assert attr_of(html, "#s", "data-slot") == "attachment-actions"
    assert "z-20" in classes(html, "#s")
    assert attr_of(html, "#g", "data-slot") == "attachment-group"
    assert "overflow-x-auto" in classes(html, "#g")
    assert attr_of(html, "#g", "tabindex") == "0"
    refute html =~ "ring-ring/50"
    refute html =~ "rounded-none"
  end

  test "an action is a ghost icon-xs button and needs a label" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Attachment.attachment_action id="x" label="Remove" phx-click="remove" disabled>
        x
      </Attachment.attachment_action>
      """)

    assert attr_of(html, "#x", "data-slot") == "button"
    assert attr_of(html, "#x", "aria-label") == "Remove"
    assert attr_of(html, "#x", "phx-click") == "remove"
    assert "size-6" in classes(html, "#x")
    assert "hover:bg-accent" in classes(html, "#x")

    assert_raise ArgumentError, ~r/needs a `label`/, fn ->
      rendered_to_string(~H|<Attachment.attachment_action>x</Attachment.attachment_action>|)
    end
  end

  test "the trigger covers the attachment, as a button or a link, and needs a label" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Attachment.attachment_trigger id="b" label="Open report" />|)

    assert attr_of(html, "button#b", "type") == "button"
    assert attr_of(html, "button#b", "aria-label") == "Open report"
    assert attr_of(html, "button#b", "data-slot") == "attachment-trigger"

    for class <- ~w(absolute inset-0 z-10) do
      assert class in classes(html, "#b"), "trigger lacks #{class}"
    end

    refute "outline-none" in classes(html, "#b")

    html =
      rendered_to_string(
        ~H|<Attachment.attachment_trigger id="l" label="Download" href="/f.pdf" download />|
      )

    assert attr_of(html, "a#l", "href") == "/f.pdf"
    assert attr_of(html, "a#l", "aria-label") == "Download"

    assert_raise ArgumentError, ~r/needs a `label`/, fn ->
      rendered_to_string(~H|<Attachment.attachment_trigger label="" />|)
    end
  end

  alias MojaUI.Examples.Attachment.States

  test "the states example reads in English" do
    with_locale("en", fn ->
      html = render_component(States, id: "example")
      assert html =~ "This kind of file is not allowed"
      assert html =~ ~s(aria-label="Open contract.pdf")
    end)
  end

  test "the states example reads in Kiswahili" do
    with_locale("sw", fn ->
      html = render_component(States, id: "example")
      assert html =~ "Aina hii ya faili hairuhusiwi"
      assert html =~ ~s(aria-label="Fungua contract.pdf")
      refute html =~ "This kind of file"
    end)
  end
end
