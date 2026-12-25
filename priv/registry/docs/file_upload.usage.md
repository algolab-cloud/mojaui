## Usage

```heex
<.file_upload id="files" upload={@uploads.files} on_cancel="cancel" />
```

Call `allow_upload/3` in your LiveView and put the component inside a form with `phx-change`.

## Accessibility

The drop area is also a button for keyboard users, and errors are written out.
