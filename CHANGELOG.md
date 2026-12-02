# Changelog

## v0.1.0

### Added

- Pass `api_key: key` to `GoogleBooks.find_by_isbn/2` to identify requests to Google.

### Changed

- Require Elixir 1.17 and Erlang/OTP 27 or later, and update HTTPoison, Poison, and ExDoc.

### Fixed

- Return error tuples for HTTP, transport, and response decoding failures.
