## Usage

```heex
<.avatar>
  <.avatar_image src="/images/person.jpg" alt="Amina Juma" />
  <.avatar_fallback>AJ</.avatar_fallback>
</.avatar>
```

`size` ni `sm`, `default` au `lg`.

## Composition

```text
avatar_group
├─ avatar
│  ├─ avatar_image
│  └─ avatar_fallback
└─ avatar_group_count
```

Alama si sehemu: weka `span` iliyowekwa nafasi karibu na avatar ndani ya kisanduku cha `relative`.

## Ufikikaji

`alt` inamtaja mtu. Alama ikiwa na maana, itaje pia kwenye jina hilo, kama "Amina Juma, yupo".
