# Homebrew formula for the kimjj81/homebrew-tap repository (Formula/quickframer.rb).
# On each release: update `url` to the new tag and `sha256` to
#   curl -L <url> | shasum -a 256
class Quickframer < Formula
  desc "Frame photos with camera, lens and exposure info, from a Finder Quick Action"
  homepage "https://github.com/studiojin-dev/QuickFramer"
  url "https://github.com/studiojin-dev/QuickFramer/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "01ece81a8aaac2d65ae6ab7fd516a21530d189cf9a7212e6279989791b31ceee"
  license "MIT"
  head "https://github.com/studiojin-dev/QuickFramer.git", branch: "main"

  depends_on xcode: ["15.0", :build]
  depends_on macos: :ventura

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin.install ".build/release/quickframer"
  end

  def caveats
    <<~EOS
      To add "Add EXIF Frame (QuickFramer)" to Finder's right-click Quick Actions:
        quickframer install-quick-action
      Remove it with:
        quickframer uninstall-quick-action
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/quickframer --version")
  end
end
