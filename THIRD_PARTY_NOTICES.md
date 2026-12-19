# Third-party notices

MojaUI includes or adapts work from the projects below. Each keeps its own
licence.

## UI SDK (`@ui-sdk/web`, `@ui-sdk/core`)

- Licence: Apache License 2.0, <https://www.apache.org/licenses/LICENSE-2.0>
- Copyright 2026 Vercel, Inc.
- Source: <https://github.com/vercel-labs/ui>

The prebuilt JavaScript in `priv/static/moja_ui/` bundles UI SDK. Its `LICENSE`
(and `NOTICE`, if the release ships one) are copied unchanged into
`priv/static/moja_ui/` next to the build.

## shadcn/ui

- Licence: MIT, <https://github.com/shadcn-ui/ui/blob/main/LICENSE.md>
- Copyright (c) 2023 shadcn
- Source: <https://github.com/shadcn-ui/ui>

The component class strings are a port of the shadcn/ui new-york v4 registry.

## Lucide

- Licence: ISC, <https://github.com/lucide-icons/lucide/blob/main/LICENSE>
- Copyright (c) for portions of Lucide are held by Cole Bemis 2013-2022 as
  part of Feather (MIT). All other copyright (c) for Lucide are held by Lucide
  Contributors 2022.
- Source: <https://github.com/lucide-icons/lucide>

The inline icon paths in `icon` were copied from the `lucide-static` package at
one exact version: `lucide-static` 1.94.0.

## tw_merge

- Licence: MIT, <https://github.com/bluzky/tw_merge>
- Copyright (c) the tw_merge authors (GitHub: bluzky). The Hex package ships no
  LICENSE file; its `mix.exs` declares MIT.
- Source: <https://github.com/bluzky/tw_merge>

`tw_merge` is a Hex dependency, not bundled; it is listed because `cn/1`
builds on it.
