defmodule Parity.Cases.FileType do
  use Parity.Cases
  import MojaUI.Components.FileType

  def cases do
    assigns = %{}

    [
      {"explicit family", ~H|<.file_type family="code" variant="solid" size="sm" />|},
      {"dockerfile", ~H|<.file_type name="Dockerfile" variant="label" />|},
      {"dotenv", ~H|<.file_type name=".env" variant="page" size="lg" />|},
      {"long extension", ~H|<.file_type name="archive.markdown" variant="label" size="xl" />|},
      {"extension off on lg", ~H|<.file_type name="lease.pdf" size="lg" extension={false} />|},
      {"folder page", ~H|<.file_type name="docs/" size="lg" />|},
      {"custom label", ~H|<.file_type name="a.pdf" label="PDF file" class="opacity-80" />|}
    ]
  end
end
