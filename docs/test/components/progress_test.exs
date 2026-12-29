defmodule MojaUIDocs.Components.ProgressTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Progress

  test "a progressbar with its ARIA values and the shadcn track and indicator" do
    assigns = %{}
    html = rendered_to_string(~H|<Progress.progress id="p" value={40} label="Uploading" />|)

    assert attr_of(html, "#p", "role") == "progressbar"
    assert attr_of(html, "#p", "aria-label") == "Uploading"
    assert attr_of(html, "#p", "aria-valuemin") == "0"
    assert attr_of(html, "#p", "aria-valuemax") == "100"
    assert attr_of(html, "#p", "aria-valuenow") == "40"
    assert attr_of(html, "#p", "data-slot") == "progress"
    assert attr_of(html, "#p", "data-state") == "loading"

    track = classes(html, "#p")

    for class <- ~w(relative h-2 w-full overflow-hidden rounded-full bg-primary/20) do
      assert class in track, "the track lacks #{class}"
    end

    indicator = classes(html, "[data-slot=progress-indicator]")
    assert "bg-primary" in indicator
    assert "h-full" in indicator
    assert "duration-(--motion-slow)" in indicator
    assert attr_of(html, "[data-slot=progress-indicator]", "style") == "width: 40%"
  end

  test "max changes the scale, and the width follows it" do
    assigns = %{}
    html = rendered_to_string(~H|<Progress.progress id="p" value={3} max={12} label="Steps" />|)

    assert attr_of(html, "#p", "aria-valuemax") == "12"
    assert attr_of(html, "#p", "aria-valuenow") == "3"
    assert attr_of(html, "[data-slot=progress-indicator]", "style") == "width: 25%"
  end

  test "values outside the range are clamped, in the width and in aria-valuenow" do
    assigns = %{}

    html = rendered_to_string(~H|<Progress.progress id="p" value={150} label="x" />|)
    assert attr_of(html, "#p", "aria-valuenow") == "100"
    assert attr_of(html, "#p", "data-state") == "complete"
    assert attr_of(html, "[data-slot=progress-indicator]", "style") == "width: 100%"

    html = rendered_to_string(~H|<Progress.progress id="p" value={-5} label="x" />|)
    assert attr_of(html, "#p", "aria-valuenow") == "0"
    assert attr_of(html, "[data-slot=progress-indicator]", "style") == "width: 0%"
  end

  test "a float value and a float max are accepted" do
    assigns = %{}
    html = rendered_to_string(~H|<Progress.progress id="p" value={0.5} max={2.0} label="x" />|)
    assert attr_of(html, "#p", "aria-valuenow") == "0.5"
    assert attr_of(html, "#p", "aria-valuemax") == "2"
    assert attr_of(html, "[data-slot=progress-indicator]", "style") == "width: 25%"
  end

  test "no value is indeterminate: no aria-valuenow, an animation that respects motion" do
    assigns = %{}
    html = rendered_to_string(~H|<Progress.progress id="p" value={nil} label="Preparing" />|)

    assert attr_of(html, "#p", "role") == "progressbar"
    assert attr_of(html, "#p", "aria-label") == "Preparing"
    refute html =~ "aria-valuenow"
    assert attr_of(html, "#p", "data-state") == "indeterminate"

    indicator = classes(html, "[data-slot=progress-indicator]")
    assert "animate-travel" in indicator
    assert "motion-reduce:animate-none" in indicator
    refute attr_of(html, "[data-slot=progress-indicator]", "style")
  end

  test "a determinate bar never animates" do
    assigns = %{}
    html = rendered_to_string(~H|<Progress.progress id="p" value={10} label="x" />|)
    refute html =~ "animate-"
  end

  test "a missing or empty label raises, naming label" do
    assigns = %{}

    error =
      assert_raise ArgumentError, fn ->
        rendered_to_string(~H|<Progress.progress value={10} />|)
      end

    assert error.message =~ "label"

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<Progress.progress value={10} label="" />|)
    end

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<Progress.progress value={nil} />|)
    end
  end

  test "a bad value or max raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/max/, fn ->
      rendered_to_string(~H|<Progress.progress value={1} max={0} label="x" />|)
    end

    assert_raise ArgumentError, ~r/value/, fn ->
      rendered_to_string(~H|<Progress.progress value="half" label="x" />|)
    end
  end

  test "the label is the accessible name in English and in Kiswahili" do
    for {locale, label} <- [{"en", "Uploading photos"}, {"sw", "Inapakia picha"}] do
      with_locale(locale, fn ->
        assigns = %{label: label}
        html = rendered_to_string(~H|<Progress.progress id="p" value={5} label={@label} />|)
        assert attr_of(html, "#p", "aria-label") == label
      end)
    end
  end

  test "the caller's class wins and rest is spread on the track" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Progress.progress id="p" value={5} label="x" class="h-4 max-w-sm" aria-describedby="hint" />
      """)

    classes = classes(html, "#p")
    assert "h-4" in classes
    refute "h-2" in classes
    assert "max-w-sm" in classes
    assert attr_of(html, "#p", "aria-describedby") == "hint"
  end

  test "the Kiswahili body file lists the attributes" do
    sw = MojaUIDocs.SwDoc.load("progress")
    assert sw

    for attr <- ~w(value max label class rest) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :progress, attr), "progress.sw.md lacks #{attr}"
    end
  end
end
