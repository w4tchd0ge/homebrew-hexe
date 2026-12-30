class Hexe < Formula
  desc "Web security workbench in your terminal: proxy, replay, fuzzer and scanner"
  homepage "https://www.hexe-proxy.com"
  version "0.5.2"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.2/hexe-v0.5.2-aarch64-apple-darwin.tar.gz"
      sha256 "0edbb69b6c3b86e424d3dd6f961eeec533c2681ae465afbde06612279fb89606"
    end
    on_intel do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.2/hexe-v0.5.2-x86_64-apple-darwin.tar.gz"
      sha256 "6757d53e6681727ed9fb8f0bcf91922faa0472ac763618eb33475e69f4b497da"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.2/hexe-v0.5.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "fc89d2e1a3c7b4ed0f958d8151183520cfdd5d86862b934a65dc62fc64daddff"
    end
    on_intel do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.2/hexe-v0.5.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c566f4a4db0b68c8e96ccd35940c91a1df4c40a6a2b81b00eba11990121358e1"
    end
  end

  def install
    bin.install "hexe"
    man1.install "hexe.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hexe --version")
  end
end
