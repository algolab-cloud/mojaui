## Matumizi

`input_otp/1` ni sehemu moja halisi ya kuandika inayochorwa kama visanduku tofauti. Ipe `id`, `name` au uga wa fomu, `length`, na `label` kwa visoma skrini.

```heex
<.input_otp id="code" name="code" length={6} groups={[3, 3]} label="Msimbo wa uthibitisho" />
```

## Muundo

`groups` inakuchorea nafasi na vitenganishi. Kuvichora mwenyewe, tumia sehemu zake.

```text
input_otp
├── input_otp_group
│   └── input_otp_slot (index)
└── input_otp_separator
```

## Ufikivu

Visoma skrini vinakutana na uga mmoja wa maandishi, si sita. Kubandika na pendekezo la msimbo la simu vinaujaza kwa hatua moja.
