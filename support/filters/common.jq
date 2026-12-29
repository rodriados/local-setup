# Personal workspace setup automation.
# @file Shared assertions and validation helpers for release metadata.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

def assert(cond; msg):
  if cond then . else ("Validation error: \(msg)\n" | halt_error(1)) end;

def is_valid_url:
  type == "string" and test("\\Ahttps://[^[:space:]]+\\z");

def is_valid_sha256:
  type == "string" and test("\\A[0-9a-fA-F]{64}\\z");
