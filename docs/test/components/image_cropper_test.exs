defmodule MojaUIDocs.Components.ImageCropperTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.ImageCropper

  @crop %{
    x: 120,
    y: 80,
    width: 1600,
    height: 900,
    rotate: 0,
    flip: false,
    source_width: 2400,
    source_height: 1600
  }

  defp upload(opts \\ []) do
    socket =
      Phoenix.LiveView.allow_upload(
        %Phoenix.LiveView.Socket{},
        :photo,
        Keyword.merge([accept: ~w(.jpg), max_entries: 1], opts)
      )

    socket.assigns.uploads.photo
  end

  defp cropper(extra) do
    assigns = %{extra: Keyword.merge([id: "c", label: "Your photo"], extra)}

    rendered_to_string(~H"""
    <.image_cropper {@extra} />
    """)
  end

  test "it begins empty, or with the picture that is given" do
    html = cropper(upload: upload())
    assert attr_of(html, "#c", "data-state") == "empty"
    assert attr_of(html, "#c-file", "type") == "file"
    # The whole picture is not a field of the form.
    refute attr_of(html, "#c-file", "name")
    assert attr_of(cropper(src: "/a.jpg"), "#c", "data-state") == "edit"
  end

  test "without an upload there is nothing to choose and nothing to press at the end" do
    html = cropper(src: "/a.jpg", name: "crop")
    refute html =~ "c-file"
    refute html =~ "c-apply"
    assert attr_of(html, "[data-value]", "name") == "crop"
  end

  test "the numbers come back into the field, and nonsense does not" do
    html = cropper(src: "/a.jpg", name: "crop", value: @crop)
    assert {:ok, crop} = read(attr_of(html, "[data-value]", "value"))
    assert crop == %{@crop | rotate: 0.0}
    refute attr_of(cropper(src: "/a.jpg", name: "crop", value: "x"), "[data-value]", "value")
  end

  test "a round frame has no handles, and only the tools that are asked for are there" do
    assert cropper(src: "/a.jpg") =~ "data-handle"
    round = cropper(src: "/a.jpg", shape: "circle", aspect: "1:1", tools: ~w(zoom flip))
    refute round =~ "data-handle"
    assert round =~ "c-zoom"
    assert round =~ ~s(data-tool="flip")
    refute round =~ "c-straighten"
    refute round =~ ~s(data-tool="turn")
  end

  test "the shapes to choose from have names, and one is pressed" do
    html =
      cropper(
        src: "/a.jpg",
        aspects: ["free", "1:1", %{value: "16:9", label: "Wide"}],
        aspect: "1:1"
      )

    assert attr_of(html, "[data-choose='1:1']", "aria-pressed") == "true"
    assert attr_of(html, "[data-choose=free]", "aria-pressed") == "false"
    assert html =~ "Wide"
  end

  test "what cannot be is said" do
    assert_raise ArgumentError, ~r/needs an `upload`/, fn -> cropper([]) end
    assert_raise ArgumentError, ~r/one picture/, fn -> cropper(upload: upload(max_entries: 3)) end
    assert_raise ArgumentError, ~r/`aspect`/, fn -> cropper(src: "/a", aspect: "wide") end
    assert_raise ArgumentError, ~r/`aspect`/, fn -> cropper(src: "/a", aspects: ["0:1"]) end
    assert_raise ArgumentError, ~r/unknown tool/, fn -> cropper(src: "/a", tools: ["paint"]) end
  end

  describe "read/1" do
    test "text and maps, with a turn and a flip" do
      assert {:ok, %{x: 120, flip: false}} = read(JSON.encode!(@crop))

      assert {:ok, %{rotate: 90.0, flip: true}} =
               read(%{@crop | rotate: 90, flip: true, width: 1400})
    end

    test "nothing that is off the picture, empty or not a number" do
      for wrong <- [
            %{@crop | x: 900},
            %{@crop | y: -1},
            %{@crop | width: 0},
            %{@crop | width: "9"},
            %{@crop | rotate: 400},
            # Turned on its side it is 1600 wide.
            %{@crop | rotate: 90},
            %{@crop | flip: "yes"},
            %{@crop | source_width: 1.0e9}
          ],
          do: assert(read(wrong) == :error, inspect(wrong))

      for wrong <- [nil, "", "{", "[1]", 3], do: assert(read(wrong) == :error)
    end
  end

  describe "cropped_image/1" do
    defp shown(crop) do
      assigns = %{crop: crop}

      rendered_to_string(~H"""
      <.cropped_image src="/a.jpg" crop={@crop} alt="The harbour" />
      """)
    end

    test "is the part, with a name" do
      html = shown(@crop)
      assert attr_of(html, "svg", "viewBox") == "120 80 1600 900"
      assert attr_of(html, "svg", "aria-label") == "The harbour"
      assert attr_of(html, "image", "transform") == "translate(1200.0 800.0) rotate(0.0)"
    end

    test "turns about the middle of the grown canvas, and flips first" do
      html = shown(%{@crop | rotate: 90, flip: true, width: 1400})

      assert attr_of(html, "image", "transform") ==
               "translate(800.0 1200.0) rotate(90.0) scale(-1 1)"
    end

    test "is the whole picture without numbers" do
      assert attr_of(shown(nil), "img", "alt") == "The harbour"
    end
  end
end
