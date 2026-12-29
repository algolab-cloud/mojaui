## Usage

Give it the name of the file, the MIME type, or both.

```heex
<div class="flex items-center gap-3">
  <.file_type name="lease.pdf" />
  <span>lease.pdf</span>
</div>
```

## Looks

```heex
<div class="flex items-center gap-3">
  <.file_type name="rent.xlsx" variant="tile" />
  <.file_type name="roof.jpg" variant="solid" size="lg" />
  <.file_type name="photos.zip" variant="label" />
</div>
```

## Beside the name or alone

Beside the name of the file the icon says nothing to a screen reader. Where it stands alone, give it a `label`.

```heex
<.file_type type="image/png" label="Image" />
```

## It reads the name, not the file

The kind comes from the extension, then from the MIME type. Both can be wrong, so do not use it to decide what may be uploaded.
