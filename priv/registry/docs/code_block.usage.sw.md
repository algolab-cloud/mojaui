## Matumizi

```heex
<.code_block id="install" code="mix deps.get" title="shell" />
```

## Rangi

Rangi hutengenezwa kwenye seva. Pitisha mistari iliyo tayari, kila mmoja ukiwa orodha ya tokeni `{class, text}`, au kazi inayoitengeneza:

```heex
<.code_block id="run" code={@code} lines={@coloured_lines} />
<.code_block id="run" code={@code} language="elixir" highlight={&MyApp.Code.highlight/2} />
```

## Mistari iliyobadilika

```heex
<.code_block id="change" code={@diff} diff line_numbers start_line={12} />
```

Kila mstari huanza na `+`, `-` au nafasi. Kitufe cha kunakili hunakili toleo jipya, bila alama.

## Maandishi yanayoingia taratibu

```heex
<.code_block id="answer" code={@text} streaming={@writing} max_lines={12} />
```

Ongeza kwenye `@text` yanapofika. Mistari iliyobadilika tu ndiyo hutumwa kwenye ukurasa.

## Ufikikaji

Eneo linalosogea hupokea kitovu, na unakili hutangazwa kwa visoma skrini.
