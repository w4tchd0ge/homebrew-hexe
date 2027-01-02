class Hexe < Formula
  desc "Web security workbench in your terminal: proxy, replay, fuzzer and scanner"
  homepage "https://www.hexe-proxy.com"
  version "0.5.3"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.3/hexe-v0.5.3-aarch64-apple-darwin.tar.gz"
      sha256 "73d41f84ed180d6e2da0d4f658ae52ee5265369e0a157fecc8f362a4dc48c349"
    end
    on_intel do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.3/hexe-v0.5.3-x86_64-apple-darwin.tar.gz"
      sha256 "8992e1780ed8d3ea5eb20aeb61700b76585539ce14ad6ff53e2934a4748fd07c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.3/hexe-v0.5.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b365b2ad84e747cae548b7a29b76c48eba70daf17e33f027ea9d4d2d677ed9da"
    end
    on_intel do
      url "https://github.com/w4tchd0ge/HEXE/releases/download/v0.5.3/hexe-v0.5.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "31398fdde61310604436bbaada1694c171a5a29f06c7b78dc837dd7b59c00940"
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
