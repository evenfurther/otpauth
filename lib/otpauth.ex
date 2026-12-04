defmodule OTPAuth do
  @moduledoc """
  This module decodes `otpauth://totp/…` URIs and extract the various fields.

  Once the secret is extracted, it can be used with the
  [NimbleTOTP](https://hex.pm/packages/nimble_totp) library to generate the current secret.
  """

  @doc """
  Extract the secret and label from an otpauth URI, as well as the extra properties.

  The issuer will be extracted either from the label prefix or from the extra URI parameter.
  If both are present, they have to be equal or an error will be returned.
  Returns `:error` for invalid input.

  ## Examples

      iex> OTPAuth.decompose_uri("otpauth://totp/Acme:alice?secret=MFRGGZA&issuer=Acme")
      {:ok, "abcd", "alice", %{"issuer" => "Acme"}}

      iex> OTPAuth.decompose_uri("otpauth://totp/Acme:alice?secret=INVALID!&issuer=Acme")
      :error

  """
  @spec decompose_uri(String.t()) ::
          {:ok, binary(), String.t(), map()} | :error
  def decompose_uri(uri) when is_binary(uri) do
    with true <- uri =~ ~r"^otpauth://totp/",
         {:ok, uri} <- URI.new(uri),
         ["", label] <- String.split(uri.path, "/"),
         raw_query when is_binary(raw_query) <- uri.query,
         query = URI.decode_query(raw_query, %{}, :rfc3986),
         {encoded_secret, query} when is_binary(encoded_secret) <- Map.pop(query, "secret"),
         {:ok, secret} when byte_size(secret) > 0 <-
           Base.decode32(encoded_secret, padding: false),
         param_issuer <- Map.get(query, "issuer"),
         false <- (param_issuer || "") =~ ":" do
      case String.split(label |> URI.decode(), ":") do
        [label] when label != "" and param_issuer != "" ->
          {:ok, secret, label, query}

        [^param_issuer, label] when param_issuer != "" and label != "" ->
          {:ok, secret, label, query}

        [issuer, label] when is_nil(param_issuer) and issuer != "" and label != "" ->
          {:ok, secret, label, Map.put(query, "issuer", issuer)}

        _ ->
          :error
      end
    else
      _ -> :error
    end
  end
end
