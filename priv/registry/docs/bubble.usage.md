## Usage

```heex
<.bubble align="end">
  <.bubble_content>On my way.</.bubble_content>
</.bubble>
```

`variant` picks the surface and `align` the side.

## Composition

```text
bubble_group
└─ bubble
   ├─ bubble_content
   └─ bubble_reactions
```

## Accessibility

Label reaction buttons with words. Do not let the side or the colour be the only sign of who wrote; put the name near it.

## Bubble or message

A `bubble` is only the surface. `message` adds the avatar, the name and the time.
