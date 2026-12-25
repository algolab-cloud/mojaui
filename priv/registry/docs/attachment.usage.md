## Usage

```heex
<.attachment>
  <.attachment_media><.icon name="file-text" /></.attachment_media>
  <.attachment_content>
    <.attachment_title>report.pdf</.attachment_title>
    <.attachment_description>1.2 MB</.attachment_description>
  </.attachment_content>
</.attachment>
```

`state` is `idle`, `uploading`, `processing`, `error` or `done`.

## Composition

```text
attachment_group
└─ attachment
   ├─ attachment_media
   ├─ attachment_content
   │  ├─ attachment_title
   │  └─ attachment_description
   ├─ attachment_actions
   │  └─ attachment_action
   └─ attachment_trigger
```

Only the parts you need are required.

## Accessibility

Give every icon-only `attachment_action` and every `attachment_trigger` a `label`. Name an `attachment_group` with `aria-label`: it takes keyboard focus so it can be scrolled. Say the error in words, not only with a red border.
