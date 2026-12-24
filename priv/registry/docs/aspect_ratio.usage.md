## Usage

```heex
<.aspect_ratio ratio="16/9" class="overflow-hidden rounded-lg bg-muted">
  <img src="/images/cover.jpg" alt="A cover picture" class="size-full object-cover" />
</.aspect_ratio>
```

`ratio` is width over height, such as `"16/9"`, `"4/3"` or `"1/1"`. Set the width on the box; the height follows.

## Accessibility

The box adds no meaning of its own, so give the image inside it its own `alt` text.
