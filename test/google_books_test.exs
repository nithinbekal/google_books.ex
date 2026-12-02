defmodule GoogleBooksTest do
  use ExUnit.Case
  setup do
    :meck.new(HTTPoison, [:passthrough, :no_link])
    on_exit(fn -> :meck.unload(HTTPoison) end)
  end

  test "looks up a hyphenated ISBN and passes the API key" do
    body = ~s({"items":[{"volumeInfo":{"title":"A book"}}]})
    stub_response(200, body, fn params ->
      assert params[:q] == "isbn:9781338099133"
      assert params[:key] == "test-key"
    end)

    assert GoogleBooks.find_by_isbn("978-1338099133", api_key: "test-key") == %{
             "title" => "A book"
           }
  end

  test "returns not_found for an empty result with no key configured" do
    stub_response(200, ~s({"totalItems":0}), fn params ->
      assert params == [q: "isbn:9781338099133"]
    end)

    assert GoogleBooks.find_by_isbn("9781338099133") == :not_found
  end

  test "returns Google's HTTP status for a rejected request" do
    stub_response(429, ~s({"error":{}}), fn _ -> :ok end)

    assert GoogleBooks.find_by_isbn("9781338099133") == {:error, {:http_status, 429}}
  end

  test "returns an error for an invalid response body" do
    stub_response(200, "not JSON", fn _ -> :ok end)

    assert GoogleBooks.find_by_isbn("9781338099133") == {:error, :invalid_response}
  end

  test "returns a transport error when the request fails" do
    :meck.expect(HTTPoison, :get, fn _, _, _ -> {:error, %HTTPoison.Error{reason: :timeout}} end)

    assert GoogleBooks.find_by_isbn("9781338099133") == {:error, {:transport, :timeout}}
  end

  defp stub_response(status, body, check_params) do
    :meck.expect(HTTPoison, :get, fn "https://www.googleapis.com/books/v1/volumes", [], opts ->
      check_params.(Keyword.fetch!(opts, :params))
      {:ok, %HTTPoison.Response{status_code: status, body: body}}
    end)
  end
end
