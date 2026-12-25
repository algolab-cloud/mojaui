## Usage

```heex
<.dialog id="rename">
  <.dialog_trigger for="rename" variant="outline">Badilisha jina</.dialog_trigger>
  <.dialog_content for="rename">
    <.dialog_header>
      <.dialog_title for="rename">Badilisha jina la faili</.dialog_title>
      <.dialog_description for="rename">Kiungo kinabaki vilevile.</.dialog_description>
    </.dialog_header>
  </.dialog_content>
</.dialog>
```

Seva inaweza kumiliki `open`, kwa `on_open_change`.

## Composition

```text
dialog
├─ dialog_trigger
└─ dialog_content
   ├─ dialog_header
   │  ├─ dialog_title
   │  └─ dialog_description
   └─ dialog_footer
      └─ dialog_close
```

## Ufikikaji

Kitovu kinabaki ndani na kurudi kwenye kitufe. `dialog_title` inahitajika.

## Dialog, drawer au sheet

`dialog` inakaa katikati, `drawer` inapanda kutoka chini na `sheet` inaingia kutoka pembeni.
