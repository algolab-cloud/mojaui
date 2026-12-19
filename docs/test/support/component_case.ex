defmodule MojaUIDocs.ComponentCase do
  @moduledoc """
  The test case for component render tests (`docs/test/components/<name>_test.exs`).

      defmodule MojaUIDocs.Components.HintTest do
        use MojaUIDocs.ComponentCase, async: true
        alias MojaUI.Components.Hint

        test "the muted variant" do
          assigns = %{}
          html = rendered_to_string(~H"<Hint.hint id="h" variant="muted">x</Hint.hint>")
          assert "bg-muted" in classes(html, "#h")
        end
      end

  It imports `Phoenix.LiveViewTest` (`rendered_to_string/1`, `render_component/2`),
  `Phoenix.Component` (`~H`), `MojaUI.Test` (`change_value/4`, `assert_open/2`,
  `refute_open/2`) and the helpers below.

  ## Helpers

    * `with_locale/2` runs a function with the components' Gettext locale set,
      and restores the previous locale after, even when the function raises.
      Every component test sets the locale explicitly (CONVENTIONS.md, 5.5).
    * `classes/2` is the class list of the first element that matches a CSS
      selector, so a test can assert one class without matching on the whole
      string.
    * `attr_of/3` is the value of one attribute on the first match.

  `classes/2` and `attr_of/3` parse with `LazyHTML`, which LiveView's test tools
  already use. Both return `nil` when nothing matches, so a wrong selector
  fails the assertion instead of passing on an empty list.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      import Phoenix.LiveViewTest
      import Phoenix.Component
      import MojaUI.Test
      import MojaUIDocs.ComponentCase
    end
  end

  @gettext_backend MojaUI.Host.Gettext

  @doc """
  Runs `fun` with the locale of the components' Gettext backend
  (`MojaUI.Host.Gettext`) set to `locale`, and returns its result. The previous
  locale is restored after.
  """
  @spec with_locale(String.t(), (-> result)) :: result when result: term()
  def with_locale(locale, fun) when is_binary(locale) and is_function(fun, 0) do
    Gettext.with_locale(@gettext_backend, locale, fun)
  end

  @doc """
  The class list of the first element in `html` that matches `selector`, in the
  order it was written. `[]` for a match with no `class`, `nil` for no match.
  """
  @spec classes(String.t() | Phoenix.LiveView.Rendered.t(), String.t()) :: [String.t()] | nil
  def classes(html, selector) do
    case attr_of(html, selector, "class") do
      nil ->
        if first(html, selector), do: [], else: nil

      value ->
        String.split(value)
    end
  end

  @doc """
  The value of attribute `name` on the first element in `html` that matches
  `selector`. `nil` when nothing matches or the element has no such attribute.
  A boolean attribute written with no value (`disabled`) gives `""`.
  """
  @spec attr_of(String.t() | Phoenix.LiveView.Rendered.t(), String.t(), String.t()) ::
          String.t() | nil
  def attr_of(html, selector, name) when is_binary(name) do
    case first(html, selector) do
      nil -> nil
      node -> node |> LazyHTML.attribute(name) |> List.first()
    end
  end

  defp first(html, selector) when is_binary(selector) do
    node =
      html
      |> to_html()
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(selector)
      |> Enum.take(1)

    case node do
      [] -> nil
      [one] -> one
    end
  end

  defp to_html(html) when is_binary(html), do: html
  defp to_html(%Phoenix.LiveView.Rendered{} = r), do: Phoenix.LiveViewTest.rendered_to_string(r)
end
