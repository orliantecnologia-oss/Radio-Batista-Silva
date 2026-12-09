#!/usr/bin/env bash
set -euo pipefail

export PATH="/tmp/flutter/bin:$PATH"

cd 01_APLICATIVO_CLIENTE
flutter build web --release
