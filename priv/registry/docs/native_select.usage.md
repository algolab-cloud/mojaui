## Usage

```heex
<.native_select name="town" prompt="Choose a town" options={["Arusha", "Dodoma", "Mbeya"]} aria-label="Town" />
```

You can also write the options yourself with `native_select_option/1` and `native_select_optgroup/1`.

## Composition

```text
native_select
└── native_select_optgroup
    └── native_select_option
```

## Native select or select

The native select uses the phone's own picker and works with no script. Use `select/1` when options need icons, two lines or a styled list.
