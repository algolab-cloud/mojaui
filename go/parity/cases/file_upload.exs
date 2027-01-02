defmodule Parity.Cases.FileUpload do
  use Parity.Cases
  import MojaUI.Components.FileUpload

  def cases do
    base = %Phoenix.LiveView.UploadConfig{
      ref: "upload-files",
      name: :files,
      accept: ".pdf,.png",
      max_entries: 3,
      max_file_size: 2_000_000,
      auto_upload?: true,
      entries: [],
      errors: []
    }

    with_entries = %{
      base
      | entries: [
          %Phoenix.LiveView.UploadEntry{
            ref: "0",
            upload_ref: "upload-files",
            client_name: "photo.png",
            client_size: 1500,
            client_type: "image/png",
            progress: 100,
            done?: true,
            valid?: true,
            preflighted?: true
          },
          %Phoenix.LiveView.UploadEntry{
            ref: "1",
            upload_ref: "upload-files",
            client_name: "clip.mp3",
            client_size: 50_000,
            client_type: "audio/mpeg",
            progress: 40,
            done?: false,
            valid?: true,
            preflighted?: true
          },
          %Phoenix.LiveView.UploadEntry{
            ref: "2",
            upload_ref: "upload-files",
            client_name: "bad.exe",
            client_size: 10,
            client_type: "application/octet-stream",
            progress: 0,
            done?: false,
            valid?: false,
            preflighted?: false
          },
          %Phoenix.LiveView.UploadEntry{
            ref: "3",
            upload_ref: "upload-files",
            client_name: "retry.pdf",
            client_size: 2048,
            client_type: "application/pdf",
            progress: 0,
            done?: false,
            valid?: false,
            preflighted?: true
          }
        ],
        errors: [
          {"2", :not_accepted},
          {"3", :connection_lost}
        ]
    }

    assigns = %{base: base, with_entries: with_entries}

    [
      {"disabled and errors", ~H|<.file_upload
  id="fu"
  upload={@base}
  on_cancel="cancel"
  disabled
  errors={["Attach one"]}
  class="mt-2"
/>|},
      {"compact no preview",
       ~H|<.file_upload id="fu" upload={@with_entries} on_cancel="cancel" compact preview={false} />|},
      {"entries with preview and retry",
       ~H|<.file_upload id="fu" upload={@with_entries} on_cancel="cancel" animate icon="image" />|}
    ]
  end
end
