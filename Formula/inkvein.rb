class Inkvein < Formula
  desc "Turn a CSV into a good-looking PDF report, fast"
  homepage "https://github.com/husseymarcos/inkvein"
  version "0.3.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.3.0/inkvein-0.3.0-macos-arm64.tar.gz"
      sha256 "a223f16fcb1c76f6dca817fbf38ad84a7116ae54a71ef9c05379b764c5ef689a"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.3.0/inkvein-0.3.0-linux-arm64.tar.gz"
      sha256 "29ab2b090b0f05bdfbdd62fa161cc798a1ebf39a20bf72495bc225cecd527e67"
    else
      url "https://github.com/husseymarcos/inkvein/releases/download/v0.3.0/inkvein-0.3.0-linux-x86_64.tar.gz"
      sha256 "1faec079febc4293059c01e9c006943fd51ebb6cbccdf0264ca3d8def85dcb53"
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
