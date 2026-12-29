defmodule MojaUIDocs.Components.AvatarTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Avatar

  test "the default avatar is size-8, round, with the shadcn classes" do
    assigns = %{}
    html = rendered_to_string(~H|<Avatar.avatar id="a1">x</Avatar.avatar>|)

    classes = classes(html, "#a1")
    assert attr_of(html, "#a1", "data-slot") == "avatar"
    assert attr_of(html, "#a1", "data-size") == "default"
    assert "size-8" in classes
    assert "rounded-full" in classes
    assert "overflow-hidden" in classes
    assert "relative" in classes
    assert "shrink-0" in classes
  end

  test "sizes sm and lg set data-size and carry their size classes" do
    assigns = %{}

    for {size, class} <- [{"sm", "data-[size=sm]:size-6"}, {"lg", "data-[size=lg]:size-10"}] do
      assigns = %{size: size}
      html = rendered_to_string(~H|<Avatar.avatar id="a" size={@size}>x</Avatar.avatar>|)
      assert attr_of(html, "#a", "data-size") == size
      assert class in classes(html, "#a")
    end

    _ = assigns

    assert_raise ArgumentError, ~r/"huge".*size/s, fn ->
      rendered_to_string(~H|<Avatar.avatar size="huge">x</Avatar.avatar>|)
    end
  end

  test "the image is a named img over the fallback, drawn as a background" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Avatar.avatar>
        <Avatar.avatar_image src="/photos/amina.png" alt="Amina Juma" id="img" />
        <Avatar.avatar_fallback id="fb">AJ</Avatar.avatar_fallback>
      </Avatar.avatar>
      """)

    assert attr_of(html, "#img", "role") == "img"
    assert attr_of(html, "#img", "aria-label") == "Amina Juma"
    assert attr_of(html, "#img", "data-slot") == "avatar-image"
    assert attr_of(html, "#img", "style") == ~s|background-image: url("/photos/amina.png")|
    assert "absolute" in classes(html, "#img")
    assert "inset-0" in classes(html, "#img")
    refute html =~ "<img"

    assert attr_of(html, "#fb", "data-slot") == "avatar-fallback"
    assert "bg-muted" in classes(html, "#fb")
    assert "rounded-full" in classes(html, "#fb")
    assert "text-sm" in classes(html, "#fb")
    assert html =~ "AJ"
  end

  test "no src renders no image, so the fallback is all there is" do
    assigns = %{}

    for src <- [nil, ""] do
      assigns = %{src: src}

      html =
        rendered_to_string(~H"""
        <Avatar.avatar>
          <Avatar.avatar_image src={@src} alt="Nobody" />
          <Avatar.avatar_fallback>NO</Avatar.avatar_fallback>
        </Avatar.avatar>
        """)

      refute html =~ ~s(role="img")
      refute html =~ "background-image"
      assert html =~ "NO"
    end

    _ = assigns
  end

  test "alt is required on the image" do
    assigns = %{}

    assert_raise ArgumentError, ~r/alt/, fn ->
      rendered_to_string(~H|<Avatar.avatar_image src="/a.png" />|)
    end
  end

  test "an empty alt hides a picture that has its name beside it" do
    assigns = %{}
    html = rendered_to_string(~H|<Avatar.avatar_image src="/a.png" alt="" id="i" />|)

    assert attr_of(html, "#i", "aria-hidden") == "true"
    refute attr_of(html, "#i", "role")
    refute attr_of(html, "#i", "aria-label")
  end

  test "a src cannot close the quoted url or add a declaration" do
    assigns = %{src: ~s|/a.png"); background: red; x:url("|}
    html = rendered_to_string(~H|<Avatar.avatar_image src={@src} alt="x" id="i" />|)
    style = attr_of(html, "#i", "style")

    assert style =~ ~s(url("/a.png%22%29; background: red; x:url%28%22")
    # the only quotes and brackets left are the ones that open and close the url
    assert style =~ ~r/\Abackground-image: url\("[^"()]*"\)\z/
  end

  test "a data URI is kept as it is" do
    assigns = %{src: "data:image/svg+xml,%3Csvg%20xmlns%3D%22x%22%3E%3C%2Fsvg%3E"}
    html = rendered_to_string(~H|<Avatar.avatar_image src={@src} alt="x" id="i" />|)
    assert attr_of(html, "#i", "style") =~ "data:image/svg+xml,%3Csvg%20xmlns%3D%22x%22"
  end

  test "the group overlaps its avatars with a background ring" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Avatar.avatar_group id="g">
        <Avatar.avatar>
          <Avatar.avatar_fallback>AJ</Avatar.avatar_fallback>
        </Avatar.avatar>
        <Avatar.avatar_group_count id="n">+3</Avatar.avatar_group_count>
      </Avatar.avatar_group>
      """)

    group = classes(html, "#g")
    assert "-space-x-2" in group
    assert "*:data-[slot=avatar]:ring-2" in group
    assert "*:data-[slot=avatar]:ring-background" in group
    assert "ring-2" in classes(html, "#n")
    assert "ring-background" in classes(html, "#n")
    assert "rounded-full" in classes(html, "#n")
    assert html =~ "+3"
  end

  test "the caller's class wins" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Avatar.avatar id="a" class="size-12 rounded-lg">x</Avatar.avatar>|)

    classes = classes(html, "#a")
    assert "size-12" in classes
    refute "size-8" in classes
    assert "rounded-lg" in classes
    refute "rounded-full" in classes
  end

  test "no class uses a physical direction, a bare radius or the old focus classes" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Avatar.avatar_group>
        <Avatar.avatar>
          <Avatar.avatar_image src="/a.png" alt="A" /><Avatar.avatar_fallback>A</Avatar.avatar_fallback>
        </Avatar.avatar>
        <Avatar.avatar_group_count>+1</Avatar.avatar_group_count>
      </Avatar.avatar_group>
      """)

    for class <- Regex.scan(~r/class="([^"]*)"/, html, capture: :all_but_first) |> List.flatten() do
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
      refute class =~ ~r/rounded(?![-\w])/
      refute class =~ "ring-ring/50"
    end
  end

  test "the Kiswahili body file lists the attributes of every part" do
    sw = MojaUIDocs.SwDoc.load("avatar")
    assert sw

    for {fun, attrs} <- [
          avatar: ~w(size class rest inner_block),
          avatar_image: ~w(src alt class rest),
          avatar_fallback: ~w(class rest inner_block),
          avatar_group: ~w(class rest inner_block),
          avatar_group_count: ~w(class rest inner_block)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "avatar.sw.md lacks #{fun} #{attr}"
    end
  end

  test "a status is a dot with its word, in both languages or the caller's own" do
    assigns = %{}

    html = fn ->
      rendered_to_string(~H|<Avatar.avatar id="a" status="away">AJ</Avatar.avatar>|)
    end

    with_locale("en", fn -> assert html.() =~ ~s(<span class="sr-only">Away</span>) end)

    with_locale("sw", fn -> assert html.() =~ ~s(<span class="sr-only">Hayupo kwa sasa</span>) end)

    assert "bg-warning" in classes(html.(), "[data-slot=avatar-status]")
    # the dot stands on the edge, so the avatar no longer clips
    assert "overflow-visible" in classes(html.(), "#a")
    refute "overflow-hidden" in classes(html.(), "#a")
    refute html.() =~ "animate-ping"

    own =
      rendered_to_string(
        ~H|<Avatar.avatar status="busy" status_label="In a call" pulse>AJ</Avatar.avatar>|
      )

    assert own =~ ~s(<span class="sr-only">In a call</span>)
    assert own =~ "animate-ping"
    assert own =~ "motion-reduce:hidden"
  end

  test "shape and ring; a plain avatar has neither, and no dot" do
    assigns = %{}
    plain = rendered_to_string(~H|<Avatar.avatar id="a">AJ</Avatar.avatar>|)
    assert "overflow-hidden" in classes(plain, "#a")
    refute plain =~ "ring-"
    refute plain =~ "avatar-status"

    html =
      rendered_to_string(
        ~H|<Avatar.avatar id="a" shape="square" ring="primary">T</Avatar.avatar>|
      )

    assert "rounded-md" in classes(html, "#a")
    refute "rounded-full" in classes(html, "#a")
    assert "ring-primary" in classes(html, "#a")
  end

  test "the spacing of a group replaces the overlap" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Avatar.avatar_group id="g" spacing="tight">x</Avatar.avatar_group>|)

    assert "-space-x-3" in classes(html, "#g")
    refute "-space-x-2" in classes(html, "#g")
  end

  test "unknown values raise" do
    assigns = %{}

    assert_raise ArgumentError, ~r/status "gone"/, fn ->
      rendered_to_string(~H|<Avatar.avatar status="gone">x</Avatar.avatar>|)
    end

    assert_raise ArgumentError, ~r/spacing "wide"/, fn ->
      rendered_to_string(~H|<Avatar.avatar_group spacing="wide">x</Avatar.avatar_group>|)
    end
  end
end
