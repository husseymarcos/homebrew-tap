class Orlok < Formula
  desc "Drive a real browser from the shell, one short command at a time"
  homepage "https://github.com/husseymarcos/orlok"
  version "0.3.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/orlok/releases/download/v0.3.0/orlok-macos-arm64.tar.gz"
      sha256 "09fd2a741527d95ab493e834af7461a1456d38ce3e922982369beb4f1810c046"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/orlok/releases/download/v0.3.0/orlok-linux-arm64.tar.gz"
      sha256 "e0273dfe1954ccd34b5fd1150cf74a82a537a9b07b9b8160b57e139486bc7346"
    else
      url "https://github.com/husseymarcos/orlok/releases/download/v0.3.0/orlok-linux-x86_64.tar.gz"
      sha256 "2f759177b15f550d76b5f8f7d12567f968dd6473414c7f5a18921899ba2fe8da"
    end
  end

  def install
    bin.install "orlok"
  end

  test do
    assert_match "usage: orlok", shell_output("#{bin}/orlok 2>&1", 2)
  end
end
