# M0-04: UI SDK inventory and final classes

Status: proposed by the M0-04 agent, 19 Dec 2026. The supervisor copies the
class column into plan section 4 after Fable's audit; this card does not edit
the plan.

Source of every fact below: `js/node_modules/@ui-sdk/web/custom-elements.json`
and `package.json` at the pinned version `0.1.0-beta.25` (`@ui-sdk/core` is
pinned to the same version), plus the docs inside that package (`docs/`) and
the built code in `dist/` of both packages. `js/test/inventory.test.mjs` reads
the manifest and fails when this record names an element, an event, an entry
point or a size that the pin does not have.

## 1. Entry points

`@ui-sdk/web` exports 61 entry points (its `exports` map, without
`./package.json`). Together they register 366 custom elements.

**Size method.** One file holding `import "<entry>"`, bundled alone with
esbuild 0.28.2 (`--bundle --minify --format=esm --target=es2022`, packages found
through `NODE_PATH`), then gzipped with zlib level 9. An entry that registers
no element (`.`, `./events`, `./agent`, `./observe`, `./history`) is measured as
`export * from "<entry>"`, because a bare import of it is tree-shaken to
nothing. Sizes are for one entry alone: two entries together cost less than the
sum, since they share UI SDK's core (the smallest entry, `./separator`, is
already 18 KB). The numbers agree with the spike (select 82, menu 74,
combobox 85, dialog 60 KB gzipped).

| Entry point | Custom elements it registers | Count | gzip (bytes) | gzip (KB) |
|---|---|---|---|---|
| `@ui-sdk/web` | none (functions and types only) | 0 | 114639 | 114.6 |
| `@ui-sdk/web/accordion` | `ui-accordion` `ui-accordion-item` `ui-accordion-header` `ui-accordion-trigger` `ui-accordion-panel` | 5 | 25526 | 25.5 |
| `@ui-sdk/web/alert-dialog` | `ui-alert-dialog` `ui-alert-dialog-trigger` `ui-alert-dialog-close` `ui-alert-dialog-shortcut` `ui-alert-dialog-backdrop` `ui-alert-dialog-content` `ui-alert-dialog-title` `ui-alert-dialog-description` | 8 | 44199 | 44.2 |
| `@ui-sdk/web/autocomplete` | `ui-autocomplete` `ui-autocomplete-label` `ui-autocomplete-input` `ui-autocomplete-trigger` `ui-autocomplete-clear` `ui-autocomplete-content` `ui-autocomplete-list` `ui-autocomplete-item` `ui-autocomplete-item-text` `ui-autocomplete-item-icon` `ui-autocomplete-group` `ui-autocomplete-group-label` `ui-autocomplete-separator` `ui-autocomplete-empty` `ui-autocomplete-status` `ui-autocomplete-arrow` | 16 | 77081 | 77.1 |
| `@ui-sdk/web/avatar` | `ui-avatar` `ui-avatar-fallback` | 2 | 19581 | 19.6 |
| `@ui-sdk/web/button` | `ui-button` | 1 | 20673 | 20.7 |
| `@ui-sdk/web/calendar` | `ui-calendar` `ui-calendar-heading` `ui-calendar-previous` `ui-calendar-next` `ui-calendar-month-select` `ui-calendar-year-select` `ui-calendar-grid` `ui-calendar-weekdays` `ui-calendar-weekday` `ui-calendar-weeks` `ui-calendar-week` `ui-calendar-day` | 12 | 32674 | 32.7 |
| `@ui-sdk/web/carousel` | `ui-carousel` `ui-carousel-viewport` `ui-carousel-content` `ui-carousel-item` `ui-carousel-previous` `ui-carousel-next` `ui-carousel-play-toggle` `ui-carousel-indicator-group` `ui-carousel-indicator` | 9 | 37387 | 37.4 |
| `@ui-sdk/web/checkbox` | `ui-checkbox` `ui-checkbox-indicator` `ui-checkbox-group` | 3 | 25836 | 25.8 |
| `@ui-sdk/web/collapsible` | `ui-collapsible` `ui-collapsible-trigger` `ui-collapsible-panel` | 3 | 23247 | 23.2 |
| `@ui-sdk/web/color-picker` | `ui-color-picker` `ui-color-picker-area` `ui-color-picker-area-thumb` `ui-color-picker-area-canvas` `ui-color-picker-slider` `ui-color-picker-slider-thumb` `ui-color-picker-input` `ui-color-picker-channel-input` `ui-color-picker-swatch` `ui-color-picker-eye-dropper` `ui-color-picker-swatches` `ui-color-picker-swatch-item` | 12 | 37968 | 38.0 |
| `@ui-sdk/web/combobox` | `ui-combobox` `ui-combobox-label` `ui-combobox-input` `ui-combobox-trigger` `ui-combobox-clear` `ui-combobox-content` `ui-combobox-list` `ui-combobox-item` `ui-combobox-item-indicator` `ui-combobox-item-icon` `ui-combobox-value-icon` `ui-combobox-group` `ui-combobox-group-label` `ui-combobox-separator` `ui-combobox-create` `ui-combobox-empty` `ui-combobox-status` `ui-combobox-chips` `ui-combobox-chip` `ui-combobox-chips-overflow` `ui-combobox-item-text` `ui-combobox-select-all` `ui-combobox-chip-remove` `ui-combobox-arrow` | 24 | 85330 | 85.3 |
| `@ui-sdk/web/command` | `ui-command` `ui-command-input` `ui-command-list` `ui-command-item-text` `ui-command-item` `ui-command-shortcut` `ui-command-page` `ui-command-item-icon` `ui-command-group` `ui-command-group-label` `ui-command-separator` `ui-command-empty` `ui-command-status` | 13 | 40401 | 40.4 |
| `@ui-sdk/web/date-picker` | `ui-date-picker` `ui-date-picker-input` `ui-date-picker-trigger` `ui-date-picker-content` `ui-date-picker-hint` `ui-date-picker-clear` `ui-date-picker-preset` | 7 | 76902 | 76.9 |
| `@ui-sdk/web/date-input` | `ui-date-input` `ui-date-input-segment` | 2 | 30664 | 30.7 |
| `@ui-sdk/web/dialog` | `ui-dialog` `ui-dialog-viewport` `ui-dialog-trigger` `ui-dialog-close` `ui-dialog-shortcut` `ui-dialog-backdrop` `ui-dialog-content` `ui-dialog-title` `ui-dialog-description` | 9 | 59809 | 59.8 |
| `@ui-sdk/web/drawer` | `ui-drawer` `ui-drawer-trigger` `ui-drawer-close` `ui-drawer-shortcut` `ui-drawer-backdrop` `ui-drawer-viewport` `ui-drawer-content` `ui-drawer-handle` `ui-drawer-outlet` `ui-drawer-title` `ui-drawer-description` | 11 | 61247 | 61.2 |
| `@ui-sdk/web/events` | none (functions and types only) | 0 | 35 | 0.0 |
| `@ui-sdk/web/field` | `ui-field` `ui-field-label` `ui-field-description` `ui-field-error` `ui-field-set` `ui-field-legend` `ui-field-group` | 7 | 24088 | 24.1 |
| `@ui-sdk/web/label` | `ui-label` | 1 | 19286 | 19.3 |
| `@ui-sdk/web/file-input` | `ui-file-input` `ui-file-input-trigger` `ui-file-input-dropzone` `ui-file-input-list` `ui-file-input-item` `ui-file-input-item-remove` | 6 | 26697 | 26.7 |
| `@ui-sdk/web/hover-card` | `ui-hover-card` `ui-hover-card-trigger` `ui-hover-card-content` `ui-hover-card-arrow` | 4 | 43689 | 43.7 |
| `@ui-sdk/web/image-cropper` | `ui-image-cropper` `ui-image-cropper-viewport` `ui-image-cropper-image` `ui-image-cropper-selection` `ui-image-cropper-grid` `ui-image-cropper-handle` `ui-image-cropper-zoom` `ui-image-cropper-rotate` `ui-image-cropper-flip` | 9 | 27958 | 28.0 |
| `@ui-sdk/web/input` | `ui-input` `ui-input-group` `ui-input-clear` | 3 | 22422 | 22.4 |
| `@ui-sdk/web/listbox` | `ui-listbox` `ui-listbox-item` `ui-listbox-item-indicator` `ui-listbox-item-icon` `ui-listbox-group` `ui-listbox-group-label` `ui-listbox-separator` | 7 | 36644 | 36.6 |
| `@ui-sdk/web/tree` | `ui-tree` `ui-tree-item` `ui-tree-item-label` `ui-tree-item-indicator` `ui-tree-item-checkbox` `ui-tree-group` | 6 | 36529 | 36.5 |
| `@ui-sdk/web/agent` | none (functions and types only) | 0 | 25106 | 25.1 |
| `@ui-sdk/web/observe` | none (functions and types only) | 0 | 4476 | 4.5 |
| `@ui-sdk/web/history` | none (functions and types only) | 0 | 6057 | 6.1 |
| `@ui-sdk/web/menu` | `ui-menu` `ui-menu-sub` `ui-menu-trigger` `ui-menu-context-trigger` `ui-menu-content` `ui-menu-sub-content` `ui-menu-sub-trigger` `ui-menu-item` `ui-menu-checkbox-item` `ui-menu-radio-group` `ui-menu-radio-item` `ui-menu-item-indicator` `ui-menu-group` `ui-menu-group-label` `ui-menu-separator` `ui-menu-shortcut` `ui-menu-item-icon` `ui-menu-arrow` | 18 | 74411 | 74.4 |
| `@ui-sdk/web/menubar` | `ui-menubar` | 1 | 23447 | 23.4 |
| `@ui-sdk/web/meter` | `ui-meter` `ui-meter-track` `ui-meter-indicator` `ui-meter-label` `ui-meter-value` | 5 | 19640 | 19.6 |
| `@ui-sdk/web/navigation-menu` | `ui-navigation-menu` `ui-navigation-menu-list` `ui-navigation-menu-item` `ui-navigation-menu-trigger` `ui-navigation-menu-content` `ui-navigation-menu-link` `ui-navigation-menu-link-icon` `ui-navigation-menu-viewport` `ui-navigation-menu-indicator` | 9 | 47648 | 47.6 |
| `@ui-sdk/web/number-input` | `ui-number-input` `ui-number-input-group` `ui-number-input-control` `ui-number-input-increment` `ui-number-input-decrement` `ui-number-input-scrub-area` `ui-number-input-scrub-area-cursor` | 7 | 29341 | 29.3 |
| `@ui-sdk/web/otp-input` | `ui-otp-input` `ui-otp-input-control` `ui-otp-input-group` `ui-otp-input-slot` `ui-otp-input-separator` | 5 | 24335 | 24.3 |
| `@ui-sdk/web/overlays` | `ui-overlay-host` | 1 | 55859 | 55.9 |
| `@ui-sdk/web/pagination` | `ui-pagination` `ui-pagination-list` `ui-pagination-item` `ui-pagination-link` `ui-pagination-previous` `ui-pagination-next` `ui-pagination-first` `ui-pagination-last` `ui-pagination-ellipsis` | 9 | 21744 | 21.7 |
| `@ui-sdk/web/password-input` | `ui-password-input` `ui-password-input-toggle` | 2 | 22680 | 22.7 |
| `@ui-sdk/web/popover` | `ui-popover` `ui-popover-trigger` `ui-popover-close` `ui-popover-shortcut` `ui-popover-content` `ui-popover-title` `ui-popover-description` `ui-popover-arrow` | 8 | 63660 | 63.7 |
| `@ui-sdk/web/preferences` | `ui-preferences` | 1 | 495 | 0.5 |
| `@ui-sdk/web/progress` | `ui-progress` `ui-progress-track` `ui-progress-indicator` `ui-progress-label` `ui-progress-value` | 5 | 19754 | 19.8 |
| `@ui-sdk/web/radio` | `ui-radio-group` `ui-radio` `ui-radio-indicator` | 3 | 28604 | 28.6 |
| `@ui-sdk/web/rating` | `ui-rating` `ui-rating-item` `ui-rating-radio` | 3 | 28589 | 28.6 |
| `@ui-sdk/web/resizable` | `ui-resizable` `ui-resizable-panel` `ui-resizable-handle` | 3 | 29672 | 29.7 |
| `@ui-sdk/web/scroll-area` | `ui-scroll-area` `ui-scroll-area-viewport` `ui-scroll-area-content` `ui-scroll-area-scrollbar` `ui-scroll-area-thumb` `ui-scroll-area-corner` `ui-scroll-area-scroll-to-end` | 7 | 26437 | 26.4 |
| `@ui-sdk/web/select` | `ui-select` `ui-select-label` `ui-select-trigger` `ui-select-value` `ui-select-clear` `ui-select-content` `ui-select-list` `ui-select-input` `ui-select-empty` `ui-select-status` `ui-select-item-text` `ui-select-select-all` `ui-select-item` `ui-select-item-indicator` `ui-select-item-icon` `ui-select-value-icon` `ui-select-group` `ui-select-group-label` `ui-select-separator` `ui-select-arrow` `ui-select-scroll-up-arrow` `ui-select-scroll-down-arrow` | 22 | 82239 | 82.2 |
| `@ui-sdk/web/segmented-control` | `ui-segmented-control` `ui-segmented-control-item` `ui-segmented-control-indicator` | 3 | 28892 | 28.9 |
| `@ui-sdk/web/separator` | `ui-separator` | 1 | 18221 | 18.2 |
| `@ui-sdk/web/slider` | `ui-slider` `ui-slider-control` `ui-slider-track` `ui-slider-indicator` `ui-slider-thumb` `ui-slider-thumb-input` `ui-slider-value` | 7 | 29176 | 29.2 |
| `@ui-sdk/web/switch` | `ui-switch` `ui-switch-thumb` | 2 | 21879 | 21.9 |
| `@ui-sdk/web/tabs` | `ui-tabs` `ui-tabs-list` `ui-tabs-tab` `ui-tabs-tab-icon` `ui-tabs-indicator` `ui-tabs-panel` | 6 | 30351 | 30.4 |
| `@ui-sdk/web/textarea` | `ui-textarea` | 1 | 21581 | 21.6 |
| `@ui-sdk/web/time-input` | `ui-time-input` `ui-time-input-segment` | 2 | 30678 | 30.7 |
| `@ui-sdk/web/timeline` | `ui-timeline` `ui-timeline-item` `ui-timeline-marker` `ui-timeline-connector` `ui-timeline-time` `ui-timeline-title` `ui-timeline-description` | 7 | 23830 | 23.8 |
| `@ui-sdk/web/toast` | `ui-toast-region` `ui-toast` `ui-toast-title` `ui-toast-description` `ui-toast-progress` `ui-toast-action` `ui-toast-close` | 7 | 36268 | 36.3 |
| `@ui-sdk/web/toggle` | `ui-toggle` `ui-toggle-icon` `ui-toggle-group` | 3 | 26104 | 26.1 |
| `@ui-sdk/web/token-input` | `ui-token-input` `ui-token-input-editor` `ui-token-input-token` `ui-token-input-token-remove` | 4 | 30506 | 30.5 |
| `@ui-sdk/web/toolbar` | `ui-toolbar` `ui-toolbar-button` `ui-toolbar-input` `ui-toolbar-link` `ui-toolbar-group` `ui-toolbar-separator` | 6 | 24258 | 24.3 |
| `@ui-sdk/web/tooltip` | `ui-tooltip` `ui-tooltip-trigger` `ui-tooltip-content` `ui-tooltip-arrow` `ui-tooltip-shortcut` | 5 | 46227 | 46.2 |
| `@ui-sdk/web/trigger-menu` | `ui-trigger-menu` `ui-trigger-menu-input` `ui-trigger-menu-content` `ui-trigger-menu-list` `ui-trigger-menu-item` `ui-trigger-menu-item-icon` `ui-trigger-menu-group` `ui-trigger-menu-group-label` `ui-trigger-menu-separator` `ui-trigger-menu-empty` `ui-trigger-menu-status` `ui-trigger-menu-hint` | 12 | 61420 | 61.4 |
| `@ui-sdk/web/waterfall` | `ui-waterfall` `ui-waterfall-header-row` `ui-waterfall-column-header` `ui-waterfall-axis` `ui-waterfall-tick` `ui-waterfall-mark` `ui-waterfall-row` `ui-waterfall-row-header` `ui-waterfall-indicator` `ui-waterfall-cell` `ui-waterfall-bar` | 11 | 29700 | 29.7 |

Notes on entries:

- The bare entry `@ui-sdk/web` registers nothing: it re-exports controllers
  and helpers (114.6 KB gzipped as `export *`). mojaui never imports it.
- The entry `./overlays` registers only `ui-overlay-host`, but its bundle also
  carries the alert-dialog and toast elements (it renders what `toast()` and
  `confirm()` open). mojaui does not use it.
- The calendar parts are also defined by the `./date-picker` entry (UI SDK's
  docs, `date-picker.md`). A date picker therefore needs no second import.
- `./menubar` registers `ui-menubar` only. Its menus are `ui-menu` elements, so
  the menubar component imports both `./menubar` and `./menu`.
- `./command` registers the list, not a popup. A command palette is
  `ui-dialog` around `ui-command`: two imports.
- `./preferences` (495 bytes) and `./button` are not needed by any component.

## 2. The 60 components and their final classes

Rule (plan 4): a component is class C only if it needs a focus trap, roving
focus or typeahead, top-layer positioning with collision handling, or layered
dismissal (Escape, click outside). Otherwise it is A, or B if it only keeps
some local state. The rule decides the class. That UI SDK ships an element for
a component is not a reason to make it class C: a component stays A or B when
it needs none of the four.

Columns: "Plan" is the provisional class in plan 4.1. "Final" is this
record's proposal. "UI SDK elements" names the root and the parts the
component would render (not every part of every widget). "Imports" are the
`@ui-sdk/web` entry points the component's JavaScript needs.

| Component | Plan | Final | UI SDK elements | Imports | Notes |
|---|---|---|---|---|---|
| accordion | A | **A** | none | none | `<details name>` does it. UI SDK has `ui-accordion`; not used. |
| alert | A | **A** | none | none |  |
| alert-dialog | C | **C** | `ui-alert-dialog` `ui-alert-dialog-trigger` `ui-alert-dialog-close` `ui-alert-dialog-backdrop` `ui-alert-dialog-content` `ui-alert-dialog-title` `ui-alert-dialog-description` | `@ui-sdk/web/alert-dialog` | No `presentation` attribute. |
| aspect-ratio | A | **A** | none | none |  |
| avatar | A | **A** | none | none | UI SDK has `ui-avatar` (image load status); not needed. |
| badge | A | **A** | none | none |  |
| breadcrumb | A | **A** | none | none |  |
| button | A | **A** | none | none | UI SDK has `ui-button` (pending state); the loading state stays ours. |
| button-group | A | **A** | none | none |  |
| calendar | C | **C** | `ui-calendar` `ui-calendar-heading` `ui-calendar-previous` `ui-calendar-next` `ui-calendar-month-select` `ui-calendar-year-select` `ui-calendar-grid` `ui-calendar-weekdays` `ui-calendar-weekday` `ui-calendar-weeks` `ui-calendar-week` `ui-calendar-day` | `@ui-sdk/web/calendar` | A real month grid ships: answer 3a. |
| card | A | **A** | none | none |  |
| carousel | B | **B** | none | none | UI SDK has `ui-carousel` (37.4 KB gz); no C trigger, so our own scroll-snap hook stays the plan. |
| chart | B | **B** | none | none | Host adds `echarts`. |
| checkbox | A | **A** | none | none | Native input. UI SDK has `ui-checkbox`; not used. |
| collapsible | A | **A** | none | none | `<details>`. |
| combobox | C | **C** | `ui-combobox` `ui-combobox-label` `ui-combobox-input` `ui-combobox-trigger` `ui-combobox-clear` `ui-combobox-content` `ui-combobox-list` `ui-combobox-item` `ui-combobox-item-indicator` `ui-combobox-group` `ui-combobox-group-label` `ui-combobox-separator` `ui-combobox-empty` `ui-combobox-status` `ui-combobox-chips` `ui-combobox-chip` `ui-combobox-chip-remove` `ui-combobox-create` | `@ui-sdk/web/combobox` | `items` and `status` are properties (M0-03). |
| command | C | **C** | `ui-command` `ui-command-input` `ui-command-list` `ui-command-item` `ui-command-item-text` `ui-command-shortcut` `ui-command-group` `ui-command-group-label` `ui-command-separator` `ui-command-empty` `ui-command-status` `ui-command-page` | `@ui-sdk/web/command` `@ui-sdk/web/dialog` | `ui-command` is the list only. The dialog around it is `ui-dialog`. |
| context-menu | C | **C** | `ui-menu` `ui-menu-context-trigger` `ui-menu-content` `ui-menu-item` `ui-menu-checkbox-item` `ui-menu-radio-group` `ui-menu-radio-item` `ui-menu-sub` `ui-menu-sub-trigger` `ui-menu-sub-content` `ui-menu-separator` | `@ui-sdk/web/menu` | Right-click and long-press come from `ui-menu-context-trigger`. |
| data-table | A | **A** | none | none |  |
| date-picker | C | **C** | `ui-date-picker` `ui-date-picker-input` `ui-date-picker-trigger` `ui-date-picker-content` `ui-date-picker-hint` `ui-date-picker-clear` `ui-calendar-heading` `ui-calendar-previous` `ui-calendar-next` `ui-calendar-grid` `ui-calendar-day` | `@ui-sdk/web/date-picker` | The `date-picker` entry also defines every calendar part (UI SDK's docs, `date-picker.md`). |
| dialog | C | **C** | `ui-dialog` `ui-dialog-trigger` `ui-dialog-close` `ui-dialog-backdrop` `ui-dialog-viewport` `ui-dialog-content` `ui-dialog-title` `ui-dialog-description` | `@ui-sdk/web/dialog` | `modal` is `true` or `"trap-focus"`. |
| drawer | C | **C** | `ui-drawer` `ui-drawer-trigger` `ui-drawer-close` `ui-drawer-backdrop` `ui-drawer-viewport` `ui-drawer-content` `ui-drawer-handle` `ui-drawer-title` `ui-drawer-description` | `@ui-sdk/web/drawer` | `side="bottom"` (the default). |
| dropdown-menu | C | **C** | `ui-menu` `ui-menu-trigger` `ui-menu-content` `ui-menu-item` `ui-menu-checkbox-item` `ui-menu-radio-group` `ui-menu-radio-item` `ui-menu-item-indicator` `ui-menu-group` `ui-menu-group-label` `ui-menu-separator` `ui-menu-shortcut` `ui-menu-sub` `ui-menu-sub-trigger` `ui-menu-sub-content` | `@ui-sdk/web/menu` | Sub-menus, checkbox and radio items ship: answer 3f. |
| empty | A | **A** | none | none |  |
| field | A | **A** | none | none | UI SDK has `ui-field`; ours is plain HEEx with `aria-describedby`. |
| form | A | **A** | none | none | A docs page. |
| hover-card | C | **C** | `ui-hover-card` `ui-hover-card-trigger` `ui-hover-card-content` `ui-hover-card-arrow` | `@ui-sdk/web/hover-card` |  |
| input | A | **A** | none | none | UI SDK has `ui-input`; not used. |
| input-group | A | **A** | none | none |  |
| input-otp | B | **B** | none | none | UI SDK has `ui-otp-input` (24.3 KB gz); no C trigger, so our own hook stays the plan. |
| item | A | **A** | none | none |  |
| kbd | A | **A** | none | none |  |
| label | A | **A** | none | none | UI SDK has `ui-label`; not used. |
| menubar | C | **C** | `ui-menubar` `ui-menu` `ui-menu-trigger` `ui-menu-content` `ui-menu-item` `ui-menu-checkbox-item` `ui-menu-sub` | `@ui-sdk/web/menubar` `@ui-sdk/web/menu` | A menubar is `ui-menubar` around several `ui-menu`: answer 3b. |
| native-select | A | **A** | none | none |  |
| navigation-menu | C | **C** | `ui-navigation-menu` `ui-navigation-menu-list` `ui-navigation-menu-item` `ui-navigation-menu-trigger` `ui-navigation-menu-content` `ui-navigation-menu-link` `ui-navigation-menu-viewport` `ui-navigation-menu-indicator` | `@ui-sdk/web/navigation-menu` | Disclosure-navigation pattern: answer 3c. |
| pagination | A | **A** | none | none | UI SDK has `ui-pagination`; ours is `<nav>` with links. |
| popover | C | **C** | `ui-popover` `ui-popover-trigger` `ui-popover-close` `ui-popover-content` `ui-popover-title` `ui-popover-description` `ui-popover-arrow` | `@ui-sdk/web/popover` |  |
| progress | A | **A** | none | none | UI SDK has `ui-progress`; not used. |
| radio-group | A | **A** | none | none | Native radios give arrow keys. |
| resizable | B | **B** | none | none | UI SDK has `ui-resizable` (29.7 KB gz); no C trigger, so our own hook stays the plan. See the open item. |
| scroll-area | A | **A** | none | none | CSS only. |
| select | C | **C** | `ui-select` `ui-select-trigger` `ui-select-value` `ui-select-content` `ui-select-list` `ui-select-input` `ui-select-empty` `ui-select-status` `ui-select-item` `ui-select-item-indicator` `ui-select-group` `ui-select-group-label` `ui-select-separator` | `@ui-sdk/web/select` | Leaf strategy, proven by the spike. |
| separator | A | **A** | none | none |  |
| sheet | C | **C** | `ui-drawer` `ui-drawer-trigger` `ui-drawer-close` `ui-drawer-backdrop` `ui-drawer-viewport` `ui-drawer-content` `ui-drawer-title` `ui-drawer-description` | `@ui-sdk/web/drawer` | `side` takes `left`, `right`, `top`, `bottom`, `start`, `end`. A drawer can be dragged; see the open item. |
| sidebar | B | **B** | none | none | Mobile panel is `sheet`. |
| skeleton | A | **A** | none | none |  |
| slider | A | **A** | none | none | Native range input. |
| sonner | B | **B** | none | none | UI SDK has `ui-toast-region` and `ui-overlay-host`; our toast follows LiveView flash instead. |
| spinner | A | **A** | none | none |  |
| switch | A | **A** | none | none | Native checkbox with `role="switch"`. |
| table | A | **A** | none | none |  |
| tabs | C | **C** | `ui-tabs` `ui-tabs-list` `ui-tabs-tab` `ui-tabs-panel` `ui-tabs-indicator` | `@ui-sdk/web/tabs` | `activation` is `automatic` or `manual`. |
| textarea | A | **A** | none | none |  |
| toggle | A | **A** | none | none | `aria-pressed` button. |
| toggle-group | C | **C** | `ui-toggle-group` `ui-toggle` | `@ui-sdk/web/toggle` | Plan 4.1 names `ui-segmented-control`; `ui-toggle-group` fits better (answer 3g). One tab stop, arrow keys. |
| tooltip | C | **C** | `ui-tooltip` `ui-tooltip-trigger` `ui-tooltip-content` `ui-tooltip-arrow` | `@ui-sdk/web/tooltip` |  |
| typography | A | **A** | none | none |  |
| icon | A | **A** | none | none |  |
| number-input | B | **B** | none | none | UI SDK has `ui-number-input` (29.3 KB gz); no C trigger, so our own hook stays the plan. |

**Totals: A = 35, B = 7, C = 18, total = 60.**

**Changes from the plan's provisional classes: none: all 60 final classes equal the provisional ones.**

Why nothing moved. Every class C component needs at least one of the four
things in the rule (focus trap: dialog, alert-dialog, drawer, sheet, command in
a dialog; roving focus or typeahead: select, combobox, command, menus, tabs,
toggle-group, calendar, navigation-menu, menubar; top-layer positioning with
collision: popover, tooltip, hover-card, select, menus, date-picker; layered
dismissal: all popups). UI SDK also ships an element for 19 components that
stay A or B, because none of the four applies: accordion, avatar, button,
carousel, checkbox, collapsible, field, input, input-otp, label, number-input,
pagination, progress, resizable, scroll-area (`ui-scroll-area`), slider
(`ui-slider`), switch (`ui-switch`), textarea (`ui-textarea`) and sonner. No
UI SDK widget exists for the other class A and B components.

Open item for the supervisor, not a class change: carousel, input-otp,
number-input and resizable are class B because our own hook is the plan. UI SDK
has finished widgets for all four (`ui-carousel` 37.4 KB, `ui-otp-input` 24.3 KB,
`ui-number-input` 29.3 KB, `ui-resizable` 29.7 KB gzipped, each alone). Using
them would make these components class C by definition (they would render
`<ui-*>`), at the weight shown, and would save writing four hooks. The rule
above says they do not need to be C, so they stay B here.

## 3. Answers to the plan's open items

### 3a. Calendar grid (calendar, date-picker)

Yes. `ui-calendar` (entry `./calendar`, 12 elements) renders a month grid with
`role="grid"`, weekday headers, a heading, Previous and Next, optional month
and year selects, `min`, `max`, `unavailable`, `mode` (`single`, `multiple`,
`range`), `week-starts-on`, `locale`, `weekday-format`, `month-format`,
`show-outside-days` and `fixed-weeks`. `ui-date-picker` (entry `./date-picker`)
adds an input, a trigger, a hint, a clear button, presets and a popup that holds
the same calendar parts. Calendar is class C and date-picker is class C. Costs:
`./calendar` 32.7 KB, `./date-picker` 76.9 KB gzipped (the larger one already
contains the calendar).

### 3b. Menubar

Yes. `ui-menubar` (entry `./menubar`) makes one tab stop and arrow-key travel
between the `ui-menu` elements placed inside it ("Each Menu joins its
surrounding Menubar automatically. There are no separate menubar trigger or
item components."). It has `orientation`, `loop`, `disabled` and `modal`, and
no events of its own. Menubar is class C; no fallback row of dropdowns is
needed.

### 3c. Navigation menu

Yes. `ui-navigation-menu` (entry `./navigation-menu`, 47.6 KB gzipped) follows
the APG disclosure-navigation pattern: triggers open panels of ordinary links,
with an optional shared viewport and indicator. Its parts wrap our own
`<button>` and `<a>`, so `navigate` and `patch` links work as they are.
Navigation-menu is class C.

### 3d. Which elements accept `presentation="auto"`

Accept `presentation="auto"`: `ui-autocomplete`, `ui-combobox`, `ui-date-picker`, `ui-dialog`, `ui-menu`, `ui-popover`, `ui-select`.

For six of them the values are `popover` (default), `sheet` and `auto`. For
`ui-dialog` they are `dialog` (default), `sheet` and `auto`. `sheet` slides the
popup up from the bottom of the screen. `auto` does that on small touch
screens. It is decided each time the popup opens, and the server renders the
default (`popover` or `dialog`) for `auto`. Not accepted: `ui-alert-dialog`,
`ui-drawer` (it is a sheet already), `ui-hover-card`, `ui-tooltip`,
`ui-command`, `ui-menubar` and `ui-navigation-menu`. A context menu and a menu
inside a menubar stay popovers.

Proposal for plan 5: shadcn's popups are not sheets on touch screens, so
mojaui's default is `popover` and a component exposes `presentation` only as an
opt-in attribute.

### 3e. Event names for value change and open change

DOM events named after the callback, lowercase. They fire on the element whose
state changed, **do not bubble** (but are `composed`), and carry
`event.detail = {value, reason, event, source}`. They are requests: they fire
before the state changes and `event.preventDefault()` cancels the change, so
`detail.value` is the requested value. Setting a property or attribute from
script fires nothing (this is why a server write is never echoed). Because they
do not bubble, `runtime.js` listens once per event name on `window` in the
capture phase and reads `event.target`.

| Element | Value event | Open event | Other events used or worth knowing |
|---|---|---|---|
| `ui-select` | `valuechange` | `openchange` | `querychange`, `loadmore`, `highlight`, `dismissattempt` |
| `ui-combobox` | `valuechange` | `openchange` | `querychange` (server search), `loadmore`, `highlight` |
| `ui-command` | `valuechange` (the highlight, not a choice) | none (not a popup) | `action` (a command ran, `detail.value`), `querychange`, `pageschange` |
| `ui-command-item` | none | none | `select` |
| `ui-menu` | none | `openchange` | `action` (any plain item, `detail.value`), `dismissattempt` |
| `ui-menu-item` | none | none | `select` |
| `ui-menu-checkbox-item` | `checkedchange` | none | none |
| `ui-menu-radio-group` | `valuechange` | none | none |
| `ui-menubar` | none | none | none (the menus inside it fire their own events) |
| `ui-popover` | none | `openchange` | `dismissattempt`, `openchangecomplete` |
| `ui-dialog` | none | `openchange` | `dismissattempt`, `openchangecomplete` |
| `ui-alert-dialog` | none | `openchange` | `dismissattempt` |
| `ui-alert-dialog-close` | none | none | `action` |
| `ui-drawer` | none | `openchange` | `snappointchange`, `dismissattempt` |
| `ui-tooltip` | none | `openchange` | `openchangecomplete` |
| `ui-hover-card` | none | `openchange` | `openchangecomplete` |
| `ui-tabs` | `valuechange` | none | none |
| `ui-toggle` | `pressedchange` | none | none |
| `ui-toggle-group` | `valuechange` | none | none |
| `ui-navigation-menu` | `valuechange` (the open item, `null` when closed) | none | `openchangecomplete` |
| `ui-calendar` | `valuechange` | none | `monthchange`, `focusedchange` |
| `ui-date-picker` | `valuechange` | `openchange` | `monthchange`, `dismissattempt` |

For `runtime.js` (M1-02): `moja:change` comes from `valuechange`,
`checkedchange` and `pressedchange`; `moja:open-change` from `openchange`
(a navigation menu has none, so its `valuechange` is its open state). A
form-associated control also fires native `input` and `change` on a user
change, which is what `phx-change` hears (the spike checked this for select;
each class C form control repeats the check in its own card).

### 3f. Menu: sub-menus, checkbox items, radio items

All three. `ui-menu-sub` with `ui-menu-sub-trigger` and `ui-menu-sub-content`
(nested to any depth); `ui-menu-checkbox-item` (`checkedchange`);
`ui-menu-radio-group` with `ui-menu-radio-item` (`valuechange`);
`ui-menu-item-indicator` for the tick; `ui-menu-group`, `ui-menu-group-label`,
`ui-menu-separator`, `ui-menu-shortcut`, `ui-menu-item-icon`. A right-click and
long-press trigger is `ui-menu-context-trigger`. Items run pending (`waitUntil`)
when an `action` handler returns a Promise. So dropdown-menu, context-menu and
the menu sub-items in M3-05 need no custom code.

### 3g. Toggle group: which element

Plan 4.1 says "UI SDK `segmented-control`". `ui-toggle-group` (entry `./toggle`,
26.1 KB) is the better match for shadcn's toggle-group: toggles that share one
value, `multiple`, `deselectable`, `orientation`, `loop`, one tab stop and arrow
keys between them. `ui-segmented-control` (28.9 KB) is a single-choice,
form-associated radio-like control with a sliding indicator. Use
`ui-toggle-group` for the toggle-group component. `ui-segmented-control` stays
available for the data component `segmented` (plan 4.2), which is class A.

### 3h. Other findings the later cards need

- **`container`** attribute: every popup root (`ui-select`, `ui-menu`,
  `ui-popover`, `ui-dialog`, `ui-alert-dialog`, `ui-drawer`, `ui-tooltip`,
  `ui-hover-card`, `ui-date-picker`, `ui-combobox`, `ui-navigation-menu`)
  accepts a CSS selector that renders its popup into another element. It is
  relevant to the container strategy (M0-01) and costs nothing to know.
- **Sheet = `ui-drawer`.** Only `ui-drawer` has `side` (`left`, `right`, `top`,
  `bottom`, `start`, `end`); `ui-dialog` with `presentation="sheet"` slides only
  from the bottom. A drawer is draggable (`driver`, `snap-points`) and there is
  no attribute that turns dragging off. Shadcn's side sheet does not drag.
  M3-02 must check that a left or right drawer behaves as a plain side sheet
  (square, flush, no drag-to-dismiss that surprises a mouse user), and fall
  back to `ui-dialog` styled as a side panel if it does not.
- **Server-rendered locale.** The calendar, date picker, meter, progress and
  slider format with `Intl` in the page's `lang`, but "the initial server and
  client render use English" until the element mounts. Always pass `locale`
  (and `week-starts-on="1"` for `sw`) as attributes.
- **Names are required.** UI SDK warns in the console when a trigger, a search
  field or a progress bar has no accessible name. A component that can render
  with no visible text takes a required `label` (plan 5.1).
- **Lists.** `items` and `status` are properties, not attributes (the
  combobox protocol of M0-03 writes them). `filter="false"` turns off
  client-side filtering for server search.

## 4. Strings the widgets render by themselves (English)

Each must come from `dgettext("moja_ui", …)` (plan 5.5). "None" means the
widget renders no text of its own.

| Widget | English string | Where it appears | How to pass the translation |
|---|---|---|---|
| `ui-button`, `ui-alert-dialog`, `ui-combobox`, `ui-command`, `ui-dialog`, `ui-drawer`, `ui-menu`, `ui-menu-sub`, `ui-toast-region` | "Loading" | Spoken once an action returned a Promise and has run for a second (attribute default of `pending-announcement`) | Attribute `pending-announcement`. An empty string turns it off. LiveView actions do not return Promises, so it is rarely spoken, but the attribute is still written |
| `ui-select`, `ui-combobox`, `ui-command` | "Loading", "No results", "1 result", "N results", and "{label} removed" (combobox chips) | Live-region announcement after typing pauses, when the widget has no status part (`describeList` in `@ui-sdk/core`) | The `announcement` property (a function, no attribute exists), set by `runtime.js` from message templates carried in data attributes; or a status part (`ui-select-status`, `ui-combobox-status`, `ui-command-status`) whose text we write. M1-02 and M1-07 must do one of them |
| `ui-select-empty`, `ui-combobox-empty`, `ui-command-empty` | none | The empty part shows what we put inside it | `dgettext` content |
| `ui-select` | none | `placeholder` has no default | Attribute `placeholder` |
| `ui-select-value` | "{N} more" and English list joining ("Apple, Banana and 2 more") | With `multiple`, once labels pass `max-labels` | The `getMoreLabel` property, set by `runtime.js`; without it the list is joined in English |
| `ui-combobox-create` | "Create “{query}”" | Only when its `text` attribute is set | Do not set `text`; write the part's content ourselves |
| `ui-combobox-chip-remove` | "Remove {label}" (an `aria-label`) | Only on chips UI SDK generates from `items` | Render the chips in HEEx, each with its own `aria-label` (M3-03 checks this) |
| `ui-calendar-previous`, `ui-calendar-next` | "Previous month", "Next month" (`aria-label`) | The two navigation buttons, also inside a date picker | Write `aria-label` on their buttons (UI SDK's docs say to) |
| `ui-calendar-month-select`, `ui-calendar-year-select` | "Month", "Year" (`aria-label`) | Only when the month and year selects are rendered | Not documented as overridable. M3-08 renders the plain label layout (no selects) first, as shadcn's calendar does |
| `ui-calendar`, `ui-date-picker` | month names, weekday names, day labels | Heading, headers, each day's `aria-label` | Not English strings: formatted by `Intl` from the `locale` attribute |
| `ui-date-picker` | "Choose date", "Choose dates" (the trigger's `aria-label`, followed by ", {date}" or ", {start} to {end}"; the popup has the same) | Trigger and popup | `aria-label` on `ui-date-picker-trigger` and `ui-date-picker-content` (UI SDK's docs say to) |
| `ui-date-picker` | "Enter a valid date.", "This date isn't available.", "Value must be {bound} or later." | Form validity messages of the input | No attribute found. M3-08 must show how they are replaced (a `ui-field-error` of ours from the server) or record it as a known English leftover |
| `ui-drawer-handle` | none | The handle needs a name | `aria-label` on its button |
| `ui-popover-trigger`, `ui-dialog-trigger`, `ui-tooltip-trigger`, `ui-hover-card-trigger`, `ui-menu-trigger`, `ui-select-trigger`, `ui-select-input`, `ui-command-input`, `ui-combobox-input` | none | They bind our own button or input; UI SDK only warns in the console when it has no accessible name | A visible label, or `aria-label` from `dgettext` |
| `ui-toast-region` | "Notifications" (`aria-label`, while toasts show) | The landmark | Not used (sonner is class B); written here for completeness |
| `ui-overlay-host` | "Cancel", "Continue" | `confirm()` buttons | Not used |
| `ui-meter`, `ui-progress`, `ui-slider`, `ui-number-input` | formatted numbers | Value text | `Intl` from the `locale` attribute, not strings |
| `ui-tabs`, `ui-toggle-group`, `ui-toggle`, `ui-navigation-menu`, `ui-menubar`, `ui-alert-dialog-title` | none | No built-in text | Nothing to pass |
| `ui-carousel` | "carousel", "slide", "{n} of {total}" | Not used: carousel is class B | Written for the day it is reconsidered (`aria-roledescription` and `aria-label`) |

## 5. How to check this record again

```
cd js && node --test test/inventory.test.mjs
```

The test checks: every `ui-…` tag in backticks in this file exists in the
manifest; the entry table is the package's `exports` map, with each entry's
elements; every gzipped size within 3% of a fresh esbuild build; the component
table has the 60 plan names with classes and the totals above; each event in
section 3e exists on its element; the `presentation="auto"` list in 3d is the
manifest's. Bumping the pin changes the manifest, so the test names what
moved.
