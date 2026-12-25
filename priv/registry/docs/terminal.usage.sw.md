## Matumizi

```heex
<.trace>
  <.trace_step id="run" icon="terminal" status="running" title="Anaendesha mix test" open>
    <.code_block
      id="run-output"
      title="mix test"
      icon="terminal"
      code={@output}
      streaming={@running}
      max_lines={12}
    />
  </.trace_step>
</.trace>
```

Tuma matokeo kwa vipande, mara kumi hivi kwa sekunde na si zaidi, wala si kwa kila mstari. Weka kwenye ukurasa mistari mia chache ya mwisho.

Rangi zinazoandikwa na amri huja kama misimbo. Iondoe, la sivyo itaonekana kama maandishi.

## Muundo

```text
trace
└── trace_step
    └── code_block
```

## Ufikikaji

Matokeo hayatangazwi yanapokuja. Kichwa husema kama amri inaendelea, imekamilika au imeshindwa.
