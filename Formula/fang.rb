class Fang < Formula
  desc "Bite clean text, Markdown, JSON and CSV out of PDF, Word, PowerPoint and Excel files, fast"
  homepage "https://github.com/husseymarcos/fang"
  version "0.1.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/fang/releases/download/v0.1.0/fang-0.1.0-macos-arm64.tar.gz"
      sha256 "95291163e75009bfaaffbb5b857fe22bd9ac6003383a5b9bbc896afa757ac23e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/husseymarcos/fang/releases/download/v0.1.0/fang-0.1.0-linux-arm64.tar.gz"
      sha256 "96e32be2063821c8acadd2edffe26671c6df409765b8ae5521e4f65d6cfbb2c6"
    else
      url "https://github.com/husseymarcos/fang/releases/download/v0.1.0/fang-0.1.0-linux-x86_64.tar.gz"
      sha256 "636a42d7510ef3ea867527f1ca6ac114fdb29ce805e49087886bba315fb319b2"
    end
  end

  def install
    bin.install "fang"
  end

  test do
    (testpath/"in.csv").write("Name,Value\nAlpha,1\n")
    assert_match "Alpha", shell_output("#{bin}/fang #{testpath}/in.csv")
  end
end
