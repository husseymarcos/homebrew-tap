class Inkvein < Formula
  desc "Turn a CSV into a good-looking PDF report, fast"
  homepage "https://github.com/husseymarcos/inkvein"
  version "0.3.1"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.3.1/inkvein-0.3.1-macos-arm64.tar.gz"
      sha256 "1a75243b30bb2aa240805b9a1b2b813f3550a8d93ad35d0d67a097c17c703c07"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.3.1/inkvein-0.3.1-linux-arm64.tar.gz"
      sha256 "d4d5058aaeb9c4e5a9af3996c580d25ab2e50d9b817c9fa2a31c3ae17613c692"
    else
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.3.1/inkvein-0.3.1-linux-x86_64.tar.gz"
      sha256 "44195e023c2015534c83ff0fa324a9f7c5ec45cc40c03715bff7e20fcb0600d0"
    end
  end

  def install
    bin.install "inkvein"
  end

  test do
    (testpath/"in.csv").write("Name,Value\nAlpha,1\n")
    system bin/"inkvein", testpath/"in.csv", "-o", testpath/"out.pdf"
    assert_predicate testpath/"out.pdf", :exist?
  end
end
