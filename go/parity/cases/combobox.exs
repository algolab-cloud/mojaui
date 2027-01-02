defmodule Parity.Cases.Combobox do
  use Parity.Cases
  import MojaUI.Components.Combobox
  import MojaUI.Components.Icon

  def cases do
    assigns = %{}

    [
      {"empty", ~H|<.combobox
  id="cb"
  name="fruit"
  label="Fruit"
  options={[{"Apple", "apple"}, {"Banana", "banana"}]}
/>|},
      {"value", ~H|<.combobox
  id="cb"
  name="fruit"
  value="banana"
  label="Fruit"
  options={[{"Apple", "apple"}, {"Banana", "banana"}]}
/>|},
      {"value label", ~H|<.combobox
  id="cb"
  name="town"
  value="wete"
  value_label="Wete"
  on_search="search"
  debounce={400}
  items={%{seq: 2, items: [%{value: "arusha", label: "Arusha", disabled: true}]}}
/>|},
      {"all option", ~H|<.combobox
  id="cb"
  name="town"
  value=""
  label="Town"
  options={[{"All", ""}, {"Arusha", "arusha"}]}
/>|},
      {"groups and separators",
       ~H"""
       <.combobox
         id="cb"
         name="city"
         separators
         label="City"
         options={[
           {"Group A", [{"One", "1"}, [key: "Two", value: "2", disabled: true]]},
           {"Group B", [{"Three", "3"}]}
         ]}
       />
       """},
      {"look",
       ~H"""
       <.combobox
         id="cb"
         name="fruit"
         placeholder="Pick"
         search_placeholder="Find…"
         empty_text="Nothing"
         size="sm"
         side="top"
         align="end"
         clearable
         disabled
         required
         aria-invalid="true"
         aria-describedby="hint"
         class="w-[180px]"
         content_class="max-h-40"
         on_change="changed"
       />
       """},
      {"multiple button", ~H|<.combobox
  id="cb"
  name="fruits"
  multiple
  value={["apple", "banana"]}
  options={[{"Apple", "apple"}, {"Banana", "banana"}]}
/>|},
      {"input variant",
       ~H"""
       <.combobox
         id="cb"
         name="town"
         variant="input"
         size="sm"
         clearable
         auto_highlight={false}
         label="Town"
         placeholder="Type"
         aria-invalid="true"
         aria-describedby="hint"
         options={[{"Arusha", "arusha"}]}
       >
         <:leading><.icon name="search" class="size-4" /></:leading>
       </.combobox>
       """},
      {"input multiple", ~H|<.combobox
  id="cb"
  name="tags"
  variant="input"
  multiple
  value={["a"]}
  options={[{"A", "a"}, {"B", "b"}]}
/>|},
      {"custom item",
       ~H"""
       <.combobox id="cb" name="p" options={[%{label: "Amina", value: "amina", keywords: ["a1", "a2"]}]}>
         <:item :let={p}><span>{p.label} ({p.value})</span></:item>
       </.combobox>
       """}
    ]
  end
end
