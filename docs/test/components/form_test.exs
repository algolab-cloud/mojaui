defmodule MojaUIDocs.Components.FormTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest

  @endpoint MojaUIDocsWeb.Endpoint

  defp open(example, locale), do: live(build_conn(), "/examples/form/#{example}?locale=#{locale}")

  defp change(view, params) do
    view |> form("#example-form") |> render_change(params)
  end

  defp submit(view, params) do
    view |> form("#example-form", params) |> render_submit()
  end

  describe "the sign-up example" do
    test "renders every control inside field in English and Kiswahili" do
      {:ok, view, _html} = open("signup", "en")

      for {field, label} <- [
            {"name", "Name"},
            {"email", "Email"},
            {"password", "Password"},
            {"country", "Country"},
            {"plan", "Plan"},
            {"terms", "Accept terms and conditions"}
          ] do
        assert has_element?(view, ~s(label[for="signup_#{field}"]), label)
      end

      assert has_element?(view, "#signup_name[name='signup[name]']")
      assert has_element?(view, "#signup_email[type=email]")
      assert has_element?(view, "#signup_password[type=password]")
      assert has_element?(view, "select#signup_country[name='signup[country]']")
      assert has_element?(view, "#signup_plan[role=radiogroup]")
      assert has_element?(view, "#signup_plan-free[type=radio][name='signup[plan]']")
      assert has_element?(view, "#signup_terms[type=checkbox][name='signup[terms]']")
      refute has_element?(view, "[role=alert]")

      {:ok, view, _html} = open("signup", "sw")
      assert has_element?(view, ~s(label[for="signup_name"]), "Jina")
      assert has_element?(view, ~s(label[for="signup_country"]), "Nchi")
      assert has_element?(view, ~s(label[for="signup_terms"]), "Kubali masharti na vigezo")
      assert has_element?(view, "button[type=submit]", "Fungua akaunti")
    end

    test "phx-change validation uses used_input?: only the touched field shows its error" do
      {:ok, view, _html} = open("signup", "en")

      html =
        change(view, %{
          "signup" => %{
            "name" => "",
            "email" => "amina",
            "password" => "",
            "country" => "",
            "plan" => "free",
            "terms" => "false",
            "_unused_name" => "",
            "_unused_password" => "",
            "_unused_country" => "",
            "_unused_plan" => "",
            "_unused_terms" => ""
          }
        })

      assert attr_of(html, "#signup_email", "aria-invalid") == "true"

      assert attr_of(html, "#signup_email", "aria-describedby") ==
               "signup_email-description signup_email-error"

      assert has_element?(view, "#signup_email-error[role=alert]", "has invalid format")
      assert attr_of(html, "#signup_name", "aria-invalid") == nil
      refute has_element?(view, "#signup_name-error")
      refute has_element?(view, "#signup_terms-error")
    end

    test "an invalid submit shows every error at once" do
      {:ok, view, _html} = open("signup", "en")

      html =
        submit(view,
          signup: %{
            "name" => "",
            "email" => "",
            "password" => "",
            "country" => "",
            "plan" => "free",
            "terms" => "false"
          }
        )

      for field <- ~w(name email password country terms) do
        assert attr_of(html, "#signup_#{field}", "aria-invalid") == "true"
        assert has_element?(view, "#signup_#{field}-error[role=alert]")
      end

      assert has_element?(view, "#signup_terms-error", "You must accept the terms.")
      refute has_element?(view, "#signup-saved")
    end

    test "a valid submit succeeds in English and Kiswahili" do
      for {locale, button, message} <- [
            {"en", "Create account", "Account created for Amina."},
            {"sw", "Fungua akaunti", "Akaunti imefunguliwa kwa Amina."}
          ] do
        {:ok, view, _html} = open("signup", locale)

        view
        |> form("#example-form",
          signup: %{
            "name" => "Amina",
            "email" => "amina@example.com",
            "password" => "longenough",
            "country" => "tz",
            "plan" => "pro",
            "terms" => "true"
          }
        )
        |> render_submit()

        assert has_element?(view, "#signup-saved[role=status]", message)
        assert has_element?(view, "button[type=submit]", button)
        refute has_element?(view, "[role=alert]")
      end
    end

    test "validation messages are translated in Kiswahili" do
      {:ok, view, _html} = open("signup", "sw")

      submit(view,
        signup: %{
          "name" => "",
          "email" => "bad",
          "password" => "short",
          "country" => "",
          "plan" => "free",
          "terms" => "false"
        }
      )

      assert has_element?(view, "#signup_name-error", "haiwezi kuwa tupu")
      assert has_element?(view, "#signup_email-error", "muundo si sahihi")

      assert has_element?(
               view,
               "#signup_password-error",
               "inapaswa kuwa na angalau herufi 8"
             )

      assert has_element?(view, "#signup_terms-error", "Lazima ukubali masharti.")
    end
  end

  describe "the settings example" do
    test "renders input group, textarea, switch and slider in English and Kiswahili" do
      {:ok, view, _html} = open("settings", "en")

      assert has_element?(view, ~s(label[for="settings_username"]), "Username")
      assert has_element?(view, "#settings_username[name='settings[username]']")
      assert has_element?(view, "[data-slot=input-group] #settings_username")
      assert has_element?(view, "textarea#settings_bio[name='settings[bio]']")
      assert has_element?(view, "#settings_notifications[role=switch]")
      assert has_element?(view, "#settings_volume[type=range][name='settings[volume]']")
      assert has_element?(view, "output[for=settings_volume]", "40")
      refute has_element?(view, "[role=alert]")

      {:ok, view, _html} = open("settings", "sw")
      assert has_element?(view, ~s(label[for="settings_username"]), "Jina la mtumiaji")
      assert has_element?(view, ~s(label[for="settings_bio"]), "Wasifu")
      assert has_element?(view, ~s(label[for="settings_notifications"]), "Arifa")
      assert has_element?(view, "button[type=submit]", "Hifadhi mipangilio")
    end

    test "phx-change validation covers host errors and already translated messages" do
      {:ok, view, _html} = open("settings", "en")
      long_bio = String.duplicate("a", 161)

      html =
        change(view, %{
          "settings" => %{
            "username" => "ab",
            "bio" => long_bio,
            "notifications" => "true",
            "volume" => "40"
          }
        })

      assert attr_of(html, "#settings_username", "aria-invalid") == "true"
      assert has_element?(view, "#settings_username-error", "should be at least 3 character(s)")
      assert has_element?(view, "#settings_bio-error", "Keep the bio under 160 characters.")
    end

    test "a valid submit succeeds in English and Kiswahili" do
      for {locale, message} <- [
            {"en", "Settings saved for amina."},
            {"sw", "Mipangilio imehifadhiwa kwa amina."}
          ] do
        {:ok, view, _html} = open("settings", locale)

        view
        |> form("#example-form",
          settings: %{
            "username" => "amina",
            "bio" => "Karibu.",
            "notifications" => "false",
            "volume" => "70"
          }
        )
        |> render_submit()

        assert has_element?(view, "#settings-saved[role=status]", message)
        assert has_element?(view, "output[for=settings_volume]", "70")
        refute has_element?(view, "[role=alert]")
      end
    end

    test "an invalid submit shows errors in Kiswahili" do
      {:ok, view, _html} = open("settings", "sw")

      submit(view,
        settings: %{
          "username" => "",
          "bio" => String.duplicate("a", 161),
          "notifications" => "true",
          "volume" => "40"
        }
      )

      assert has_element?(view, "#settings_username-error", "haiwezi kuwa tupu")
      assert has_element?(view, "#settings_bio-error", "Weka wasifu chini ya herufi 160.")
      refute has_element?(view, "#settings-saved")
    end
  end

  describe "the reference and guide pages" do
    test "/components/form is documentation only: examples but no install command" do
      {:ok, view, _html} = live(build_conn(), "/components/form?locale=en")

      assert has_element?(view, "#component[data-component=form]")
      assert has_element?(view, "#example-signup")
      assert has_element?(view, "#example-settings")
      assert has_element?(view, "#example-signup pre", "defmodule MojaUI.Examples.Form.Signup")
      refute has_element?(view, "#install")
      refute has_element?(view, "#component-meta")
    end

    test "the forms guide reads in English and Kiswahili" do
      {:ok, view, _html} = live(build_conn(), "/docs/forms?locale=en")
      assert has_element?(view, "#guide h1", "Forms")
      assert has_element?(view, "#guide", "used_input?")
      assert has_element?(view, "#guide", "LiveViewTest's form/3 does not see them")
      assert has_element?(view, "#guide a[href='/components/form']")

      {:ok, view, html} = live(build_conn(), "/docs/forms?locale=sw")
      assert has_element?(view, "#guide h1", "Fomu")
      assert has_element?(view, "#guide", "Vidhibiti vya daraja C")
      assert has_element?(view, "#guide", "form/3 ya LiveViewTest hauvioni")
      refute html =~ "MojaUI does not copy a form library"
    end
  end
end
