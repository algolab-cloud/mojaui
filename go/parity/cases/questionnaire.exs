defmodule Parity.Cases.Questionnaire do
  use Parity.Cases
  import MojaUI.Components.Questionnaire

  def cases do
    assigns = %{
      empty: to_form(%{}, as: "q"),
      filled: to_form(%{"role" => "dev", "tools" => ["git"], "notes" => "Hi"}, as: "q"),
      invalid: to_form(%{"role" => ""}, as: "q", errors: [role: "Pick one"])
    }

    [
      {"step 1 required",
       ~H"""
       <.questionnaire id="qu" for={@empty} step={1} on_change="c" on_step="s" on_submit="go">
         <:question
           field={:role}
           title="Role?"
           options={[%{label: "Dev", value: "dev", description: "Writes code"}]}
           required
         />
         <:question
           field={:tools}
           type="multiple"
           title="Tools?"
           description="Pick any"
           options={[{"Git", "git"}]}
         />
         <:question field={:notes} type="text" title="Notes?" placeholder="Write…" />
       </.questionnaire>
       """},
      {"step 2 bar animate",
       ~H"""
       <.questionnaire
         id="qu"
         for={@filled}
         step={2}
         progress="bar"
         animate
         on_change="c"
         on_step="s"
         on_submit="go"
         class="max-w-sm"
       >
         <:question field={:role} title="Role?" options={[{"Dev", "dev"}]} required />
         <:question
           field={:tools}
           type="multiple"
           title="Tools?"
           description="Pick any"
           options={[{"Git", "git"}, {"Vim", "vim"}]}
         />
         <:question field={:notes} type="text" title="Notes?" placeholder="Write…" />
       </.questionnaire>
       """},
      {"last step custom submit",
       ~H"""
       <.questionnaire
         id="qu"
         for={@filled}
         step={3}
         submit_label="Finish"
         on_change="c"
         on_step="s"
         on_submit="go"
       >
         <:question field={:role} title="Role?" options={[{"Dev", "dev"}]} />
         <:question field={:tools} type="multiple" title="Tools?" options={[{"Git", "git"}]} />
         <:question field={:notes} type="text" title="Notes?" placeholder="Write…" />
       </.questionnaire>
       """},
      {"with error",
       ~H"""
       <.questionnaire id="qu" for={@invalid} step={1} on_change="c" on_step="s" on_submit="go">
         <:question field={:role} title="Role?" options={[{"Dev", "dev"}]} required />
       </.questionnaire>
       """}
    ]
  end
end
