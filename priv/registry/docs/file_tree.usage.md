## Usage

```heex
<div class="grid items-start gap-4 sm:grid-cols-[13rem_minmax(0,1fr)]">
  <.tree id="files" label="Changed files" items={@files} value={@file} on_change="file" />
  <.code_block id="code" title={@file} code={@diff} diff />
</div>
```

Use the whole path as the value of each file, and find the file by it on the server. Never read a path from the browser straight from the disk.

## Composition

```text
tree
code_block
```

## Accessibility

The tree moves with the arrow keys and is one stop for `Tab`. Give it a `label`.
