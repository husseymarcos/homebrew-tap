class Inkvein < Formula
  desc "Turn a CSV into a good-looking PDF report, fast"
  homepage "https://github.com/husseymarcos/inkvein"
  version "0.4.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.4.0/inkvein-0.4.0-macos-arm64.tar.gz"
      sha256 "78d7a8af3af0daea30c21198499424cd6559a00984eafd7b2a00d6f6d5e7ab13"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.4.0/inkvein-0.4.0-linux-arm64.tar.gz"
      sha256 "0ed8d48e760b50f616f0f1bdf4eb3871f31ae03f0517713a9aec415f1f67bcc7"
    else
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.4.0/inkvein-0.4.0-linux-x86_64.tar.gz"
      sha256 "b3c0251bc85196acc8d4ba4f11f0bafa1f7bec67d9aa93a1b69aa75571984225"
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
