## Matumizi

```heex
<.native_select name="town" prompt="Chagua mji" options={["Arusha", "Dodoma", "Mbeya"]} aria-label="Mji" />
```

Unaweza pia kuandika chaguo mwenyewe kwa `native_select_option/1` na `native_select_optgroup/1`.

## Muundo

```text
native_select
└── native_select_optgroup
    └── native_select_option
```

## Native select au select

Native select inatumia kichaguzi cha simu chenyewe na inafanya kazi bila hati. Tumia `select/1` chaguo zinapohitaji aikoni, mistari miwili au orodha yenye mtindo.
