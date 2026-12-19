defmodule MojaUI.JSTest do
  use ExUnit.Case, async: true

  alias Phoenix.LiveView.JS

  doctest MojaUI.JS

  defp encoded(%JS{} = js), do: js |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()

  test "open/1 dispatches moja:open to the selector" do
    js = MojaUI.JS.open("#x")
    assert %JS{} = js
    assert js.ops == [["dispatch", %{event: "moja:open", to: "#x"}]]

    json = encoded(js)
    assert json =~ "moja:open"
    assert json =~ "#x"
    assert json == encoded(JS.dispatch("moja:open", to: "#x"))
  end

  test "close/1 and toggle/1" do
    assert MojaUI.JS.close("#d").ops == [["dispatch", %{event: "moja:close", to: "#d"}]]
    assert MojaUI.JS.toggle("#d").ops == [["dispatch", %{event: "moja:toggle", to: "#d"}]]
  end

  test "set_value/2 carries the value in detail" do
    assert MojaUI.JS.set_value("#role", "owner").ops == [
             ["dispatch", %{event: "moja:set-value", to: "#role", detail: %{value: "owner"}}]
           ]

    assert encoded(MojaUI.JS.set_value("#role", "owner")) =~ "owner"
  end

  test "the two- and three-argument forms pipe after other commands" do
    js =
      JS.push("archive")
      |> MojaUI.JS.close("#confirm")
      |> MojaUI.JS.open("#done")
      |> MojaUI.JS.toggle("#menu")
      |> MojaUI.JS.set_value("#role", "member")

    assert [
             ["push", %{event: "archive"}],
             ["dispatch", %{event: "moja:close", to: "#confirm"}],
             ["dispatch", %{event: "moja:open", to: "#done"}],
             ["dispatch", %{event: "moja:toggle", to: "#menu"}],
             ["dispatch", %{event: "moja:set-value", to: "#role", detail: %{value: "member"}}]
           ] = js.ops
  end

  test "a selector must be a string" do
    assert_raise FunctionClauseError, fn -> apply(MojaUI.JS, :open, [:x]) end
  end
end
