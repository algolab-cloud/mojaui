defmodule MojaUI.Test do
  @moduledoc """
  Helpers for testing screens that use mojaui components with
  `Phoenix.LiveViewTest`.

  ## Why these exist

  mojaui's interactive controls (class C) are form-associated custom elements:
  the browser sends their value with the form, so `phx-change` and submit work
  with no hook. `Phoenix.LiveViewTest` reads the form from the server-rendered
  HTML and does not see these elements, so `form/3` and `render_change/2` with
  form data cannot set their values. `change_value/4` sends the change event
  the browser would send.

  Whether a widget is open lives on its server-rendered root as
  `data-moja-open="true"`. `assert_open/2` and `refute_open/2` check that
  attribute, so a test can say what it means instead of matching markup.

      import MojaUI.Test

      test "picking a role", %{conn: conn} do
        {:ok, view, _html} = live(conn, ~p"/team")
        html = change_value(view, "#invite-form", "invite[role]", "owner")
        assert html =~ "Owner"
      end

      test "the dialog opens", %{conn: conn} do
        {:ok, view, _html} = live(conn, ~p"/team")
        view |> element("#remove") |> render_click()
        assert_open(view, "confirm")
      end
  """

  @doc """
  Sends a change event for the form at `form_selector`, as if the control
  named `name` had changed to `value`, and returns the rendered HTML.

  `name` is the input name, nested names included (`"invite[role]"`). A list
  value is sent as repeated values, for a name ending in `[]`. The event also
  carries `"_target"`, as the browser's does.

  It calls `Phoenix.LiveViewTest.render_change/2` on the form element.
  """
  @spec change_value(term(), String.t(), String.t(), term()) :: String.t() | {:error, term()}
  def change_value(view, form_selector, name, value)
      when is_binary(form_selector) and is_binary(name) do
    view
    |> Phoenix.LiveViewTest.element(form_selector)
    |> Phoenix.LiveViewTest.render_change(change_params(name, value))
  end

  @doc false
  # The params `change_value/4` sends, as LiveView would decode them.
  @spec change_params(String.t(), term()) :: map()
  def change_params(name, value) do
    pairs =
      value
      |> List.wrap()
      |> Enum.map(&{name, to_param(&1)})
      |> then(fn
        [] -> [{name, ""}]
        pairs -> pairs
      end)

    pairs
    |> Enum.map_join("&", fn {k, v} -> URI.encode_www_form(k) <> "=" <> URI.encode_www_form(v) end)
    |> Plug.Conn.Query.decode()
    |> Map.put("_target", target(name))
  end

  defp to_param(nil), do: ""
  defp to_param(value) when is_binary(value), do: value
  defp to_param(value), do: to_string(value)

  # "invite[role]" -> ["invite", "role"], "tags[]" -> ["tags"]
  defp target(name) do
    name
    |> String.split(["[", "]"], trim: true)
    |> Enum.reject(&(&1 == ""))
  end

  @doc """
  Asserts that the element with id `id` has `data-moja-open="true"`.

  `html` is a rendered string, or a view or element, which is rendered first.
  """
  @spec assert_open(term(), String.t()) :: true
  def assert_open(html, id) when is_binary(id) do
    html = render(html)

    case open_state(html, id) do
      :missing ->
        ExUnit.Assertions.flunk(
          "expected an element with id #{inspect(id)}, found none in:\n\n#{html}"
        )

      "true" ->
        true

      other ->
        ExUnit.Assertions.flunk(
          "expected ##{id} to be open (data-moja-open=\"true\"), got #{describe(other)}"
        )
    end
  end

  @doc """
  Asserts that the element with id `id` exists and does not have
  `data-moja-open="true"`.

  `html` is a rendered string, or a view or element, which is rendered first.
  """
  @spec refute_open(term(), String.t()) :: true
  def refute_open(html, id) when is_binary(id) do
    html = render(html)

    case open_state(html, id) do
      :missing ->
        ExUnit.Assertions.flunk(
          "expected an element with id #{inspect(id)}, found none in:\n\n#{html}"
        )

      "true" ->
        ExUnit.Assertions.flunk("expected ##{id} to be closed, got data-moja-open=\"true\"")

      _ ->
        true
    end
  end

  defp render(html) when is_binary(html), do: html
  defp render(view_or_element), do: Phoenix.LiveViewTest.render(view_or_element)

  defp describe(nil), do: "no data-moja-open attribute"
  defp describe(value), do: "data-moja-open=#{inspect(value)}"

  # HEEx escapes `<`, `>` and quotes in attribute values, so a start tag never
  # contains a bare `>` and a regex over start tags is enough here.
  @start_tag ~r/<[a-zA-Z][^\s\/>]*(\s[^>]*)?>/
  @attr ~r/([^\s=\/>]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+)))?/

  defp open_state(html, id) do
    @start_tag
    |> Regex.scan(html)
    |> Enum.find_value(:missing, fn
      [_tag] ->
        nil

      [_tag, attrs] ->
        attrs = parse_attrs(attrs)
        if Map.get(attrs, "id") == id, do: {:found, Map.get(attrs, "data-moja-open")}
    end)
    |> case do
      {:found, value} -> value
      :missing -> :missing
    end
  end

  defp parse_attrs(attrs) do
    for [_ | parts] <- Regex.scan(@attr, attrs), into: %{} do
      [name | values] = parts
      {String.downcase(name), values |> Enum.find(&(&1 != "")) |> unescape()}
    end
  end

  defp unescape(nil), do: ""

  defp unescape(value) do
    value
    |> String.replace("&quot;", "\"")
    |> String.replace("&#39;", "'")
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&amp;", "&")
  end
end
