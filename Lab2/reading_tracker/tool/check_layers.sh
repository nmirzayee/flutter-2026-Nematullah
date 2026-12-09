#!/usr/bin/env sh
# R10: package:http may only be imported by core/api/* and *_repository.dart.
# Prints the offending files; prints nothing when the layers are clean.
cd "$(dirname "$0")/.." || exit 1

grep -rl "package:http" lib/ \
  | grep -v "^lib/core/api/" \
  | grep -v "_repository\.dart$"

# R19: only main.dart may name an Http... or Fake... repository class.
grep -rlE "\b(Http|Fake)[A-Za-z]*Repository\(" lib/ \
  | grep -v "^lib/main\.dart$" \
  | grep -v "_repository\.dart$"

# R6: no catch-all that swallows errors.
grep -rnE "catch \((e|_|error)\) \{\s*\}" lib/

# R38: no print() in lib/.
grep -rnE "(^|[^a-zA-Z_.])print\(" lib/

exit 0
