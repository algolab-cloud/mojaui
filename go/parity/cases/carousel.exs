defmodule Parity.Cases.Carousel do
  use Parity.Cases
  import MojaUI.Components.Carousel

  def cases do
    assigns = %{}

    [
      {"default",
       ~H"""
       <.carousel id="c" label="Slides">
         <.carousel_content>
           <.carousel_item>1</.carousel_item>
           <.carousel_item label="Custom">2</.carousel_item>
         </.carousel_content>
         <.carousel_previous />
         <.carousel_next />
       </.carousel>
       """},
      {"per_view and dim",
       ~H"""
       <.carousel id="c" per_view={3} align="center" effect="dim" value={0}>
         <.carousel_content>
           <.carousel_item>1</.carousel_item>
         </.carousel_content>
       </.carousel>
       """},
      {"dots line and own labels",
       ~H"""
       <.carousel id="c" autoplay={2000} loop>
         <.carousel_content>
           <.carousel_item>1</.carousel_item>
           <.carousel_item>2</.carousel_item>
         </.carousel_content>
         <.carousel_dots count={2} variant="line" label="Pages" class="mt-4" />
         <.carousel_play stop_label="Halt" play_label="Go" />
         <.carousel_previous label="Back" />
         <.carousel_next label="Forward" />
       </.carousel>
       """},
      {"thumbnails plain",
       ~H"""
       <.carousel id="c">
         <.carousel_content>
           <.carousel_item>1</.carousel_item>
         </.carousel_content>
         <.carousel_thumbnails label="Thumbs">
           <.carousel_thumbnail index={0} label="First">1</.carousel_thumbnail>
         </.carousel_thumbnails>
       </.carousel>
       """}
    ]
  end
end
