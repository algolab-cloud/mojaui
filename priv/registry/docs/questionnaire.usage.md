## Usage

The server owns the step: `on_step` asks for another one and `on_submit` receives all the answers.

```heex
<.questionnaire id="setup" for={@form} step={@step} on_change="change" on_step="step" on_submit="save">
  <:question field={:role} title="What do you work on?" options={[{"Design", "design"}]} required />
  <:question field={:notes} type="text" title="Anything else?" />
</.questionnaire>
```

## Composition

```text
questionnaire
└── question (field, title, description, type, options)
```

## Checking answers

Check the current answer when `on_step` arrives. To stop the person, keep the step and put an error on the form.
