defmodule MojaUIDocs.Components.DialogTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.Dialog

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_dialog(assigns) do
    assigns = Map.merge(%{open: false, on_open_change: nil, target: nil}, assigns)

    rendered_to_string(~H"""
    <.dialog id="edit" open={@open} on_open_change={@on_open_change} target={@target} class="me-2">
      <.dialog_trigger for="edit" variant="outline">Edit profile</.dialog_trigger>
      <.dialog_content for="edit" class="sm:max-w-md">
        <.dialog_header>
          <.dialog_title for="edit">Edit profile</.dialog_title>
          <.dialog_description for="edit">Save when you are done.</.dialog_description>
        </.dialog_header>
        <p>Body</p>
        <.dialog_footer>
          <.dialog_close for="edit"><button type="button">Cancel</button></.dialog_close>
        </.dialog_footer>
      </.dialog_content>
    </.dialog>
    """)
  end

  # The `ignore_attrs` command a part's `phx-mounted` carries, decoded.
  defp ignore_ops(html, selector) do
    html
    |> attr_of(selector, "phx-mounted")
    |> JSON.decode!()
    |> Enum.filter(fn [op, _] -> op == "ignore_attrs" end)
    |> Enum.map(fn [_, args] -> args end)
  end

  describe "ids" do
    test "every part derives its id from the root id" do
      html = render_dialog(%{})

      for id <-
            ~w(edit edit-dialog edit-trigger edit-trigger-button edit-backdrop edit-content
               edit-title edit-description edit-close edit-close-x edit-close-x-button) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end

      assert attr_of(html, "ui-dialog", "id") == "edit-dialog"
      assert attr_of(html, "ui-dialog-trigger > button", "id") == "edit-trigger-button"
      assert attr_of(html, "ui-dialog-content", "id") == "edit-content"
      assert attr_of(html, "ui-dialog-title", "id") == "edit-title"
      assert attr_of(html, "ui-dialog-description", "id") == "edit-description"
    end

    test "a second close part takes its own id" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dialog_close for="edit" id="edit-accept"><button>Accept</button></.dialog_close>
        """)

      assert attr_of(html, "ui-dialog-close", "id") == "edit-accept"
    end
  end

  describe "server state" do
    test "data-moja-open follows open, on the plain wrapper" do
      closed = render_dialog(%{open: false})
      open = render_dialog(%{open: true})

      assert attr_of(closed, "div#edit", "data-moja-open") == "false"
      assert attr_of(open, "div#edit", "data-moja-open") == "true"
      assert attr_of(open, "div#edit", "data-moja-root") == "attrs"
      # Never on the UI SDK element, whose data-* the patch leaves alone.
      assert attr_of(open, "ui-dialog", "data-moja-open") == nil
      # The wrapper is not ignored: the server keeps patching the content.
      assert attr_of(open, "div#edit", "phx-update") == nil
      assert attr_of(open, "ui-dialog", "data-moja-el") == ""
    end

    test "on_open_change becomes a push on the wrapper, with the target" do
      html = render_dialog(%{on_open_change: "open-change", target: "#panel"})

      assert html |> attr_of("div#edit", "data-moja-on-open-change") |> JSON.decode!() ==
               [["push", %{"event" => "open-change", "target" => "#panel"}]]

      assert attr_of(render_dialog(%{}), "div#edit", "data-moja-on-open-change") == nil
    end

    test "the root's class is merged onto the wrapper" do
      assert classes(render_dialog(%{}), "div#edit") == ~w(contents me-2)
    end
  end

  describe "the attrs strategy" do
    test "every UI SDK part and the buttons they bind carry the ignore list" do
      html = render_dialog(%{})

      for selector <-
            ~w(ui-dialog ui-dialog-trigger #edit-trigger-button ui-dialog-backdrop
               ui-dialog-content ui-dialog-title ui-dialog-description #edit-close-x
               #edit-close-x-button) do
        assert [%{"attrs" => attrs} | _] = ignore_ops(html, selector), selector
        assert attrs == @ignored, selector
        assert "style" in attrs
      end
    end

    test "a close part also protects the caller's button inside it" do
      html = render_dialog(%{})

      assert ignore_ops(html, "#edit-close") == [
               %{"attrs" => @ignored},
               %{"attrs" => @ignored, "to" => %{"inner" => ":scope > button, :scope > a"}}
             ]
    end

    test "content and backdrop are hidden until UI SDK upgrades them" do
      html = render_dialog(%{open: true})
      assert attr_of(html, "ui-dialog-content", "hidden") == ""
      assert attr_of(html, "ui-dialog-backdrop", "hidden") == ""
    end
  end

  describe "classes" do
    test "content: shadcn's box, logical centring, the caller's class wins" do
      content = classes(render_dialog(%{}), "ui-dialog-content")

      for c <-
            ~w(fixed top-1/2 start-1/2 -translate-x-1/2 rtl:translate-x-1/2 -translate-y-1/2
               grid gap-4 rounded-lg border bg-background p-6 shadow-lg sm:max-w-md) do
        assert c in content, "missing #{c}"
      end

      # cn/1: sm:max-w-md replaces the default sm:max-w-lg
      refute "sm:max-w-lg" in content
      refute "outline-none" in content
      refute Enum.any?(content, &String.starts_with?(&1, "left-"))
    end

    test "the default content width is sm:max-w-lg" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dialog_content for="x">
          <.dialog_title for="x">T</.dialog_title>
        </.dialog_content>
        """)

      assert "sm:max-w-lg" in classes(html, "ui-dialog-content")
      assert "rounded-lg" in classes(html, "ui-dialog-content")
    end

    test "overlay, close button, header, footer, title and description" do
      html = render_dialog(%{})

      assert ~w(fixed inset-0 z-50 bg-black/50) -- classes(html, "ui-dialog-backdrop") == []

      close = classes(html, "#edit-close-x-button")
      assert ~w(absolute top-4 end-4 rounded-xs opacity-70) -- close == []
      refute Enum.any?(close, &String.contains?(&1, "ring"))

      assert ~w(flex flex-col gap-2 text-center sm:text-start) --
               classes(html, "#edit-dialog > ui-dialog-content > div:first-child") == []

      assert ~w(text-lg leading-none font-semibold) -- classes(html, "ui-dialog-title") == []
      assert ~w(text-sm text-muted-foreground) -- classes(html, "ui-dialog-description") == []
      assert html =~ ~s(class="flex flex-col-reverse gap-2 sm:flex-row sm:justify-end")
    end

    test "the trigger is a button with the button's variant classes" do
      html = render_dialog(%{})
      trigger = classes(html, "#edit-trigger-button")

      assert attr_of(html, "#edit-trigger-button", "type") == "button"
      assert "h-9" in trigger
      assert "rounded-md" in trigger
      assert "border" in trigger
      assert "bg-background" in trigger
    end

    test "an icon-only trigger needs a label" do
      assigns = %{}

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <.dialog_trigger for="x" size="icon">+</.dialog_trigger>
        """)
      end

      html =
        rendered_to_string(~H"""
        <.dialog_trigger for="x" size="icon" label="Add">+</.dialog_trigger>
        """)

      assert attr_of(html, "#x-trigger-button", "aria-label") == "Add"
    end

    test "show_close={false} drops the corner button" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.dialog_content for="x" show_close={false}>
          <.dialog_title for="x">T</.dialog_title>
        </.dialog_content>
        """)

      assert attr_of(html, "#x-close-x", "id") == nil
    end
  end

  describe "text" do
    test "the close button and the pending announcement in English" do
      with_locale("en", fn ->
        html = render_dialog(%{})
        assert html =~ ~s(<span class="sr-only">Close</span>)
        assert attr_of(html, "ui-dialog", "pending-announcement") == "Loading"
        # the x icon is decorative
        assert attr_of(html, "#edit-close-x-button svg", "aria-hidden") == "true"
      end)
    end

    test "the close button and the pending announcement in Kiswahili" do
      with_locale("sw", fn ->
        html = render_dialog(%{})
        assert html =~ ~s(<span class="sr-only">Funga</span>)
        assert attr_of(html, "ui-dialog", "pending-announcement") == "Inapakia"
      end)
    end

    test "close_label replaces the default" do
      with_locale("en", fn ->
        assigns = %{}

        html =
          rendered_to_string(~H"""
          <.dialog_content for="x" close_label="Dismiss">
            <.dialog_title for="x">T</.dialog_title>
          </.dialog_content>
          """)

        assert html =~ ~s(<span class="sr-only">Dismiss</span>)
      end)
    end

    test "the form example in both languages" do
      for {locale, text} <- [{"en", "Invite a member"}, {"sw", "Alika mwanachama"}] do
        with_locale(locale, fn ->
          html =
            render_component(MojaUI.Examples.Dialog.Form, id: "example")

          assert html =~ text
        end)
      end
    end
  end

  describe "the form example (a live component)" do
    test "validates as the person types and closes on a valid submit" do
      {:ok, view, _html} =
        live(build_conn(), "/examples/dialog/form?locale=en")

      html =
        view
        |> element("#dialog-form-form")
        |> render_change(%{"profile" => %{"name" => "a", "email" => ""}})

      assert html =~ "Name must be at least 2 characters."
      assert attr_of(html, "#dialog-form-name", "aria-invalid") == "true"

      html =
        view
        |> element("#dialog-form-form")
        |> render_submit(%{"profile" => %{"name" => "Neema", "email" => "neema@example.com"}})

      refute html =~ "Name must be at least 2 characters."
      assert html =~ "Invited Neema."
      assert attr_of(html, "div#dialog-form", "data-moja-open") == "false"
    end

    test "a person's open or close reaches the server" do
      {:ok, view, _html} =
        live(build_conn(), "/examples/dialog/form?locale=en")

      html =
        render_hook(view_component(view), "open-change", %{"id" => "dialog-form", "open" => true})

      assert attr_of(html, "div#dialog-form", "data-moja-open") == "true"

      html =
        render_hook(view_component(view), "open-change", %{"id" => "dialog-form", "open" => false})

      assert attr_of(html, "div#dialog-form", "data-moja-open") == "false"
      assert html =~ "The server sees the dialog closed."
    end
  end

  defp view_component(view), do: with_target(view, "#example")
end
