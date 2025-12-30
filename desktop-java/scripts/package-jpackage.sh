#!/usr/bin/env bash
set -euo pipefail

# Packaging helper using jpackage. Run on matching target OS/arch.
# Usage examples:
#  - On Windows 32-bit host (PowerShell/CMD): use equivalent jpackage command
#  - On Linux arm64 host:
#      ./package-jpackage.sh linux-arm64

TARGET=${1:-local}
JAR=target/automa-desktop-0.1.0-jar-with-dependencies.jar

if [ ! -f "$JAR" ]; then
  echo "Missing JAR: $JAR. Build first: mvn -DskipTests clean package"
  exit 1
fi

case "$TARGET" in
  linux-arm64)
    jpackage --type app-image \
      --name AutomaDesktop \
      --input target \
      --main-jar $(basename "$JAR") \
      --main-class app.automa.desktop.Main \
      --linux-package-type appimage
    ;;
  windows-32)
    echo "Windows 32-bit packaging must run on Windows host with matching JDK/jpackage. Example (PowerShell):"
    echo "jpackage --type exe --name AutomaDesktop --input target --main-jar $(basename $JAR) --main-class app.automa.desktop.Main --win-console"
    ;;
  local)
    echo "Creating app-image for current platform"
    jpackage --type app-image \
      --name AutomaDesktop \
      --input target \
      --main-jar $(basename "$JAR") \
      --main-class app.automa.desktop.Main || true
    ;;
  *)
    echo "Unknown target. Use linux-arm64 | windows-32 | local"
    exit 1
    ;;
esac
