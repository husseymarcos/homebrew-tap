#!/usr/bin/env bash
set -euo pipefail

NAME=""
VERSION=""
TAG=""
DESC=""
HOMEPAGE=""
REPO=""
LICENSE="MIT"
CHECKSUMS=""
TEST_BLOCK=""

while [ $# -gt 0 ]; do
  case "$1" in
    --name)       NAME="$2"; shift 2 ;;
    --version)    VERSION="$2"; shift 2 ;;
    --tag)        TAG="$2"; shift 2 ;;
    --desc)       DESC="$2"; shift 2 ;;
    --homepage)   HOMEPAGE="$2"; shift 2 ;;
    --repo)       REPO="$2"; shift 2 ;;
    --license)    LICENSE="$2"; shift 2 ;;
    --checksums)  CHECKSUMS="$2"; shift 2 ;;
    --test-block) TEST_BLOCK="$2"; shift 2 ;;
    *) echo "unknown option: $1" >&2; exit 1 ;;
  esac
done

[ -n "$NAME" ] || { echo "--name is required" >&2; exit 1; }
[ -n "$VERSION" ] || { echo "--version is required" >&2; exit 1; }
[ -n "$DESC" ] || { echo "--desc is required" >&2; exit 1; }
[ -n "$REPO" ] || { echo "--repo is required" >&2; exit 1; }
[ -n "$CHECKSUMS" ] || { echo "--checksums is required" >&2; exit 1; }

TAG="${TAG:-v${VERSION}}"
HOMEPAGE="${HOMEPAGE:-https://github.com/${REPO}}"

# Find matching archive filename & sha256 in SHA256SUMS.txt for a target
# Supports both "<name>-<version>-<target>.tar.gz" and "<name>-<target>.tar.gz".
find_asset() {
  local target="$1"
  local f1="${NAME}-${VERSION}-${target}.tar.gz"
  local f2="${NAME}-${target}.tar.gz"
  local line
  line=$(awk -v f1="$f1" -v f2="$f2" '
    {
      name = $2
      sub(/^\*/, "", name)
      if (name == f1 || name == f2) { print $1 " " name; exit }
    }
  ' "$CHECKSUMS")
  printf '%s' "$line"
}

MACOS_ARM64=$(find_asset "macos-arm64")
LINUX_ARM64=$(find_asset "linux-arm64")
LINUX_X86_64=$(find_asset "linux-x86_64")

if [ -z "$MACOS_ARM64" ] && [ -z "$LINUX_ARM64" ] && [ -z "$LINUX_X86_64" ]; then
  echo "no matching release archives found in $CHECKSUMS for $NAME" >&2
  exit 1
fi

CLASS_NAME=$(printf '%s' "$NAME" | awk -F'[-_]' '{ for (i=1; i<=NF; i++) printf toupper(substr($i,1,1)) substr($i,2) }')

if [ -z "$TEST_BLOCK" ]; then
  TEST_BLOCK="    assert_match \"usage:\", shell_output(\"#{bin}/${NAME} --help 2>&1\")"
fi

BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"
OUT="Formula/${NAME}.rb"
mkdir -p Formula

{
  cat <<RUBY
class ${CLASS_NAME} < Formula
  desc "${DESC}"
  homepage "${HOMEPAGE}"
  version "${VERSION}"
  license "${LICENSE}"
RUBY

  if [ -n "$MACOS_ARM64" ]; then
    SHA="${MACOS_ARM64%% *}"
    FILE="${MACOS_ARM64#* }"
    cat <<RUBY

  on_macos do
    if Hardware::CPU.arm?
      url "${BASE_URL}/${FILE}"
      sha256 "${SHA}"
    end
  end
RUBY
  fi

  if [ -n "$LINUX_ARM64" ] && [ -n "$LINUX_X86_64" ]; then
    SHA_ARM="${LINUX_ARM64%% *}"
    FILE_ARM="${LINUX_ARM64#* }"
    SHA_X64="${LINUX_X86_64%% *}"
    FILE_X64="${LINUX_X86_64#* }"
    cat <<RUBY

  on_linux do
    if Hardware::CPU.arm?
      url "${BASE_URL}/${FILE_ARM}"
      sha256 "${SHA_ARM}"
    else
      url "${BASE_URL}/${FILE_X64}"
      sha256 "${SHA_X64}"
    end
  end
RUBY
  elif [ -n "$LINUX_X86_64" ]; then
    SHA_X64="${LINUX_X86_64%% *}"
    FILE_X64="${LINUX_X86_64#* }"
    cat <<RUBY

  on_linux do
    if Hardware::CPU.intel?
      url "${BASE_URL}/${FILE_X64}"
      sha256 "${SHA_X64}"
    end
  end
RUBY
  elif [ -n "$LINUX_ARM64" ]; then
    SHA_ARM="${LINUX_ARM64%% *}"
    FILE_ARM="${LINUX_ARM64#* }"
    cat <<RUBY

  on_linux do
    if Hardware::CPU.arm?
      url "${BASE_URL}/${FILE_ARM}"
      sha256 "${SHA_ARM}"
    end
  end
RUBY
  fi

  cat <<RUBY

  def install
    bin.install "${NAME}"
  end

  test do
${TEST_BLOCK}
  end
end
RUBY
} > "$OUT"

echo "Generated ${OUT} for ${NAME} ${VERSION}"
