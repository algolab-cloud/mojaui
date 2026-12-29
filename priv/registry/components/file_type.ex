defmodule MojaUI.Components.FileType do
  @moduledoc """
  An icon for a kind of file, found from the name of the file or from its MIME type.

  Markup only, no JavaScript.

      <.file_type name="lease.pdf" />
      <.file_type type="image/png" variant="tile" />

  The kinds are grouped in families (a PDF, a text document, a spreadsheet, an image, and so
  on), and each family has a drawing and a colour of the theme. The drawings are our own and show what is
  in the file, not the program that made it. The extension counts first, then the MIME type.
  A file that is not known gets a plain page with its extension.

  `variant` is `page` (a sheet of paper), `tile` (a soft square), `solid` (a filled square),
  `label` (a square with the extension) or `plain` (the drawing alone). From size `lg` on, a page
  shows the extension too; `extension` turns that on or off.

  ## For your own text

  `family/2` gives the family, `family_name/1` its name in the language of the page
  (\"Spreadsheet\"), and `extension/1` the extension:

      <td>{family_name(family(file.name))}</td>

  The icon says nothing to a screen reader, since the name of the file stands beside it as a rule.
  Where it stands alone, give it a `label`.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "file_type"

  @families %{
    "pdf" => ~w(pdf),
    "document" => ~w(doc docx docm dot dotx odt ott rtf pages gdoc),
    "text" => ~w(txt md markdown mdx log tex srt vtt),
    "sheet" => ~w(xls xlsx xlsm xltx ods csv tsv numbers gsheet),
    "slides" => ~w(ppt pptx pptm pps ppsx odp key gslides),
    "image" => ~w(png jpg jpeg jfif gif webp avif heic heif bmp tif tiff ico raw cr2 nef dng),
    "drawing" => ~w(svg eps ai psd xd fig sketch indd dwg dxf drawio odg),
    "video" => ~w(mp4 m4v mov avi mkv webm wmv flv mpg mpeg 3gp ogv),
    "audio" => ~w(mp3 wav ogg oga opus m4a aac flac wma aiff amr mid midi),
    "archive" => ~w(zip rar 7z tar gz tgz bz2 xz zst jar iso),
    "code" => ~w(js mjs cjs ts jsx tsx html htm css scss less ex exs heex eex erl hrl py rb php
                 java kt swift c h cpp hpp cs go rs sh bash zsh ps1 bat lua dart vue svelte r),
    "data" => ~w(json jsonl ndjson xml yml yaml toml ini env sql db sqlite sqlite3 parquet mdb
                 geojson kml gpx),
    "font" => ~w(ttf otf woff woff2 eot),
    "book" => ~w(epub mobi azw azw3 fb2),
    "mail" => ~w(eml msg mbox),
    "calendar" => ~w(ics ical),
    "app" => ~w(exe msi apk aab ipa dmg pkg deb rpm appimage bin),
    "key" => ~w(pem crt cer der p12 pfx pub asc gpg sig csr)
  }

  @extensions for {family, extensions} <- @families,
                  ext <- extensions,
                  into: %{},
                  do: {ext, family}

  # Files that are known by the whole name.
  @names %{
    "dockerfile" => "code",
    "makefile" => "code",
    "procfile" => "code",
    ".gitignore" => "code",
    ".env" => "data",
    "readme" => "text",
    "license" => "text",
    "changelog" => "text"
  }

  # The first that fits, in this order.
  @types [
    {"inode/directory", "folder"},
    {"application/pdf", "pdf"},
    {"image/svg", "drawing"},
    {"text/calendar", "calendar"},
    {"text/csv", "sheet"},
    {"text/tab-separated", "sheet"},
    {"text/html", "code"},
    {"text/css", "code"},
    {"javascript", "code"},
    {"typescript", "code"},
    {"x-sh", "code"},
    {"spreadsheet", "sheet"},
    {"excel", "sheet"},
    {"presentation", "slides"},
    {"powerpoint", "slides"},
    {"wordprocessing", "document"},
    {"msword", "document"},
    {"opendocument.text", "document"},
    {"rtf", "document"},
    {"epub", "book"},
    {"mobipocket", "book"},
    {"postscript", "drawing"},
    {"photoshop", "drawing"},
    {"message/", "mail"},
    {"font", "font"},
    {"image/", "image"},
    {"video/", "video"},
    {"audio/", "audio"},
    {"json", "data"},
    {"xml", "data"},
    {"yaml", "data"},
    {"sql", "data"},
    {"zip", "archive"},
    {"compressed", "archive"},
    {"x-tar", "archive"},
    {"rar", "archive"},
    {"x-pem", "key"},
    {"pkcs", "key"},
    {"pgp", "key"},
    {"package-archive", "app"},
    {"x-msdownload", "app"},
    {"debian", "app"},
    {"text/", "text"}
  ]

  # The colour of a family, as a text colour: the drawing takes it as `currentColor`.
  @tones %{
    "pdf" => "text-destructive",
    "document" => "text-chart-1",
    "text" => "text-muted-foreground",
    "sheet" => "text-success",
    "slides" => "text-chart-2",
    "image" => "text-chart-3",
    "drawing" => "text-chart-4",
    "video" => "text-chart-4",
    "audio" => "text-chart-5",
    "archive" => "text-chart-2",
    "code" => "text-chart-5",
    "data" => "text-chart-3",
    "font" => "text-foreground",
    "book" => "text-chart-1",
    "mail" => "text-chart-1",
    "calendar" => "text-destructive",
    "app" => "text-foreground",
    "key" => "text-muted-foreground",
    "folder" => "text-chart-2",
    "unknown" => "text-muted-foreground"
  }

  # Drawings of our own, on a square of 24.
  @glyphs %{
    "pdf" => "M5 6h6v6H5zM14.5 6.5H19M14.5 11.5H19M5 17h14",
    "document" => "M5 6h14M5 12h14M5 18h8",
    "text" => "M5 7h9M5 12h14M5 17h11",
    "sheet" => "M5 5h14v14H5zM5 10h14M5 14.5h14M10.5 5v14",
    "slides" => "M4 5h16v10H4zM12 15v4M8.5 19h7M8 11.5v-1M12 11.5v-3M16 11.5v-2",
    "image" => "M4 5h16v14H4zM4.5 17l5-5 3.5 3.5 2.5-2.5 4 4M15.5 9h.01",
    "drawing" => "M4 4h9v9H4zM11 15.5a4.5 4.5 0 1 0 4.5-4.5",
    "video" => "M4 5h16v14H4zM10 9v6l5-3z",
    "audio" => "M4 10.5v3M8 7.5v9M12 4.5v15M16 8.5v7M20 10.5v3",
    "archive" => "M4 5h16v4H4zM5.5 9v10h13V9M10 13h4",
    "code" => "m8 7-5 5 5 5M16 7l5 5-5 5M13.5 5l-3 14",
    "data" =>
      "M5 6.5C5 5.1 8.1 4 12 4s7 1.1 7 2.5S15.9 9 12 9 5 7.9 5 6.5v11C5 18.9 8.1 20 12 20s7-1.1 7-2.5v-11M5 12c0 1.4 3.1 2.5 7 2.5s7-1.1 7-2.5",
    "font" => "M5 19 12 5l7 14M7.5 14h9",
    "book" =>
      "M12 7c-2-1.5-4.5-2-8-2v12c3.5 0 6 .5 8 2 2-1.5 4.5-2 8-2V5c-3.5 0-6 .5-8 2zM12 7v12",
    "mail" => "M4 6h16v12H4zM4.5 7l7.5 6 7.5-6",
    "calendar" => "M5 6h14v13H5zM5 10.5h14M9 4v4M15 4v4",
    "app" => "m12 4 7 4v8l-7 4-7-4V8zM5 8l7 4 7-4M12 12v8",
    "key" => "M6 11h12v8H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3M12 14.5v1",
    "folder" => "M4 6h5.5l2 2.5H20V18H4z",
    "unknown" => "M9 9.5a3 3 0 1 1 4.5 2.6c-1 .6-1.5 1.2-1.5 2.4M12 18h.01"
  }

  @sizes %{
    "xs" => %{page: "h-5", tile: "size-5 rounded-xs p-0.5", text: "text-[6px]"},
    "sm" => %{page: "h-6", tile: "size-6 rounded-xs p-1", text: "text-[8px]"},
    "default" => %{page: "h-10", tile: "size-10 rounded-md p-2", text: "text-xs"},
    "lg" => %{page: "h-14", tile: "size-12 rounded-md p-2.5", text: "text-sm"},
    "xl" => %{page: "h-20", tile: "size-16 rounded-lg p-3.5", text: "text-lg"}
  }

  attr :name, :string, default: nil, doc: "The name of the file: `lease.pdf`. A path works too."

  attr :type, :string,
    default: nil,
    doc: "Its MIME type, for a file whose name does not say what it is."

  attr :family, :string,
    default: nil,
    values: [nil | Map.keys(@tones)],
    doc: "The family itself, when you know it."

  attr :variant, :string,
    default: "page",
    values: ~w(page tile solid label plain),
    doc: "A sheet of paper, a soft or a filled square, a square with the extension, or no ground."

  attr :size, :string,
    default: "default",
    values: ~w(xs sm default lg xl),
    doc: "A page is 20, 24, 40, 56 or 80 px high, a square 20, 24, 40, 48 or 64 px."

  attr :tone, :string,
    default: "family",
    values: ~w(family neutral current),
    doc: "The colour of the family, grey, or the colour of the text around it."

  attr :extension, :boolean,
    default: nil,
    doc: "Writes the extension on a page. Defaults to `true` from size `lg` on."

  attr :label, :string,
    default: nil,
    doc: "Its accessible name, where the name of the file does not stand beside it."

  attr :class, :any, default: nil
  attr :rest, :global

  def file_type(assigns) do
    family = assigns.family || family(assigns.name, assigns.type)
    ext = extension(assigns.name)
    size = Map.fetch!(@sizes, assigns.size)
    show? = if is_nil(assigns.extension), do: assigns.size in ~w(lg xl), else: assigns.extension
    # There is no room for a long one.
    short = if ext && byte_size(ext) <= 4, do: String.upcase(ext)

    assigns =
      assigns
      |> assign(:kind, family)
      |> assign(:glyph, Map.fetch!(@glyphs, family))
      |> assign(:short, short)
      |> assign(:written, show? && family != "folder" && short)
      |> assign(:shape, size)
      |> assign(:color, tone(assigns.tone, family))
      |> assign(:rest, name(assigns.rest, assigns.label))

    ~H"""
    <svg
      :if={@variant == "page"}
      viewBox={if @kind == "folder", do: "0 0 56 48", else: "0 0 40 48"}
      fill="none"
      data-slot="file-type"
      data-family={@kind}
      class={cn(["inline-block w-auto shrink-0 align-middle", @shape.page, @color, @class])}
      {@rest}
    >
      <%= if @kind == "folder" do %>
        <path
          d="M3 9a5 5 0 0 1 5-5h11a5 5 0 0 1 3.8 1.7L26 9.5h22a5 5 0 0 1 5 5V39a5 5 0 0 1-5 5H8a5 5 0 0 1-5-5z"
          class="fill-current/15 stroke-current"
          stroke-width="2"
          stroke-linejoin="round"
        />
        <path d="M4 17h48" class="stroke-current" stroke-width="2" />
      <% else %>
        <path
          d="M7 1.5h18.5L38.5 14v27.5a5 5 0 0 1-5 5H7a5 5 0 0 1-5-5v-35a5 5 0 0 1 5-5z"
          class="fill-current/10 stroke-current"
          stroke-width="1.75"
          stroke-linejoin="round"
        />
        <path
          d="M25.5 1.5V10a4 4 0 0 0 4 4h9z"
          class="fill-current/25 stroke-current"
          stroke-width="1.75"
          stroke-linejoin="round"
        />
        <path
          d={@glyph}
          transform={
            if @written, do: "translate(9.5 15) scale(.75)", else: "translate(8 17) scale(1)"
          }
          class="stroke-current"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
        />
        <text
          :if={@written}
          x="20.25"
          y="42.5"
          text-anchor="middle"
          font-size="8"
          class="fill-foreground font-semibold"
        >
          {@written}
        </text>
      <% end %>
    </svg>
    <span
      :if={@variant in ~w(tile solid label)}
      data-slot="file-type"
      data-family={@kind}
      class={
        cn([
          "inline-flex shrink-0 items-center justify-center overflow-hidden align-middle",
          @shape.tile,
          @color,
          if(@variant == "solid", do: "bg-current", else: "bg-current/10"),
          @variant == "label" && @short && ["px-0 font-semibold", @shape.text],
          @class
        ])
      }
      {@rest}
    >
      <span :if={@variant == "label" && @short} class="tracking-tight text-foreground">{@short}</span>
      <.glyph
        :if={@variant != "label" || !@short}
        d={@glyph}
        class={["size-full", @variant == "solid" && "text-background"]}
      />
    </span>
    <.glyph
      :if={@variant == "plain"}
      d={@glyph}
      data-slot="file-type"
      data-family={@kind}
      class={cn(["inline-block w-auto shrink-0 align-middle", @shape.page, @color, @class])}
      {@rest}
    />
    """
  end

  attr :d, :string, required: true
  attr :class, :any, required: true
  attr :rest, :global

  defp glyph(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      class={@class}
      {@rest}
    >
      <path d={@d} />
    </svg>
    """
  end

  @doc """
  The family of a file, from its name and its MIME type (either may be `nil`): `"pdf"`,
  `"document"`, `"text"`, `"sheet"`, `"slides"`, `"image"`, `"drawing"`, `"video"`, `"audio"`,
  `"archive"`, `"code"`, `"data"`, `"font"`, `"book"`, `"mail"`, `"calendar"`, `"app"`, `"key"`,
  `"folder"` or `"unknown"`. A name that ends in `/` is a folder.
  """
  @spec family(String.t() | nil, String.t() | nil) :: String.t()
  def family(name, type \\ nil) do
    name = name || ""
    type = type |> to_string() |> String.downcase()

    cond do
      String.ends_with?(name, "/") -> "folder"
      family = @names[name |> Path.basename() |> String.downcase()] -> family
      family = @extensions[extension(name)] -> family
      type == "" -> "unknown"
      true -> Enum.find_value(@types, "unknown", fn {part, f} -> if type =~ part, do: f end)
    end
  end

  @doc "The extension of a file name, in small letters and without the dot, or `nil`."
  @spec extension(String.t() | nil) :: String.t() | nil
  def extension(nil), do: nil

  def extension(name) do
    ext = name |> Path.extname() |> String.downcase()
    if ext =~ ~r/\A\.[a-z0-9]{1,10}\z/, do: String.trim_leading(ext, ".")
  end

  @doc "The name of a family in the language of the page, such as \"Spreadsheet\"."
  @spec family_name(String.t()) :: String.t()
  def family_name("pdf"), do: dgettext("moja_ui", "PDF")
  def family_name("document"), do: dgettext("moja_ui", "Document")
  def family_name("text"), do: dgettext("moja_ui", "Text file")
  def family_name("sheet"), do: dgettext("moja_ui", "Spreadsheet")
  def family_name("slides"), do: dgettext("moja_ui", "Presentation")
  def family_name("image"), do: dgettext("moja_ui", "Image")
  def family_name("drawing"), do: dgettext("moja_ui", "Drawing")
  def family_name("video"), do: dgettext("moja_ui", "Video")
  def family_name("audio"), do: dgettext("moja_ui", "Audio")
  def family_name("archive"), do: dgettext("moja_ui", "Archive")
  def family_name("code"), do: dgettext("moja_ui", "Code")
  def family_name("data"), do: dgettext("moja_ui", "Data")
  def family_name("font"), do: dgettext("moja_ui", "Font")
  def family_name("book"), do: dgettext("moja_ui", "E-book")
  def family_name("mail"), do: dgettext("moja_ui", "E-mail message")
  def family_name("calendar"), do: dgettext("moja_ui", "Calendar file")
  def family_name("app"), do: dgettext("moja_ui", "Program")
  def family_name("key"), do: dgettext("moja_ui", "Key or certificate")
  def family_name("folder"), do: dgettext("moja_ui", "Folder")
  def family_name(_unknown), do: dgettext("moja_ui", "File")

  defp tone("family", family), do: Map.fetch!(@tones, family)
  defp tone("neutral", _family), do: "text-muted-foreground"
  defp tone("current", _family), do: nil

  defp name(rest, nil), do: Map.put_new(rest, :"aria-hidden", "true")
  defp name(rest, label), do: Map.merge(rest, %{role: "img", "aria-label": label})
end
