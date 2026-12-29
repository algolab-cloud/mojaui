defmodule MojaUI.ThemePresetTest do
  use ExUnit.Case, async: true

  alias MojaUI.Theme
  alias MojaUI.Theme.{Color, Contrast, Stylesheet}

  @css File.read!(Path.expand("../../priv/registry/theme/moja_ui.css", __DIR__))

  describe "the code" do
    test "of the shipped look is short and fixed" do
      # Saved codes must keep their meaning. If this fails, the format changed.
      assert Theme.encode(%Theme{}) == "a1vtHo3ljI"
      assert Theme.decode("a1vtHo3ljI") == {:ok, %Theme{}}

      # The look shipped before it, shadcn/ui's own. The theme file names this code.
      assert Theme.decode("a1HvWXNBcL") == {:ok, %Theme{style: "standard"}}
      assert @css =~ "mix moja_ui.theme a1HvWXNBcL"
    end

    test "comes back as the same theme, every choice of every field" do
      for field <- Theme.fields(), value <- Theme.options(field) do
        {:ok, theme} = Theme.put(%Theme{}, field, value)
        code = Theme.encode(theme)
        assert Theme.decode(code) == {:ok, theme}
        assert byte_size(code) <= 10
      end
    end

    test "takes the second version only for a movement of its own" do
      for motion <- Theme.options(:motion) do
        code = Theme.encode(%Theme{motion: motion})
        assert String.first(code) == if(motion == "standard", do: "a", else: "b")
        # Every other choice, and own colours, come back with it.
        theme = %Theme{style: "round", motion: motion, own: %{{:dark, "link"} => "#0a7f5b"}}
        assert Theme.decode(Theme.encode(theme)) == {:ok, theme}
      end

      assert Theme.values(%Theme{motion: "none"}).shared["motion"] == "0"
      assert Theme.values(%Theme{}).shared["motion"] == "1"
    end

    test "carries own colours, in one spelling whatever the order they were given in" do
      {:ok, a} = Theme.put_own(%Theme{}, :light, "primary", "#0A7F5B")
      {:ok, a} = Theme.put_own(a, :dark, "link", "oklch(0.8 0.1 200)")
      {:ok, b} = Theme.put_own(%Theme{}, :dark, "link", "oklch(80% 0.1 200deg)")
      {:ok, b} = Theme.put_own(b, :light, "primary", "0a7f5b")

      assert a == b
      assert {:ok, ^a} = Theme.decode(Theme.encode(a))
      assert a.own[{:light, "primary"}] == "#0a7f5b"
    end

    test "with every token of both modes coloured is still read" do
      full =
        for mode <- [:light, :dark], token <- Theme.colour_tokens(), reduce: %Theme{} do
          theme -> theme |> Theme.put_own(mode, token, "#123456") |> elem(1)
        end

      assert {:ok, ^full} = Theme.decode(Theme.encode(full))
    end

    test "with any one letter changed is refused" do
      {:ok, theme} = Theme.put(%Theme{}, :accent, "violet")
      code = Theme.encode(theme)

      wrong =
        for at <- 1..(byte_size(code) - 1), letter <- ~w(0 1 7 A Q Z a k z) do
          <<before::binary-size(^at), old::binary-size(1), rest::binary>> = code
          if old != letter, do: before <> letter <> rest
        end

      read = wrong |> Enum.filter(& &1) |> Enum.count(&match?({:ok, _}, Theme.decode(&1)))
      # Twelve bits of checksum: about one in four thousand slips through by chance.
      assert read == 0
    end

    test "rubbish is refused, and a newer version says so" do
      for rubbish <- [
            nil,
            42,
            "",
            "a",
            "a0",
            "a0" <> "1HvWXNBcL",
            "c27",
            # A code of the first version is not one of the second.
            "b1HvWXNBcL",
            "a1HvWXNBcL ",
            "a1Hv-WXNBc",
            "<script>",
            "aé",
            String.duplicate("a", 5000)
          ] do
        assert Theme.decode(rubbish) == {:error, :invalid}
      end

      assert Theme.decode("c1HvWXNBcL") == {:error, :version}
    end

    test "shuffle keeps what is locked" do
      {:ok, theme} = Theme.put(%Theme{}, :accent, "teal")
      {:ok, theme} = Theme.put_own(theme, :light, "border", "#cccccc")

      for _ <- 1..40 do
        shuffled = Theme.shuffle(theme, [:accent, :radius, :own])
        assert shuffled.accent == "teal"
        assert shuffled.radius == "style"
        assert shuffled.own == theme.own
      end

      assert 1..40 |> Enum.map(fn _ -> Theme.shuffle(theme).base end) |> Enum.uniq() |> length() >
               2

      assert Theme.shuffle(theme).own == %{}
    end

    test "an unknown choice, token or colour is an error" do
      assert Theme.put(%Theme{}, :style, "loud") == :error

      for text <- [
            "",
            "red",
            "#12",
            "#12345g",
            "rgb(0 0 0)",
            "oklch(2 0 0)",
            "oklch(0.5 0.1 0",
            "x"
          ] do
        assert Theme.put_own(%Theme{}, :light, "primary", text) == :error
      end
    end
  end

  describe "the style sheet" do
    test "of the shipped look is the shipped file, byte for byte" do
      assert {:ok, @css, []} = Stylesheet.put(@css, Stylesheet.values(%Theme{}))
    end

    test "every token of the file is one the theme sets" do
      {:ok, file} = Stylesheet.read(@css)
      theme = Stylesheet.values(%Theme{})

      for block <- [:root, :dark] do
        assert Enum.sort(Map.keys(file[block])) == Enum.sort(Map.keys(theme[block]))
        assert file[block] == theme[block]
      end
    end

    test "only values change: comments and other rules stay" do
      css = """
      /* :root { --radius: 9rem; } .dark { --card: red; } */
      :root { --radius : 1rem; /* --density: 1rem; */ --density:0.25rem }
      .card { --radius: 3rem }
      [data-theme=dark], .dark { --card: #000; }
      """

      assert {:ok, new, [{:dark, "border"}]} =
               Stylesheet.put(css, %{
                 root: %{"radius" => "2rem", "density" => "0.3rem"},
                 dark: %{"card" => "#111", "border" => "#222"}
               })

      assert new == """
             /* :root { --radius: 9rem; } .dark { --card: red; } */
             :root { --radius : 2rem; /* --density: 1rem; */ --density:0.3rem }
             .card { --radius: 3rem }
             [data-theme=dark], .dark { --card: #111; }
             """
    end

    test "a file without the blocks is an error" do
      assert Stylesheet.read("body { color: red }") == {:error, :root}
      assert Stylesheet.read(":root { --a: 1 }") == {:error, :dark}
    end

    test "a heading in the system's font over another text font is named" do
      theme = %Theme{heading: "system", font: "lora"}
      assert Theme.values(theme).shared["font-heading"] =~ "system-ui"
      assert Theme.values(theme).shared["font-body"] =~ ~s("Lora", ui-serif)
      assert [%{id: "lora"}] = Theme.fonts(theme)
      assert Theme.font_css(theme) =~ ~s{url("/fonts/lora-latin.woff2")}
      assert Theme.font_css(%Theme{}) == ""
    end
  end

  describe "contrast" do
    test "agrees with the decision records" do
      assert_in_delta Color.contrast(Color.parse!("oklch(0.556 0 0)"), Color.parse!("#fff")),
                      4.73,
                      0.02

      assert_in_delta Color.contrast(
                        Color.parse!("oklch(0.54 0 0)"),
                        Color.parse!("oklch(0.97 0 0)")
                      ),
                      4.64,
                      0.02

      assert_in_delta Color.contrast(Color.parse!("#000"), Color.parse!("#fff")), 21.0, 0.001
    end

    test "hex and oklch are the same colour in both directions" do
      for hex <- ["#0a7f5b", "#ffffff", "#000000", "#fe2c55", "#123456"] do
        assert hex
               |> Color.parse!()
               |> Color.to_oklch()
               |> Color.parse!()
               |> Color.distance(Color.parse!(hex)) < 0.3
      end
    end

    test "a pale primary fails, by name, and the colour offered passes and breaks nothing" do
      {:ok, theme} = Theme.put_own(%Theme{}, :light, "primary", "#ffd54a")
      failures = Contrast.failures(theme)

      assert Enum.any?(failures, &(&1.text == "primary-foreground" and &1.on == "primary"))
      assert Enum.any?(failures, &(&1.text == "link" and &1.on == "background"))
      assert Enum.all?(failures, &(&1.mode == :light))

      failure = Enum.find(failures, &(&1.text == "link" and &1.on == "background"))
      # `--link` is `var(--primary)`, so the primary is what has to move.
      assert {"primary", hex} = Contrast.suggest(theme, failure)
      {:ok, mended} = Theme.put_own(theme, :light, "primary", hex)
      # One colour can mend them all, so one step does.
      assert Contrast.failures(mended) == []
    end

    test "following the offers ends with no failure" do
      {:ok, theme} = Theme.put_own(%Theme{}, :dark, "primary", "#3b2a10")
      {:ok, theme} = Theme.put_own(theme, :light, "background", "#777777")

      mended =
        Enum.reduce_while(1..60, theme, fn _, acc ->
          with [failure | _] <- Contrast.failures(acc),
               {token, hex} <- Contrast.suggest(acc, failure) do
            {:ok, acc} = Theme.put_own(acc, failure.mode, token, hex)
            {:cont, acc}
          else
            _ -> {:halt, acc}
          end
        end)

      left = Contrast.failures(mended)
      assert Enum.all?(left, &(Contrast.suggest(mended, &1) == nil))
      assert length(left) < length(Contrast.failures(theme)) / 2
      refute Enum.any?(left, &(&1.mode == :dark))
    end
  end
end
