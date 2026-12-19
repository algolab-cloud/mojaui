defmodule MojaUIDocs.Components.AlertDialogTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.AlertDialog

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_alert(assigns) do
    assigns =
      Map.merge(%{open: false, on_open_change: nil, target: nil, size: "default"}, assigns)

    rendered_to_string(~H"""
    <.alert_dialog
      id="del"
      open={@open}
      on_open_change={@on_open_change}
      target={@target}
      class="me-2"
    >
      <.alert_dialog_trigger for="del" variant="destructive">Delete</.alert_dialog_trigger>
      <.alert_dialog_content for="del" size={@size} class="sm:max-w-md">
        <.alert_dialog_header>
          <.alert_dialog_title for="del">Delete it?</.alert_dialog_title>
          <.alert_dialog_description for="del">This cannot be undone.</.alert_dialog_description>
        </.alert_dialog_header>
        <.alert_dialog_footer>
          <.alert_dialog_cancel for="del"><button type="button">Cancel</button></.alert_dialog_cancel>
          <.alert_dialog_action for="del">
            <button type="button" phx-click="delete">Delete</button>
          </.alert_dialog_action>
        </.alert_dialog_footer>
      </.alert_dialog_content>
    </.alert_dialog>
    """)
  end

  defp ignore_ops(html, selector) do
    html
    |> attr_of(selector, "phx-mounted")
    |> JSON.decode!()
    |> Enum.filter(fn [op, _] -> op == "ignore_attrs" end)
    |> Enum.map(fn [_, args] -> args end)
  end

  describe "ids and parts" do
    test "every part derives its id from the root id" do
      html = render_alert(%{})

      for id <-
            ~w(del del-dialog del-trigger del-trigger-button del-backdrop del-content
               del-title del-description del-cancel del-action) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end

      assert attr_of(html, "ui-alert-dialog", "id") == "del-dialog"
      assert attr_of(html, "ui-alert-dialog-content", "id") == "del-content"
      assert attr_of(html, "ui-alert-dialog-title", "id") == "del-title"
    end

    test "cancel and action are close parts that wrap the caller's button" do
      html = render_alert(%{})

      assert attr_of(html, "ui-alert-dialog-close#del-cancel", "value") == "cancel"
      assert attr_of(html, "ui-alert-dialog-close#del-action", "value") == "confirm"
      assert attr_of(html, "#del-action > button", "phx-click") == "delete"
      assert attr_of(html, "#del-cancel > button", "type") == "button"
    end

    test "focus starts on the cancel button" do
      html = render_alert(%{})
      assert attr_of(html, "ui-alert-dialog-content", "initial-focus") == "#del-cancel > button"
    end

    test "there is no close button in the corner" do
      html = render_alert(%{})
      refute html =~ "del-close-x"
      refute html =~ ~s(class="sr-only")
    end
  end

  describe "server state" do
    test "data-moja-open follows open, on the plain wrapper" do
      assert attr_of(render_alert(%{open: false}), "div#del", "data-moja-open") == "false"
      open = render_alert(%{open: true})
      assert attr_of(open, "div#del", "data-moja-open") == "true"
      assert attr_of(open, "div#del", "data-moja-root") == "attrs"
      assert attr_of(open, "div#del", "phx-update") == nil
      assert attr_of(open, "ui-alert-dialog", "data-moja-open") == nil
      assert attr_of(open, "ui-alert-dialog", "data-moja-el") == ""
    end

    test "on_open_change becomes a push on the wrapper, with the target" do
      html = render_alert(%{on_open_change: "open-change", target: "#panel"})

      assert html |> attr_of("div#del", "data-moja-on-open-change") |> JSON.decode!() ==
               [["push", %{"event" => "open-change", "target" => "#panel"}]]
    end

    test "the root's class is merged onto the wrapper" do
      assert classes(render_alert(%{}), "div#del") == ~w(contents me-2)
    end
  end

  describe "the attrs strategy" do
    test "every UI SDK part and the trigger's button carry the ignore list" do
      html = render_alert(%{})

      for selector <-
            ~w(ui-alert-dialog ui-alert-dialog-trigger #del-trigger-button
               ui-alert-dialog-backdrop ui-alert-dialog-content ui-alert-dialog-title
               ui-alert-dialog-description) do
        assert [%{"attrs" => @ignored} | _] = ignore_ops(html, selector), selector
      end
    end

    test "cancel and action also protect the caller's button inside them" do
      html = render_alert(%{})

      for selector <- ~w(#del-cancel #del-action) do
        assert ignore_ops(html, selector) == [
                 %{"attrs" => @ignored},
                 %{"attrs" => @ignored, "to" => %{"inner" => ":scope > button, :scope > a"}}
               ]
      end
    end

    test "content and backdrop are hidden until UI SDK upgrades them" do
      html = render_alert(%{open: true})
      assert attr_of(html, "ui-alert-dialog-content", "hidden") == ""
      assert attr_of(html, "ui-alert-dialog-backdrop", "hidden") == ""
    end
  end

  describe "classes" do
    test "content: shadcn's box, logical centring, the caller's class" do
      content = classes(render_alert(%{}), "ui-alert-dialog-content")

      for c <-
            ~w(group/alert-dialog-content fixed top-1/2 start-1/2 -translate-x-1/2
               rtl:translate-x-1/2 -translate-y-1/2 grid gap-4 rounded-lg border bg-background
               p-6 shadow-lg data-[size=default]:sm:max-w-lg data-[size=sm]:max-w-xs sm:max-w-md) do
        assert c in content, "missing #{c}"
      end

      refute "outline-none" in content
      refute Enum.any?(content, &String.starts_with?(&1, "left-"))
    end

    test "size sets data-size on the content" do
      assert attr_of(render_alert(%{}), "ui-alert-dialog-content", "data-size") == "default"
      assert attr_of(render_alert(%{size: "sm"}), "ui-alert-dialog-content", "data-size") == "sm"
    end

    test "overlay, header, footer, title and description" do
      html = render_alert(%{})

      assert ~w(fixed inset-0 z-50 bg-black/50) -- classes(html, "ui-alert-dialog-backdrop") == []

      header = classes(html, "#del-content > div:first-child")

      assert ~w(grid place-items-center gap-1.5 text-center
                sm:group-data-[size=default]/alert-dialog-content:text-start) -- header == []

      footer = classes(html, "#del-content > div:last-child")
      assert ~w(flex flex-col-reverse gap-2 sm:flex-row sm:justify-end) -- footer == []

      assert ~w(text-lg font-semibold) -- classes(html, "ui-alert-dialog-title") == []

      assert ~w(text-sm text-muted-foreground) --
               classes(html, "ui-alert-dialog-description") == []
    end

    test "the trigger is a button with the button's variant classes" do
      trigger = classes(render_alert(%{}), "#del-trigger-button")
      assert "h-9" in trigger
      assert "rounded-md" in trigger
      assert "bg-destructive" in trigger
    end

    test "an icon-only trigger needs a label" do
      assigns = %{}

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <.alert_dialog_trigger for="x" size="icon">x</.alert_dialog_trigger>
        """)
      end
    end
  end

  describe "text" do
    test "the pending announcement in English and Kiswahili" do
      with_locale("en", fn ->
        assert attr_of(render_alert(%{}), "ui-alert-dialog", "pending-announcement") == "Loading"
      end)

      with_locale("sw", fn ->
        assert attr_of(render_alert(%{}), "ui-alert-dialog", "pending-announcement") ==
                 "Inapakia"
      end)
    end

    test "the basic example in both languages" do
      for {locale, text} <- [
            {"en", "Are you absolutely sure?"},
            {"sw", "Una uhakika kabisa?"}
          ] do
        with_locale(locale, fn ->
          html = render_component(MojaUI.Examples.AlertDialog.Basic, id: "example")
          assert html =~ text
        end)
      end
    end
  end

  describe "the live action example" do
    test "the action is enabled once the name matches, and deletes on the server" do
      {:ok, view, _html} = live(build_conn(), "/examples/alert_dialog/live_action?locale=en")

      assert view |> render() |> attr_of("#alert-live-delete", "disabled") == ""

      view
      |> element("#alert-live-form")
      |> render_change(%{"confirm" => %{"name" => "garden"}})

      assert view |> render() |> attr_of("#alert-live-delete", "disabled") == nil

      html = view |> element("#alert-live-delete") |> render_click()
      assert html =~ "Deleted on the server: 1"
    end

    test "a person's close reaches the server" do
      {:ok, view, _html} = live(build_conn(), "/examples/alert_dialog/live_action?locale=en")
      target = with_target(view, "#example")

      html = render_hook(target, "open-change", %{"id" => "alert-live", "open" => true})
      assert attr_of(html, "div#alert-live", "data-moja-open") == "true"

      html = render_hook(target, "open-change", %{"id" => "alert-live", "open" => false})
      assert attr_of(html, "div#alert-live", "data-moja-open") == "false"
      assert html =~ "The server sees the dialog closed."
    end
  end
end
