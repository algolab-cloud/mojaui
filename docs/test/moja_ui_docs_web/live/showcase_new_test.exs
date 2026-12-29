defmodule MojaUIDocsWeb.ShowcaseNewTest do
  @moduledoc "The new components: their list, their pictures, and the ones to try on the home page."
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocs.{Nav, Registry}
  alias MojaUIDocsWeb.HomeShowcase

  test "each new component is in the registry, once, with a picture in both themes" do
    assert Nav.new() == Enum.uniq(Nav.new())
    dir = Application.app_dir(:moja_ui_docs, "priv/static/images/components")

    for name <- Nav.new() do
      assert Registry.get(name), "#{name} is not in the registry"

      for theme <- ~w(light dark),
          do:
            assert(
              File.exists?(Path.join(dir, "#{name}-#{theme}.webp")),
              "no picture of #{name}: node scripts/component-pictures.mjs URL #{name}"
            )
    end
  end

  test "the index shows them as cards, and marks them in the whole list", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components")

    for name <- Nav.new() do
      assert has_element?(
               view,
               ~s(#new-components [data-picture-card="#{name}"][href="/components/#{name}"])
             )
    end

    assert has_element?(view, "#all-components .sr-only", "New")
  end

  test "the home page shows one large component at a time, in both languages", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")
    assert has_element?(view, "#showcase [data-shown=event_calendar] [data-slot=event-calendar]")

    for name <- HomeShowcase.names() do
      view |> element(~s(#showcase button[data-value="#{name}"])) |> render_click()
      assert has_element?(view, "#showcase [data-shown=#{name}]")
      assert has_element?(view, ~s(#showcase a[href="/components/#{name}"]))
    end

    refute has_element?(view, "#showcase [data-slot=event-calendar]")

    {:ok, view, _html} = live(conn, "/?locale=sw")
    assert has_element?(view, "#showcase button", "Lahajedwali")
  end
end
