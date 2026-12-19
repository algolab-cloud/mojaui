defmodule MojaUIDocs.Components.SonnerTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Sonner

  defp render_toaster(opts \\ []) do
    assigns = %{opts: opts}

    rendered_to_string(~H"""
    <Sonner.toaster id="toaster" {@opts} />
    """)
  end

  # LazyHTML does not look inside <template>; read the toast template's
  # contents as their own fragment.
  defp toast_template(html) do
    [_, inner] = Regex.run(~r{<template data-part="toast">(.*?)</template>}s, html)
    inner
  end

  describe "the region" do
    test "is a named polite live region with the colocated hook" do
      html = with_locale("en", fn -> render_toaster() end)

      assert attr_of(html, "#toaster", "role") == "region"
      assert attr_of(html, "#toaster", "aria-live") == "polite"
      assert attr_of(html, "#toaster", "aria-label") == "Notifications"
      assert attr_of(html, "#toaster", "data-slot") == "toaster"
      # Colocated: the name starts with a dot, and the module prefix is added.
      assert attr_of(html, "#toaster", "phx-hook") == "MojaUI.Components.Sonner.Sonner"
      refute html =~ ~s(phx-hook="Sonner")
    end

    test "Kiswahili names the region and the close button" do
      html = with_locale("sw", fn -> render_toaster() end)

      assert attr_of(html, "#toaster", "aria-label") == "Arifa"
      assert attr_of(toast_template(html), "[data-slot=toast-close]", "aria-label") == "Funga"
    end

    test "English close button" do
      html = with_locale("en", fn -> render_toaster() end)
      assert attr_of(toast_template(html), "[data-slot=toast-close]", "aria-label") == "Close"
    end

    test "label overrides the name" do
      html = with_locale("en", fn -> render_toaster(label: "Alerts") end)
      assert attr_of(html, "#toaster", "aria-label") == "Alerts"
    end

    test "bottom-end by default, 356 px wide, logical position classes" do
      html = render_toaster()
      region = classes(html, "#toaster")

      assert attr_of(html, "#toaster", "data-position") == "bottom-end"
      assert "w-[356px]" in region
      assert "fixed" in region
      assert "end-4" in region
      assert "bottom-4" in region
      refute Enum.any?(region, &String.starts_with?(&1, "right-"))
    end

    test "every position renders, top ones stack from the top" do
      for position <- ~w(top-start top-center top-end bottom-start bottom-center bottom-end) do
        html = render_toaster(position: position)
        assert attr_of(html, "#toaster", "data-position") == position
        [y, _] = String.split(position, "-")
        assert attr_of(html, "#toaster", "data-y") == y
      end

      assert "start-4" in classes(render_toaster(position: "top-start"), "#toaster")
      assert "flex-col-reverse" in classes(render_toaster(position: "top-end"), "#toaster-list")
      refute "flex-col-reverse" in classes(render_toaster(), "#toaster-list")
    end

    test "the list is left to the hook and spaced 14 px" do
      html = render_toaster()
      assert attr_of(html, "#toaster-list", "phx-update") == "ignore"
      assert "gap-[14px]" in classes(html, "#toaster-list")
    end

    test "duration and visible reach the hook" do
      html = render_toaster(duration: 2500, visible: 5)
      assert attr_of(html, "#toaster", "data-duration") == "2500"
      assert attr_of(html, "#toaster", "data-visible") == "5"

      html = render_toaster()
      assert attr_of(html, "#toaster", "data-duration") == "4000"
      assert attr_of(html, "#toaster", "data-visible") == "3"
    end

    test "the caller's class and attributes are kept" do
      html = render_toaster(class: "z-[60]", "data-testid": "t")
      assert "z-[60]" in classes(html, "#toaster")
      assert attr_of(html, "#toaster", "data-testid") == "t"
    end

    test "an unknown position is refused at compile time by values:" do
      assert {:position, :string, _} = position_attr()
    end
  end

  describe "the toast template" do
    test "has shadcn's sonner card classes" do
      toast = classes(toast_template(render_toaster()), "[data-slot=toast]")

      for class <- ~w(rounded-lg border bg-popover text-popover-foreground shadow-lg p-4 w-full) do
        assert class in toast, "missing #{class}"
      end

      assert "motion-reduce:transition-none" in toast
      refute Enum.any?(toast, &(&1 =~ "ring-ring/50"))
    end

    test "has a Lucide icon per variant and an x on the close button" do
      html = render_toaster()
      toast = toast_template(html)

      for variant <- ~w(success info warning error loading) do
        assert html =~ ~s(data-icon="#{variant}")
      end

      assert "size-6" in classes(toast, "[data-slot=toast-close]")
      assert "rounded-md" in classes(toast, "[data-slot=toast-close]")
      # The action button borrows the button's xs size.
      assert "h-6" in classes(toast, "[data-slot=toast-action]")
    end
  end

  describe "the flash" do
    test "info, success, warning and error are rendered for the hook, hidden" do
      flash = %{
        "info" => "Profile updated",
        "success" => "Sent",
        "warning" => "Low balance",
        "error" => "Payment failed",
        "other" => "ignored"
      }

      html = render_toaster(flash: flash)

      assert attr_of(html, "#toaster-flash", "hidden") == ""
      assert attr_of(html, "[data-flash=info]", "data-variant") == "info"
      assert attr_of(html, "[data-flash=error]", "data-variant") == "error"
      assert html =~ "Profile updated"
      assert html =~ "Payment failed"
      assert html =~ "Low balance"
      refute html =~ "ignored"
      assert attr_of(html, "#toaster", "data-flash-sig")
    end

    test "no flash, no entries and no signature" do
      html = render_toaster()
      refute html =~ "data-flash="
      assert attr_of(html, "#toaster", "data-flash-sig") == nil
    end

    test "the signature changes with the flash" do
      a = attr_of(render_toaster(flash: %{"info" => "A"}), "#toaster", "data-flash-sig")
      b = attr_of(render_toaster(flash: %{"info" => "B"}), "#toaster", "data-flash-sig")
      assert a != b
    end
  end

  describe "the examples" do
    test "titles are English and Kiswahili" do
      with_locale("en", fn ->
        assert MojaUI.Examples.Sonner.Flash.title() == "From the flash"
        assert MojaUI.Examples.Sonner.PromiseLike.title() == "Loading, then done"
      end)

      with_locale("sw", fn ->
        assert MojaUI.Examples.Sonner.Flash.title() == "Kutoka kwenye flash"
        assert MojaUI.Examples.Sonner.Action.title() == "Pamoja na kitendo"
      end)
    end

    test "the example page renders one toaster and the example" do
      html =
        with_locale("sw", fn ->
          render_component(MojaUI.Examples.Sonner.Variants, id: "example")
        end)

      assert html =~ "Onyo"
      assert attr_of(html, "#sonner-variant-error", "phx-value-variant") == "error"
    end
  end

  describe "the event a button sends" do
    import Phoenix.ConnTest, only: [build_conn: 0, get: 2]
    @endpoint MojaUIDocsWeb.Endpoint

    test "variants pushes moja:toast with MojaUI.Toast's payload" do
      {:ok, view, _html} = live(build_conn(), "/examples/sonner/variants?locale=en")

      view |> element("#sonner-variant-success") |> render_click()

      assert_push_event(view, "moja:toast", %{title: "Event has been created", variant: "success"})
    end

    test "push_event sends the raw payload with a duration" do
      {:ok, view, _html} = live(build_conn(), "/examples/sonner/push_event?locale=en")

      view |> element("#sonner-push") |> render_click()
      assert_push_event(view, "moja:toast", %{title: "Event has been created", duration: 2000})
    end

    test "the action carries its event and the component's target, and undo counts" do
      {:ok, view, _html} = live(build_conn(), "/examples/sonner/action?locale=en")

      view |> element("#sonner-archive") |> render_click()

      assert_push_event(view, "moja:toast", %{
        title: "Message archived",
        action: %{label: "Undo", event: "undo", target: "#example"}
      })

      assert view |> with_target("#example") |> render_hook("undo", %{"id" => "toast-1"}) =~
               "Undone: 1"
    end

    test "promise_like: a loading toast, then a success toast with the same id" do
      {:ok, view, _html} = live(build_conn(), "/examples/sonner/promise_like?locale=en")

      view |> element("#sonner-save") |> render_click()

      assert_push_event(view, "moja:toast", %{id: "settings-save", variant: "loading"})
      assert_push_event(view, "moja:toast", %{id: "settings-save", variant: "success"}, 3000)
    end

    test "a flash navigates with the page and renders in the next page's toaster" do
      conn = build_conn()
      {:ok, view, _html} = live(conn, "/examples/sonner/flash?locale=en")

      result = view |> element("#sonner-flash-error") |> render_click()
      assert {:error, {:live_redirect, %{to: "/examples/sonner/flash"}}} = result

      {:ok, next, html} = follow_redirect(result, conn)
      assert html =~ ~s(data-flash="error")
      assert html =~ "The payment failed."
      assert attr_of(html, "#toaster", "data-flash-sig")

      # The hook clears the flash once it has shown it.
      html = render_hook(next, "lv:clear-flash", %{"key" => "error"})
      refute html =~ ~s(data-flash="error")
      refute attr_of(html, "#toaster", "data-flash-sig")
    end

    test "save and continue carries the flash to the next example" do
      {:ok, view, _html} = live(build_conn(), "/examples/sonner/flash?locale=en")

      assert {:error, {:live_redirect, %{to: "/examples/sonner/variants", flash: flash}}} =
               view |> element("#sonner-flash-save") |> render_click()

      assert is_binary(flash)

      {:ok, view, _html} = live(build_conn(), "/examples/sonner/flash?locale=en")

      assert {:error, {:live_redirect, %{to: "/examples/sonner/variants"} = opts}} =
               view |> element("#sonner-flash-continue") |> render_click()

      refute Map.has_key?(opts, :flash)
    end
  end

  defp position_attr do
    attr = Enum.find(Sonner.__components__()[:toaster][:attrs], &(&1.name == :position))
    assert attr.opts[:values] |> length() == 6
    {attr.name, attr.type, attr.opts}
  end
end
