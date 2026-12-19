defmodule MojaUI.TestHelpersTest do
  use ExUnit.Case, async: true

  import MojaUI.Test
  import Phoenix.Component, only: [sigil_H: 2]

  alias Phoenix.LiveViewTest.{Element, View}

  # Stands in for LiveViewTest's client proxy: it receives the call that
  # render_change/2 makes and reports it to the test.
  defmodule FakeProxy do
    use GenServer

    def start_link(test), do: GenServer.start_link(__MODULE__, test)
    def init(test), do: {:ok, test}

    def handle_call(message, _from, test) do
      send(test, {:proxy_call, message})
      {:reply, {:ok, ~s(<form id="f"></form>)}, test}
    end
  end

  defp fake_view do
    {:ok, pid} = FakeProxy.start_link(self())
    %View{proxy: {make_ref(), "lv:topic", pid}}
  end

  describe "change_value/4" do
    test "sends a change event for the form, with the nested name and _target" do
      html = change_value(fake_view(), "#invite-form", "invite[role]", "owner")

      assert html == ~s(<form id="f"></form>)

      assert_received {:proxy_call,
                       {:render_event, %Element{selector: "#invite-form"}, :change, params}}

      assert params == %{"invite" => %{"role" => "owner"}, "_target" => ["invite", "role"]}
    end

    test "a plain name" do
      change_value(fake_view(), "form", "q", "sea")
      assert_received {:proxy_call, {:render_event, _, :change, params}}
      assert params == %{"q" => "sea", "_target" => ["q"]}
    end

    test "a list value for a name ending in []" do
      change_value(fake_view(), "form", "tags[]", ["a", "b"])
      assert_received {:proxy_call, {:render_event, _, :change, params}}
      assert params == %{"tags" => ["a", "b"], "_target" => ["tags"]}
    end

    test "atoms, numbers and nil become strings" do
      assert change_params("n", :owner)["n"] == "owner"
      assert change_params("n", 3)["n"] == "3"
      assert change_params("n", nil)["n"] == ""
    end
  end

  describe "assert_open/2 and refute_open/2" do
    @open ~s(<div id="confirm" data-moja-root="ignore" data-moja-open="true"><p>x</p></div>)
    @closed ~s(<div id="confirm" data-moja-root="ignore" data-moja-open="false"></div>)
    @no_attr ~s(<div id="confirm" data-moja-root="ignore"></div>)

    test "open root" do
      assert assert_open(@open, "confirm")

      assert_raise ExUnit.AssertionError, ~r/expected #confirm to be closed/, fn ->
        refute_open(@open, "confirm")
      end
    end

    test "closed root, or no open attribute" do
      assert refute_open(@closed, "confirm")
      assert refute_open(@no_attr, "confirm")

      assert_raise ExUnit.AssertionError, ~r/data-moja-open="false"/, fn ->
        assert_open(@closed, "confirm")
      end

      assert_raise ExUnit.AssertionError, ~r/no data-moja-open attribute/, fn ->
        assert_open(@no_attr, "confirm")
      end
    end

    test "only the element with that id counts" do
      html = ~s(<section><div id="a" data-moja-open="true"></div><div id="b"></div></section>)
      assert assert_open(html, "a")
      assert refute_open(html, "b")

      # An id that only appears inside another attribute's value is not a match.
      html = ~s(<div title="id=&quot;a&quot;" data-moja-open="true"></div><div id="a"></div>)
      assert refute_open(html, "a")

      # Ids are matched whole.
      html = ~s(<div id="ab" data-moja-open="true"></div><div id="a"></div>)
      assert refute_open(html, "a")
    end

    test "a missing id fails both" do
      assert_raise ExUnit.AssertionError, ~r/expected an element with id "nope"/, fn ->
        assert_open(@open, "nope")
      end

      assert_raise ExUnit.AssertionError, ~r/expected an element with id "nope"/, fn ->
        refute_open(@open, "nope")
      end
    end

    test "works on a rendered component" do
      assigns = %{open: true}

      html =
        Phoenix.LiveViewTest.rendered_to_string(~H"""
        <div id="menu" data-moja-open={to_string(@open)}></div>
        """)

      assert assert_open(html, "menu")
    end
  end
end
