defmodule Parity.Cases.ImageCropper do
  use Parity.Cases
  import MojaUI.Components.ImageCropper

  def cases do
    assigns = %{
      crop: %{
        x: 100,
        y: 50,
        width: 400,
        height: 400,
        rotate: 12.5,
        flip: true,
        source_width: 800,
        source_height: 600
      }
    }

    [
      {"src only", ~H|<.image_cropper id="ic" label="Photo" src="/p.jpg" />|},
      {"circle no guides",
       ~H|<.image_cropper id="ic" label="Avatar" src="/p.jpg" aspect="1:1" shape="circle" guides="none" />|},
      {"aspects and value",
       ~H"""
       <.image_cropper
         id="ic"
         label="Cover"
         src="/p.jpg"
         name="crop"
         value={@crop}
         aspect="16:9"
         aspects={["free", "original", %{value: "16:9", label: "Wide"}]}
       />
       """},
      {"custom options",
       ~H"""
       <.image_cropper
         id="ic"
         label="Banner"
         src="/p.jpg"
         format="webp"
         quality={90}
         width={1024}
         min_width={100}
         min_height={50}
         max_zoom={4}
         guides="always"
         tools={~w(zoom turn)}
         on_done="done"
         stage_class="h-96"
         class="max-w-md"
       />
       """},
      {"no tools disabled",
       ~H|<.image_cropper id="ic" label="Locked" src="/p.jpg" tools={[]} disabled />|},
      {"cropped image plain",
       ~H|<.cropped_image src="/p.jpg" crop={nil} alt="Full" class="rounded-md" />|},
      {"cropped image decorative",
       ~H|<.cropped_image src="/p.jpg" crop={@crop} alt="" class="rounded-lg" />|},
      {"cropped image labelled", ~H|<.cropped_image src="/p.jpg" crop={@crop} alt="Cut" />|}
    ]
  end
end
