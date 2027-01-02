defmodule Parity.Cases.AppWelcome do
  use Parity.Cases
  import MojaUI.Components.AppWelcome
  import MojaUI.Components.Button

  def cases do
    assigns = %{
      steps: [
        %{id: "one", title: "First", action: "Go", done: true},
        %{
          id: "two",
          title: "Second",
          description: "Do this",
          action: "Start",
          note: "2 min",
          href: "/two"
        },
        %{id: "three", title: "Third", action: "Finish", icon: "star", patch: "?step=3"}
      ],
      all_done: [
        %{id: "one", title: "First", action: "Go", done: true}
      ]
    }

    [
      {"in progress with logo and help",
       ~H"""
       <.app_welcome
         id="aw"
         title="Hi"
         description="Steps"
         steps={@steps}
         on_step="step"
         on_skip="skip"
         class="py-4"
       >
         <:logo><span>L</span></:logo>
         <:help>
           <p>Help</p>
         </:help>
       </.app_welcome>
       """},
      {"ready",
       ~H"""
       <.app_welcome id="aw" title="Hi" steps={@all_done} ready_title="All set">
         <:ready><.button size="sm">Go</.button></:ready>
       </.app_welcome>
       """},
      {"loading", ~H|<.app_welcome id="aw" title="Hi" steps={[]} loading />|}
    ]
  end
end
