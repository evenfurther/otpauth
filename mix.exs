defmodule OTPAuth.MixProject do
  use Mix.Project

  def project do
    [
      app: :otpauth,
      version: "0.1.1",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description:
        "Decode otpauth://totp URIs to extract the secret, account label, and parameters.",
      package: [
        licenses: ["Apache-2.0"],
        links: %{"GitHub" => "https://github.com/evenfurther/otpauth"}
      ],

      # Docs
      name: "OTPAuth",
      source_url: "https://github.com/evenfurther/otpauth",
      docs: &docs/0
    ]
  end

  defp deps do
    [
      {:ex_doc, "~> 0.40", only: :dev, runtime: false, warn_if_outdated: true}
    ]
  end

  defp docs do
    [
      main: "OTPAuth",
      extras: ["README.md"]
    ]
  end
end
