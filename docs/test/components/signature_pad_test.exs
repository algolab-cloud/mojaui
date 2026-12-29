defmodule MojaUIDocs.Components.SignaturePadTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.SignaturePad

  @ink "M10,10Q20,20,30,10A2,2,0,0,0,30,8Z M50,50A2,2,0,1,0,54,50A2,2,0,1,0,50,50Z"
  @png "data:image/png;base64," <> Base.encode64(<<137, "PNG\r\n", 26, "\n", 0, 0, 0>>)

  defp pad(attrs) do
    render_component(&SignaturePad.signature_pad/1, Keyword.put_new(attrs, :id, "s"))
  end

  test "the ink, the name and the parts" do
    html = pad(name: "lease[ink]", value: @ink)
    # A `type="hidden"` would count as used from the start, and show its error too soon.
    assert attr_of(html, "#s", "type") == "text"
    assert attr_of(html, "#s", "hidden") == ""
    assert attr_of(html, "#s", "name") == "lease[ink]"
    assert attr_of(html, "#s", "value") == @ink
    assert attr_of(html, "#s-pad path", "d") == @ink
    assert attr_of(html, "#s-pad", "data-moja-value") == @ink
    assert attr_of(html, "#s-pad", "data-empty") == nil
    assert attr_of(html, "#s-surface", "phx-update") == "ignore"
    assert attr_of(html, "#s-typed", "name") == "lease[ink_typed]"
    assert attr_of(pad(name: "ink"), "#s-typed", "name") == "ink_typed"
  end

  test "what is no ink of this pad is not drawn" do
    for bad <- ["M0,0<script>", "javascript:x", "data:image/svg+xml,x", "M1,1e9", nil] do
      html = pad(value: bad)
      assert attr_of(html, "#s-pad", "data-moja-value") == ""
      assert attr_of(html, "#s-pad", "data-empty") == ""
      refute SignaturePad.valid?(bad)
    end

    assert SignaturePad.valid?(@ink)
    assert SignaturePad.valid?(@png)
    refute SignaturePad.valid?("data:image/png;base64,AAAA")
    refute SignaturePad.valid?("")
  end

  test "a picture is an image, not a path" do
    html = pad(value: @png, format: "png")
    assert attr_of(html, "#s-pad image", "href") == @png
    assert attr_of(html, "#s-pad path[fill=currentColor]", "d") == nil
  end

  test "a typed name opens the text field, unless there is ink" do
    assert attr_of(pad(typed_value: "Amina"), "#s-pad", "data-mode") == "type"
    assert attr_of(pad(typed_value: "Amina", value: @ink), "#s-pad", "data-mode") == "draw"
    assert attr_of(pad(typed: false), "#s-typed", "id") == nil
  end

  test "a form field gives the names, the values and the error" do
    params = %{"ink" => @ink, "ink_typed" => "Amina"}
    form = to_form(params, as: "lease", errors: [ink: {"can't be blank", []}])
    html = pad(id: nil, field: form[:ink])
    assert attr_of(html, "#lease_ink", "name") == "lease[ink]"
    assert attr_of(html, "#lease_ink-typed", "value") == "Amina"
    assert attr_of(html, "#lease_ink-pad", "aria-invalid") == "true"
  end

  test "read-only shows and sends it, disabled does not send it" do
    html = pad(value: @ink, readonly: true)
    assert attr_of(html, "#s-pad", "data-locked") == ""
    assert attr_of(html, "#s", "disabled") == nil
    assert attr_of(html, "#s-undo", "id") == nil
    assert attr_of(html, "#s-mode", "id") == nil
    assert attr_of(pad(disabled: true), "#s", "disabled") == ""
    assert attr_of(pad(disabled: true), "#s-typed", "disabled") == ""
  end

  test "the options" do
    assert "max-w-xs" in classes(pad(size: "sm"), "#s-pad")
    assert "mt-2" in classes(pad(class: "mt-2"), "#s-pad")
    assert "border-dashed" in classes(pad(variant: "dashed"), "[data-slot=signature-pad-surface]")
    assert "text-info" in classes(pad(tone: "info"), "#s-surface svg")
    assert attr_of(pad(controls: "inside"), "#s-undo", "aria-label") == "Undo"
    assert_raise ArgumentError, ~r/variant/, fn -> pad(variant: "loud") end
    assert_raise ArgumentError, ~r/needs an `id`/, fn -> pad(id: nil) end
  end

  test "on_change is a push, to its target" do
    push = pad(on_change: "signed", target: "#box") |> attr_of("#s-pad", "data-on-change")
    assert JSON.decode!(push) == [["push", %{"event" => "signed", "target" => "#box"}]]
  end

  test "the words, in English and in Kiswahili" do
    with_locale("en", fn ->
      assert pad([]) =~ "Sign here"
      assert attr_of(pad([]), "#s-pad", "aria-label") == "Signature"
      assert attr_of(pad([]), "#s-surface", "aria-label") == "Not signed yet"
    end)

    with_locale("sw", fn ->
      assert pad([]) =~ "Saini hapa"
      assert attr_of(pad([]), "#s-pad", "aria-label") == "Sahihi"
      assert attr_of(pad([]), "#s-surface", "aria-label") == "Bado haijasainiwa"
    end)
  end

  test "signature shows ink, a typed name, or says that there is none" do
    show = &render_component(fn a -> SignaturePad.signature(a) end, &1)

    with_locale("en", fn ->
      assert attr_of(show.(value: @ink, label: "Tenant"), "svg", "aria-label") == "Tenant"
      assert attr_of(show.(value: @ink), "path", "d") == @ink
      assert show.(typed: "Amina Juma") =~ "Amina Juma"
      assert attr_of(show.(value: @ink, typed: "Amina"), "path", "d") == @ink
      assert attr_of(show.([]), "svg", "aria-label") == "Signature: Not signed yet"
      assert "animate-reveal" in classes(show.(value: @ink, animate: true), "svg")
    end)
  end
end
