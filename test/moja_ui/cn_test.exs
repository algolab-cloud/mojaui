defmodule MojaUI.CNTest do
  use ExUnit.Case, async: true

  import MojaUI.CN

  # TwMerge.merge/1 reads a cache table that TwMerge.Cache owns. A host starts
  # it in its supervision tree (`mix moja_ui.init`); the tests start one here.
  setup_all do
    ensure_tw_merge_cache()
    :ok
  end

  doctest MojaUI.CN

  describe "cn/1" do
    test "the later class wins a conflict, in order" do
      assert cn(["px-4 h-9", "h-8"]) == "px-4 h-8"
      assert cn(["h-8", "px-4 h-9"]) == "px-4 h-9"

      assert cn(["bg-primary text-primary-foreground", "bg-destructive"]) ==
               "text-primary-foreground bg-destructive"
    end

    test "the caller's class overrides the base" do
      base = "inline-flex h-9 rounded-md px-4"
      assert cn([base, "h-8 px-3"]) == "inline-flex rounded-md h-8 px-3"
    end

    test "empty values are dropped" do
      assert cn(nil) == ""
      assert cn(false) == ""
      assert cn("") == ""
      assert cn([]) == ""
      assert cn([nil, false, "", [nil, [""]]]) == ""
      assert cn(["a", nil, "b", false, "", "c"]) == "a b c"
    end

    test "nested lists are flattened in order" do
      assert cn(["text-sm", ["font-medium", ["leading-none"]]]) ==
               "text-sm font-medium leading-none"

      assert cn([["p-2"], [["p-4"]]]) == "p-4"
    end

    test "a single string is merged too" do
      assert cn("p-2 p-4") == "p-4"
    end

    test "{class, condition} pairs" do
      assert cn(["border", {"opacity-50", true}, {"hidden", nil}, {"block", false}]) ==
               "border opacity-50"
    end

    test "a value from a variable replaces, and is replaced, like any other" do
      for {name, value} <- [
            {"w", "72"},
            {"min-w", "40"},
            {"max-h", "9"},
            {"px", "4"},
            {"start", "1"},
            {"scale", "95"},
            {"rounded", "md"},
            {"duration", "150"},
            {"z", "50"},
            {"opacity", "50"}
          ] do
        {fixed, variable} = {"#{name}-#{value}", "#{name}-(--some-x)"}
        assert cn([fixed, variable]) == variable
        assert cn([variable, fixed]) == fixed
        assert cn(["data-open:#{fixed}", "data-open:#{variable}"]) == "data-open:#{variable}"
        # Another state, or another property, stays.
        assert cn([fixed, "hover:#{variable}"]) == "#{fixed} hover:#{variable}"
      end

      assert cn("-start-1 -start-(--x)") == "-start-(--x)"
    end

    test "a colour from a variable is no size, and the other way round" do
      assert cn("text-sm text-(--x)") == "text-sm text-(--x)"
      assert cn("text-red-500 text-(--x)") == "text-(--x)"
      assert cn("border-2 border-(--x)") == "border-2 border-(--x)"
    end

    test "a class list that was merged before is only looked up" do
      classes = "p-1 p-2 cached-once"
      assert cn(classes) == "p-2 cached-once"
      TwMerge.Cache.insert("merge:" <> classes, "from the cache")
      assert cn(classes) == "from the cache"
    end

    test "anything else raises" do
      assert_raise ArgumentError, ~r/cn\/1 expects strings/, fn -> cn([1]) end
    end
  end

  describe "variants/2" do
    @spec_ [
      base: "inline-flex items-center rounded-md",
      variants: [
        variant: %{"default" => "bg-primary", "outline" => "border bg-background"},
        size: %{"default" => "h-9 px-4", "sm" => "h-8 px-3", "icon" => "size-9"}
      ],
      defaults: [variant: "default", size: "default"]
    ]

    test "defaults apply when the assigns leave a key out or nil" do
      assert variants(@spec_, %{}) == "inline-flex items-center rounded-md bg-primary h-9 px-4"

      assert variants(@spec_, %{variant: nil, size: nil}) ==
               "inline-flex items-center rounded-md bg-primary h-9 px-4"
    end

    test "chosen values, from a map or a keyword list, strings or atoms" do
      assert variants(@spec_, %{variant: "outline", size: "sm"}) ==
               "inline-flex items-center rounded-md border bg-background h-8 px-3"

      assert variants(@spec_, variant: :outline, size: :icon) ==
               "inline-flex items-center rounded-md border bg-background size-9"
    end

    test "extra assigns are ignored" do
      assert variants(@spec_, %{class: "mt-2", id: "x"}) ==
               "inline-flex items-center rounded-md bg-primary h-9 px-4"
    end

    test "an unknown value raises, naming the attribute, the value and the allowed values" do
      error =
        assert_raise ArgumentError, fn ->
          variants(@spec_, %{variant: "loud"})
        end

      assert error.message ==
               ~s(invalid value "loud" for attribute variant. Allowed values: "default", "outline")

      assert_raise ArgumentError, ~r/invalid value :huge for attribute size.*"icon", "sm"/, fn ->
        variants(@spec_, size: :huge)
      end
    end

    test "a key with no value and no default adds nothing" do
      spec = [base: "a", variants: [tone: %{"x" => "b"}]]
      assert variants(spec, %{}) == "a"
    end
  end

  defp ensure_tw_merge_cache do
    case GenServer.start(TwMerge.Cache, [], name: :moja_ui_test_tw_merge_cache) do
      {:ok, _pid} -> :ok
      {:error, {:already_started, pid}} -> :sys.get_state(pid)
    end
  end
end
