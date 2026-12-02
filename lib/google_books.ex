defmodule GoogleBooks do
  @moduledoc """
  Provides a wrapper for the Google Books API.

  Currently only supports finding a book by ISBN.
  """

  @api_url "https://www.googleapis.com/books/v1/volumes"

  @doc """
  Searches for a book by the given ISBN.
  Returns a map containing the book information if found.

  Pass `api_key: key` to identify your application to Google.

  Returns `:not_found` if there is no result, `{:error, {:http_status, status}}`
  for a non-successful HTTP response, `{:error, {:transport, reason}}` for a
  request failure, or `{:error, :invalid_response}` for an invalid response body.

      GoogleBooks.find_by_isbn("978-1338099133", api_key: key)

  """
  def find_by_isbn(isbn, opts \\ []) do
    isbn = String.replace(isbn, "-", "")
    params = [q: "isbn:#{isbn}"]

    params =
      case Keyword.get(opts, :api_key) do
        nil -> params
        key -> Keyword.put(params, :key, key)
      end

    case HTTPoison.get(@api_url, [], params: params) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} -> decode_volume(body)
      {:ok, %HTTPoison.Response{status_code: status}} -> {:error, {:http_status, status}}
      {:error, %HTTPoison.Error{reason: reason}} -> {:error, {:transport, reason}}
    end
  end

  defp decode_volume(body) do
    case Poison.decode(body) do
      {:ok, %{"totalItems" => 0}} -> :not_found
      {:ok, %{"items" => []}} -> :not_found
      {:ok, %{"items" => [%{"volumeInfo" => volume} | _]}} when is_map(volume) -> volume
      _ -> {:error, :invalid_response}
    end
  end
end
