defmodule Parity.Cases.Attachment do
  use Parity.Cases
  import MojaUI.Components.Attachment
  import MojaUI.Components.Icon

  def cases do
    assigns = %{}

    [
      {"states",
       ~H"""
       <div>
         <.attachment id="a-idle" state="idle">
           <.attachment_media><.icon name="plus" /></.attachment_media>
           <.attachment_content>
             <.attachment_title>Drop</.attachment_title>
             <.attachment_description>Here</.attachment_description>
           </.attachment_content>
         </.attachment>
         <.attachment id="a-proc" state="processing">
           <.attachment_media><.icon name="file-text" /></.attachment_media>
           <.attachment_content>
             <.attachment_title>Reading</.attachment_title>
           </.attachment_content>
         </.attachment>
         <.attachment id="a-err" state="error">
           <.attachment_media><.icon name="circle-alert" /></.attachment_media>
           <.attachment_content>
             <.attachment_title>bad.exe</.attachment_title>
             <.attachment_description>Not allowed</.attachment_description>
           </.attachment_content>
         </.attachment>
       </div>
       """},
      {"sizes and vertical",
       ~H"""
       <div>
         <.attachment size="sm">
           <.attachment_content>
             <.attachment_title>Small</.attachment_title>
           </.attachment_content>
         </.attachment>
         <.attachment size="xs">
           <.attachment_content>
             <.attachment_title>XS</.attachment_title>
           </.attachment_content>
         </.attachment>
         <.attachment orientation="vertical">
           <.attachment_media variant="image"><img src="/img.png" alt="" /></.attachment_media>
           <.attachment_content>
             <.attachment_title>Tile</.attachment_title>
           </.attachment_content>
           <.attachment_actions>
             <.attachment_action label="Remove"><.icon name="x" /></.attachment_action>
           </.attachment_actions>
         </.attachment>
       </div>
       """},
      {"trigger link and button",
       ~H"""
       <div>
         <.attachment>
           <.attachment_content>
             <.attachment_title>Doc</.attachment_title>
           </.attachment_content>
           <.attachment_trigger label="Open doc" href="/doc" />
         </.attachment>
         <.attachment>
           <.attachment_content>
             <.attachment_title>Item</.attachment_title>
           </.attachment_content>
           <.attachment_trigger label="Select item" />
         </.attachment>
       </div>
       """}
    ]
  end
end
