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

`state` ni `idle`, `uploading`, `processing`, `error` au `done`.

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

Weka sehemu unazohitaji tu.

## Ufikikaji

Ipe kila `attachment_action` yenye ikoni tu na kila `attachment_trigger` `label`. Ipe `attachment_group` jina kwa `aria-label`: inapokea kitovu cha kibodi ili isogezwe. Taja kosa kwa maneno, si kwa mpaka mwekundu peke yake.
