## Usage

```heex
<.avatar>
  <.avatar_image src="/images/person.jpg" alt="Amina Juma" />
  <.avatar_fallback>AJ</.avatar_fallback>
</.avatar>
```

`size` is `sm`, `default` or `lg`.

## Composition

```text
avatar_group
├─ avatar
│  ├─ avatar_image
│  └─ avatar_fallback
└─ avatar_group_count
```

A badge is not a part: put a positioned `span` beside the avatar in a `relative` box.

## Accessibility

`alt` names the person. When a badge carries meaning, say it in that name too, as in "Amina Juma, available".
