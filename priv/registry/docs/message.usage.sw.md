## Matumizi

`message/1` ni zamu moja katika mazungumzo. `align="end"` inaiweka upande wako. Maneno kwa kawaida hukaa ndani ya `bubble/1`.

```heex
<.message align="end">
  <.message_content>
    <.bubble><.bubble_content>Oda yako iko tayari.</.bubble_content></.bubble>
    <.message_footer>Imefika</.message_footer>
  </.message_content>
</.message>
```

## Muundo

```text
message_group
└── message
    ├── message_avatar
    └── message_content
        ├── message_header
        ├── bubble au attachment
        └── message_footer
```

## Ufikivu

Vipe vitendo vyenye aikoni tu `label`. Sema hali ya ufikishaji kwa maneno, si kwa rangi peke yake.
