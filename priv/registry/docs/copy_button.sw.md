Kitufe kinachonakili maandishi na kuonyesha kwamba kimenakili.

```heex
<.copy_button id="copy-key" value={@api_key} />
<.copy_button id="copy-link" value={@url} variant="outline" size="sm" show_label />
```

Aikoni inageuka kuwa tiki kwa sekunde mbili, na kisoma skrini kinasikia "Imenakiliwa". Kivinjari kikikataa, kinasikia "Haikuweza kunakili" na aikoni inabaki. Ukiweka `show_label` maneno yanakaa kando ya aikoni, na upana unabaki ule wa neno refu zaidi.

Kunakili kunafanyika kwenye kivinjari. Hakuna kinachotumwa kwa seva, na thamani iko kwenye ukurasa: usiweke siri ambayo mtu hapaswi kuiona.

## Sifa

- `id`: inahitajika na hook.
- `value`: maandishi ya kunakili.
- `label`: kinachonakiliwa, kama "Nakili kiungo". Kawaida ni "Nakili".
- `copied_label`, `failed_label`: maneno baada ya kunakili, na ikishindikana.
- `show_label`: inaonyesha maneno kando ya aikoni.
- `variant`, `size`: kama kwenye `button`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `button`.

## Kibodi

Mtindo: Button

| Kitufe | Kitendo |
|---|---|
| `Enter` | Kinanakili maandishi |
| `Space` | Kinanakili maandishi |
