class Hexe < Formula
  desc "Web security workbench in your terminal: proxy, replay, fuzzer and scanner"
  homepage "https://www.hexe-proxy.com"
  version "0.5.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.1/hexe-v0.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "3ed25743dc29fa80521eb81116d3339fb21e7dc32f76e92d85b2b6411dc81966"
    end
    on_intel do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.1/hexe-v0.5.1-x86_64-apple-darwin.tar.gz"
      sha256 "7a0a13624e154ceabae4f3a094b86a480816e5f0d082a2fe6282ab27b8f0a272"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.1/hexe-v0.5.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a651423832958f4630f4b7bde2670ed793d5541b5cdc16513137c7c4b69a2fc6"
    end
    on_intel do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.1/hexe-v0.5.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4605a2bb4103a109daa3b0a2c76bce4916c2c36dc39c93d907abc863588a8d9f"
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
