# Third-party notices

mojaui includes or adapts work from the projects below. Each keeps its own
licence.

## UI SDK (`@ui-sdk/web`, `@ui-sdk/core`)

- Licence: Apache License 2.0, <https://www.apache.org/licenses/LICENSE-2.0>
- Copyright 2026 Vercel, Inc.
- Source: <https://github.com/vercel-labs/ui>

The prebuilt JavaScript in `priv/static/moja_ui/` bundles UI SDK. Its `LICENSE`
(and `NOTICE`, if the release ships one) are copied unchanged into
`priv/static/moja_ui/` next to the build.

## Tiptap and ProseMirror

- Licence: MIT, <https://github.com/ueberdosis/tiptap/blob/main/LICENSE.md> and
  <https://github.com/ProseMirror/prosemirror-model/blob/master/LICENSE>
- Copyright (c) 2025, Tiptap GmbH; Copyright (C) 2015-2017 by Marijn Haverbeke and others
- Source: <https://github.com/ueberdosis/tiptap>, version 3.35.3

The editor of `rich_text`. Only the free core and its MIT extensions are used, nothing from
Tiptap's paid platform. The prebuilt JavaScript bundles them, and its `NOTICE` has the licence.

## shadcn/ui

- Licence: MIT, <https://github.com/shadcn-ui/ui/blob/main/LICENSE.md>
- Copyright (c) 2023 shadcn
- Source: <https://github.com/shadcn-ui/ui>

The component class strings are a port of the shadcn/ui new-york v4 registry.

## ReUI

- Licence: MIT, <https://github.com/keenthemes/reui/blob/main/LICENSE.md>
- Copyright (c) 2025 Keenthemes Inc
- Source: <https://github.com/keenthemes/reui>, commit `34c839ca`

`icon_tile`, the `frame` variant of `card` and the looks of `data_table` are adapted
from the free components in that repository, with our own tokens. `event_calendar` follows
its free Event Calendar in look and behaviour: adapted from the files of
`registry-reui/bases/radix/reui/event-calendar` (bar, content, month, time grid, agenda,
event, moving, types, words) and from the free examples `c-event-calendar-1` to `5`,
written again for LiveView. The bar of `gantt` is adapted from its free `gantt-nav.tsx`.
Nothing comes from
its paid blocks, icons or templates, which are under another licence.

## beUI

- Licence: MIT, <https://github.com/starc007/ui-components/blob/main/LICENSE>
- Copyright (c) 2026 Saurabh Chauhan
- Source: <https://github.com/starc007/ui-components>, commit `18aa6e1e`

The curve `ease-enter`, the size of a pressed button, the states of `button`, the drawn tick
of `checkbox`, the filled marks and the movement of `sonner`, the theme style "Calm", and the
ideas of the sliding tab mark and of the rolling digits in `animated_number` are
adapted from it, written again in CSS and the browser's own animations. Nothing comes from
its paid components or templates.

## Evil Charts

- Licence: MIT, <https://github.com/legions-developer/evilcharts/blob/main/LICENSE>
- Copyright (c) 2026 Gurbinder
- Source: <https://github.com/legions-developer/evilcharts>, commit `4c2dd7c9`

Several looks of `chart` (patterns, glow, flowing dashes, a frosted tooltip, an unfinished last
period) follow ideas from it. They are written again for ECharts; no code was copied.

## Lucide

- Licence: ISC, <https://github.com/lucide-icons/lucide/blob/main/LICENSE>
- Copyright (c) for portions of Lucide are held by Cole Bemis 2013-2022 as
  part of Feather (MIT). All other copyright (c) for Lucide are held by Lucide
  Contributors 2022.
- Source: <https://github.com/lucide-icons/lucide>

The inline icon paths in `icon` were copied from the `lucide-static` package at
one exact version: `lucide-static` 1.94.0.

## Unicode

- Licence: Unicode License v3, <https://www.unicode.org/license.txt>
- Copyright (c) 1991-2026 Unicode, Inc.
- Source: <https://unicode.org/Public/emoji/>, version 18.0, and the annotations of
  <https://github.com/unicode-org/cldr>

The list of emoji of `emoji_picker`, with their names and search words in English and Kiswahili,
in the form that `scripts/emoji-data.mjs` gives them. The prebuilt JavaScript holds them, and
its `NOTICE` has the licence. The pictures are those of each person's own device.

## tw_merge

- Licence: MIT, <https://github.com/bluzky/tw_merge>
- Copyright (c) the tw_merge authors (GitHub: bluzky). The Hex package ships no
  LICENSE file; its `mix.exs` declares MIT.
- Source: <https://github.com/bluzky/tw_merge>

`tw_merge` is a Hex dependency, not bundled; it is listed because `cn/1`
builds on it.

## Fonts of the documentation site

- Licence: SIL Open Font License 1.1, <https://openfontlicense.org>; the text is served
  with the files as `docs/priv/static/fonts/OFL.txt`.
- Source of the files: the npm packages `@fontsource-variable/*`, at the exact versions
  named in `lib/moja_ui/theme/catalog.ex`, copied unchanged.

`docs/priv/static/fonts/names/` holds parts of these fonts, made by `scripts/font-names.py`:
only the letters of each font's name, in one weight, for the theme builder's lists. They are
under the same licence, keep the copyright inside, and are named `Sample1`, `Sample2` and so on.

The documentation site serves them for the theme builder, and Inter for its own text. They are not in the Hex
package. A preset with one of these fonts names it; the app gets the file itself.

| Font | Copyright | Source |
| --- | --- | --- |
| Inter | Copyright 2016 The Inter Project Authors | <https://github.com/rsms/inter> |
| Geist | Copyright 2024 The Geist Project Authors | <https://github.com/vercel/geist-font> |
| Figtree | Copyright 2022 The Figtree Project Authors | <https://github.com/erikdkennedy/figtree> |
| Manrope | Copyright 2019 The Manrope Project Authors | <https://github.com/googlefonts/manrope> |
| DM Sans | Copyright 2014 The DM Sans Project Authors | <https://github.com/googlefonts/dm-fonts> |
| Outfit | Copyright 2021 The Outfit Project Authors | <https://github.com/Outfitio/Outfit-Fonts> |
| Nunito Sans | Copyright 2016 The Nunito Sans Project Authors | <https://github.com/Fonthausen/NunitoSans> |
| Public Sans | Copyright 2015 The Public Sans Project Authors | <https://github.com/uswds/public-sans> |
| IBM Plex Sans | Copyright 2019 IBM Corp. | <https://github.com/IBM/plex> |
| Space Grotesk | Copyright 2020 The Space Grotesk Project Authors | <https://github.com/floriankarsten/space-grotesk> |
| Lora | Copyright 2011 The Lora Project Authors, with Reserved Font Name "Lora" | <https://github.com/cyrealtype/Lora-Cyrillic> |
| Playfair Display | Copyright 2017 The Playfair Display Project Authors, with Reserved Font Name "Playfair Display" | <https://github.com/clauseggers/Playfair-Display> |
| JetBrains Mono | Copyright 2020 The JetBrains Mono Project Authors | <https://github.com/JetBrains/JetBrainsMono> |
| Source Sans 3 | Copyright 2023 Adobe, with Reserved Font Name "Source" | <https://github.com/adobe-fonts/source-sans> |
| Source Serif 4 | Copyright 2014 - 2021 Adobe Systems Incorporated, with Reserved Font Name "Source" | <https://github.com/adobe-fonts/source-serif> |

## htmx

- Licence: Zero-Clause BSD, <https://github.com/bigskysoftware/htmx/blob/master/LICENSE>
- Source: <https://github.com/bigskysoftware/htmx>

`go/moja/js/vendor/htmx.min.js` is htmx 2.0.11, unchanged, a part of the Go edition. The Hex package does not hold it.
