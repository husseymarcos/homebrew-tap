class Orlok < Formula
  desc "Drive a real browser from the shell, one short command at a time"
  homepage "https://github.com/husseymarcos/orlok"
  version "0.2.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/orlok/releases/download/v0.2.0/orlok-macos-arm64.tar.gz"
      sha256 "15da954ffd12a1e3eed40b1f793906fb3d5ce30017dba74cb700059fb132a8d2"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/husseymarcos/orlok/releases/download/v0.2.0/orlok-linux-x86_64.tar.gz"
      sha256 "d343cf51b6d77767f8c0204f7a153b6d51eb66c3365a81dddc1da90a8c6658bd"
    end
  end

  def install
    bin.install "orlok"
  end

  test do
    assert_match "usage: orlok", shell_output("#{bin}/orlok 2>&1", 2)
  end
end
