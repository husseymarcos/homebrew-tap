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

sha_for() {
  local file="$1"
  local sha
  sha=$(awk -v f="$file" '$2 == f || $2 == ("*" f) { print $1; exit }' "$CHECKSUMS")
  if [ -z "$sha" ]; then
    echo "missing checksum for $file in $CHECKSUMS" >&2
    exit 1
  fi
  printf '%s' "$sha"
}

MACOS_ARM64_FILE="${NAME}-${VERSION}-macos-arm64.tar.gz"
LINUX_ARM64_FILE="${NAME}-${VERSION}-linux-arm64.tar.gz"
LINUX_X86_64_FILE="${NAME}-${VERSION}-linux-x86_64.tar.gz"

SHA_MACOS_ARM64=$(sha_for "$MACOS_ARM64_FILE")
SHA_LINUX_ARM64=$(sha_for "$LINUX_ARM64_FILE")
SHA_LINUX_X86_64=$(sha_for "$LINUX_X86_64_FILE")

CLASS_NAME=$(printf '%s' "$NAME" | awk -F'[-_]' '{ for (i=1; i<=NF; i++) printf toupper(substr($i,1,1)) substr($i,2) }')

if [ -z "$TEST_BLOCK" ]; then
  TEST_BLOCK="    assert_match \"usage:\", shell_output(\"#{bin}/${NAME} --help 2>&1\")"
fi

BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"
OUT="Formula/${NAME}.rb"
mkdir -p Formula

cat > "$OUT" <<RUBY
class ${CLASS_NAME} < Formula
  desc "${DESC}"
  homepage "${HOMEPAGE}"
  version "${VERSION}"
  license "${LICENSE}"

  on_macos do
    if Hardware::CPU.arm?
      url "${BASE_URL}/${MACOS_ARM64_FILE}"
      sha256 "${SHA_MACOS_ARM64}"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "${BASE_URL}/${LINUX_ARM64_FILE}"
      sha256 "${SHA_LINUX_ARM64}"
    else
      url "${BASE_URL}/${LINUX_X86_64_FILE}"
      sha256 "${SHA_LINUX_X86_64}"
    end
  end

  def install
    bin.install "${NAME}"
  end

  test do
${TEST_BLOCK}
  end
end
RUBY

echo "Generated ${OUT} for ${NAME} ${VERSION}"
