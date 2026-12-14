#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="3.47.6"
FLUTTER_DIR="$HOME/flutter"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
export CI=true

flutter config --no-analytics
flutter pub get
flutter build web --release \
  --dart-define="API_BASE_URL=https://${API_HOST}.onrender.com/api"
