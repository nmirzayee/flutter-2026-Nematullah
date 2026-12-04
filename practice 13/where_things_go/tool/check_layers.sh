#!/usr/bin/env bash
set -eu

http_violations=$(grep -rl 'package:http' lib/ | grep -v -e 'core/api' -e '_repository.dart' || true)
material_violations=$(grep -rl 'package:flutter/material' lib/ | grep -e '_model.dart' -e '_repository.dart' -e 'core/api' || true)

if [ -n "$http_violations" ]; then
  printf '%s\n' "$http_violations"
fi
if [ -n "$material_violations" ]; then
  printf '%s\n' "$material_violations"
fi

[ -z "$http_violations" ] && [ -z "$material_violations" ]
