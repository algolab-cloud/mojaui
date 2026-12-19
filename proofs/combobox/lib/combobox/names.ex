defmodule Combobox.Names do
  @moduledoc """
  5,000 generated people (50 given names x 100 family names), searched in
  memory. No network, no database.
  """

  @given ~w(Amani Baraka Chausiku Daudi Eliya Faraji Grace Halima Imani Juma
            Kassim Latifa Mosi Neema Omari Pendo Rehema Saida Tumaini Upendo
            Vicky Wanjiru Yusufu Zawadi Aisha Bakari Coletha Dalila Esther Fatuma
            Gift Hassani Idrisa Jabiri Khadija Lulu Mwajuma Nuru Olivia Paulo
            Rashidi Salma Tatu Uledi Wema Yohana Zuhura Ali Bahati Clara)

  @family ~w(Mushi Massawe Mrema Kimaro Lyimo Shayo Temba Swai Moshi Minja
             Mollel Laizer Kileo Urio Mbwambo Kombe Njau Mosha Tarimo Mallya
             Lema Kweka Ngowi Mtui Assey Macha Silayo Ndosi Mmari Kiwelu
             Mapunda Komba Haule Ngonyani Nchimbi Mbawala Kapinga Millinga
             Mlelwa Mhagama Mwakyusa Mwakalinga Mwasomola Kyando Sanga Mbilinyi
             Kihwele Lugenge Mgaya Kalinga Mbogo Wambura Chacha Marwa Mwita
             Magige Nyamhanga Matiko Gisiri Ryoba Juma Bakari Hamisi Salum
             Mussa Athumani Ramadhani Rajabu Shabani Selemani Abdallah Omari
             Saidi Hussein Hassan Kassimu Mohamedi Issa Yusuph Iddi Nassoro
             Mfinanga Mkumbo Mpemba Chande Kitwana Mkwawa Makame Haji Ussi
             Vuai Khamis Pandu Ameir Mzee Kombo Faki Shaame Bakar Simai)

  @people @given
          |> Enum.with_index()
          |> Enum.flat_map(fn {g, gi} ->
            @family
            |> Enum.with_index()
            |> Enum.map(fn {f, fi} ->
              n = gi * 100 + fi + 1

              %{
                value: "p-" <> String.pad_leading(Integer.to_string(n), 4, "0"),
                label: "#{g} #{f}"
              }
            end)
          end)

  @by_value Map.new(@people, &{&1.value, &1.label})

  @limit 50

  def count, do: length(@people)

  @doc "Case-insensitive substring search, at most #{@limit} results."
  def search(query) do
    case String.downcase(String.trim(query || "")) do
      "" ->
        []

      q ->
        @people
        |> Stream.filter(&String.contains?(String.downcase(&1.label), q))
        |> Enum.take(@limit)
    end
  end

  def label(nil), do: nil
  def label(value), do: Map.get(@by_value, value)
end
