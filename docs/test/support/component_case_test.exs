defmodule MojaUIDocs.ComponentCaseTest do
  # Proves the helpers of MojaUIDocs.ComponentCase. Not async: it changes the
  # Gettext locale of the process and checks that it is restored.
  use MojaUIDocs.ComponentCase

  @backend MojaUI.Host.Gettext

  defp sample(assigns) do
    ~H"""
    <div id="root" class="flex  h-9 rounded-md" data-moja-open="true">
      <button id="b1" class="px-4 py-2" disabled>One</button>
      <button id="b2" class="px-2" aria-label="Two">2</button>
      <span id="bare">x</span>
    </div>
    """
  end

  defp html, do: rendered_to_string(sample(%{}))

  describe "the imports" do
    test "Phoenix.Component (~H), LiveViewTest and MojaUI.Test are available" do
      assert html() =~ ~s(id="root")
      assert_open(html(), "root")
      refute_open(html(), "b1")
    end
  end

  describe "with_locale/2" do
    test "sets the components' Gettext locale for the function, and returns its result" do
      Gettext.put_locale(@backend, "en")

      result =
        with_locale("sw", fn ->
          assert Gettext.get_locale(@backend) == "sw"
          :done
        end)

      assert result == :done
      assert Gettext.get_locale(@backend) == "en"
    end

    test "restores the previous locale when the function raises" do
      Gettext.put_locale(@backend, "en")

      assert_raise RuntimeError, fn ->
        with_locale("sw", fn -> raise "boom" end)
      end

      assert Gettext.get_locale(@backend) == "en"
    end

    test "sets the backend the registry components use, not only the docs one" do
      Gettext.put_locale(MojaUIDocs.Gettext, "en")

      with_locale("sw", fn ->
        assert Gettext.get_locale(@backend) == "sw"
        assert Gettext.get_locale(MojaUIDocs.Gettext) == "en"
      end)
    end
  end

  describe "classes/2" do
    test "the class list of the first match, in order, whitespace collapsed" do
      assert classes(html(), "#root") == ["flex", "h-9", "rounded-md"]
      assert classes(html(), "button") == ["px-4", "py-2"]
    end

    test "[] for a match with no class, nil for no match" do
      assert classes(html(), "#bare") == []
      assert classes(html(), "#missing") == nil
    end

    test "takes a Rendered struct too" do
      assert classes(sample(%{}), "#b2") == ["px-2"]
    end
  end

  describe "attr_of/3" do
    test "the value on the first match" do
      assert attr_of(html(), "#b2", "aria-label") == "Two"
      assert attr_of(html(), "button", "id") == "b1"
      assert attr_of(html(), "#root", "data-moja-open") == "true"
    end

    test "\"\" for a boolean attribute, nil for a missing attribute or element" do
      assert attr_of(html(), "#b1", "disabled") == ""
      assert attr_of(html(), "#b2", "disabled") == nil
      assert attr_of(html(), "#missing", "id") == nil
    end
  end
end
