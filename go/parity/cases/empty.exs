defmodule Parity.Cases.Empty do
  use Parity.Cases
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon

  def cases do
    assigns = %{}

    [
      {"default",
       ~H"""
       <.empty>
         <.empty_header>
           <.empty_media><.icon name="inbox" class="size-6" /></.empty_media>
           <.empty_title>Empty</.empty_title>
           <.empty_description>Nothing here yet.</.empty_description>
         </.empty_header>
         <.empty_content><a href="#add">Add</a></.empty_content>
       </.empty>
       """},
      {"outline sm stack spread",
       ~H"""
       <.empty variant="outline" size="sm" class="mt-4">
         <.empty_header>
           <.empty_media variant="stack" hover="spread">
             <.icon name="file-text" class="size-6" />
           </.empty_media>
           <.empty_title>No files</.empty_title>
         </.empty_header>
       </.empty>
       """},
      {"muted animate",
       ~H"""
       <.empty variant="muted" animate>
         <.empty_header>
           <.empty_media variant="icon"><.icon name="bell" class="size-6" /></.empty_media>
           <.empty_title>Quiet</.empty_title>
         </.empty_header>
       </.empty>
       """}
    ]
  end
end
