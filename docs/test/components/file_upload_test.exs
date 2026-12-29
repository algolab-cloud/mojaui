defmodule MojaUIDocs.Components.FileUploadTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.FileUpload
  alias Phoenix.LiveView.UploadConfig

  defp upload(opts \\ [], files \\ []) do
    socket = %Phoenix.LiveView.Socket{assigns: %{__changed__: %{}}}

    opts =
      Keyword.merge([accept: ~w(.pdf .png), max_entries: 3, max_file_size: 200_000], opts)

    conf = Phoenix.LiveView.allow_upload(socket, :files, opts).assigns.uploads.files

    entries =
      for {{name, size, type}, n} <- Enum.with_index(files) do
        %{"ref" => "#{n}", "name" => name, "size" => size, "type" => type}
      end

    case UploadConfig.put_entries(conf, entries) do
      {:ok, conf} -> conf
      {:error, conf} -> conf
    end
  end

  defp render_upload_list(upload, extra \\ []) do
    assigns =
      Map.merge(
        %{upload: upload, compact: false, disabled: false, errors: []},
        Map.new(extra)
      )

    rendered_to_string(~H"""
    <FileUpload.file_upload
      id="u"
      upload={@upload}
      on_cancel="cancel"
      compact={@compact}
      disabled={@disabled}
      errors={@errors}
    />
    """)
  end

  test "the drop area targets the upload, and the input is named by the button" do
    conf = upload()
    html = render_upload_list(conf)

    assert attr_of(html, "#u", "phx-hook")
    assert attr_of(html, ~s([data-slot="file-upload-area"]), "phx-drop-target") == conf.ref
    assert "border-dashed" in classes(html, ~s([data-slot="file-upload-area"]))
    assert attr_of(html, ~s(input[type="file"]), "multiple") != nil
    assert attr_of(html, "label", "for") == conf.ref
  end

  test "one file or several is said by the text" do
    with_locale("en", fn ->
      assert render_upload_list(upload(max_entries: 1)) =~ "Choose a file"
      assert render_upload_list(upload(max_entries: 1)) =~ "Up to 200 KB"
      assert render_upload_list(upload()) =~ "At most 3 files, up to 200 KB each"
    end)
  end

  test "compact has no dashed area and disabled no drop target" do
    html = render_upload_list(upload(), compact: true)
    refute "border-dashed" in classes(html, ~s([data-slot="file-upload-area"]))

    html = render_upload_list(upload(), disabled: true)
    assert attr_of(html, ~s([data-slot="file-upload-area"]), "phx-drop-target") == nil
    assert attr_of(html, ~s(input[type="file"]), "disabled") != nil
  end

  test "files are listed with their size, and refusals say why" do
    conf =
      upload([], [
        {"a.pdf", 1_500, "application/pdf"},
        {"big.pdf", 300_000, "application/pdf"},
        {"x.exe", 10, "application/octet-stream"}
      ])

    with_locale("en", fn ->
      html = render_upload_list(conf)

      assert attr_of(html, "#u-0", "data-state") == "done"
      assert html =~ "1.5 KB"
      assert attr_of(html, "#u-1", "data-state") == "error"
      assert html =~ "Larger than 200 KB"
      assert html =~ "This kind of file is not allowed"
      assert html =~ ~s(aria-label="Remove big.pdf")
      refute html =~ "Try big.pdf again"
    end)
  end

  test "a failed upload offers a retry" do
    conf = upload([], [{"a.pdf", 10, "application/pdf"}])
    conf = UploadConfig.put_error(conf, "0", :external_client_failure)

    with_locale("en", fn ->
      html = render_upload_list(conf)
      assert html =~ "The upload failed"
      assert attr_of(html, ~s([data-upload-action="retry"]), "phx-value-ref") == "0"
    end)
  end

  test "too many files is said once, above the list" do
    files = for n <- 1..4, do: {"#{n}.pdf", 10, "application/pdf"}

    with_locale("en", fn ->
      html = render_upload_list(upload([auto_upload: true], files))
      assert html =~ "Too many files. Choose at most 3."
    end)
  end

  test "a preview brings the icon that stands in when it cannot be shown" do
    conf =
      upload([accept: :any], [{"a.heic", 10, "image/heic"}, {"a.pdf", 10, "application/pdf"}])

    html = render_upload_list(conf)

    assert "hidden" in classes(html, "#u-0 img + [data-upload-no-preview]")
    refute html =~ ~r/id="u-1".*data-upload-no-preview/s
  end

  test "a file without a preview is pictured by its kind" do
    conf =
      upload([accept: :any], [
        {"a.pdf", 10, "application/pdf"},
        {"a.png", 10, "image/png"},
        {"a.mp3", 10, "audio/mpeg"}
      ])

    assigns = %{upload: conf}

    html =
      rendered_to_string(~H"""
      <FileUpload.file_upload id="u" upload={@upload} on_cancel="cancel" preview={false} />
      """)

    icon = fn name ->
      assigns = %{name: name}

      ~H"<MojaUI.Components.Icon.icon name={@name} />"
      |> rendered_to_string()
      |> then(&Regex.run(~r/ d="([^"]+)"/, &1))
      |> Enum.at(1)
    end

    for {ref, name} <- [{"0", "file-text"}, {"1", "image"}, {"2", "file-audio"}] do
      [_, row] = String.split(html, ~s(id="u-#{ref}"), parts: 2)
      [row | _] = String.split(row, "attachment-actions")
      assert row =~ icon.(name), "row #{ref} is not #{name}"
    end
  end

  test "Kiswahili" do
    with_locale("sw", fn ->
      html = render_upload_list(upload([], [{"x.exe", 10, "application/octet-stream"}]))
      assert html =~ "Chagua faili"
      assert html =~ "Aina hii ya faili hairuhusiwi"
      assert html =~ ~s(aria-label="Ondoa x.exe")
    end)
  end

  test "the host's own messages are shown" do
    html = render_upload_list(upload(), errors: ["Attach the receipt"])
    assert html =~ "Attach the receipt"
    assert attr_of(html, ~s(input[type="file"]), "aria-invalid") == "true"
  end

  test "animate moves the rows and the icon, icon changes it, and neither is there by default" do
    files = [{"a.pdf", 100, "application/pdf"}]
    refute render_upload_list(upload([], files)) =~ "animate-enter"

    assigns = %{upload: upload([], files)}

    html =
      rendered_to_string(~H"""
      <FileUpload.file_upload id="u" upload={@upload} on_cancel="cancel" animate icon="image" />
      """)

    assert "animate-enter" in classes(html, "[data-slot=file-upload-item]")

    assert "in-[.phx-drop-target-active]:-translate-y-1" in classes(
             html,
             ~s([data-slot="file-upload-area"] svg)
           )
  end
end
