class Xrctl < Formula
  desc "Inspect XREAL and Rokid AR glasses, display modes and IMU sensors"
  homepage "https://github.com/raydeoliveira/xrctl"
  version "0.2.0"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/xrctl/releases/download/v0.2.0/xrctl-0.2.0-macos-arm64.tar.gz"
    sha256 "6626d6154b4280a9fb6dc50c3c956e41b64ab2b7eb051bfb46a1911a1227a3ca"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/xrctl/releases/download/v0.2.0/xrctl-0.2.0-linux-x86_64.tar.gz"
    sha256 "88209ceec3e8db93ec3ce744c3fe788e4dd8df9109cd56c9338c724a926d484a"
  end

  def install
    bin.install "xrctl"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "xrctl 0.2.0", shell_output("#{bin}/xrctl --version")
    describe_json = shell_output("#{bin}/xrctl --describe")
    assert_match "\"schema_version\":1", describe_json
    assert_match "0x3318", shell_output("#{bin}/xrctl profiles --vendor xreal --json")
    assert_match "XREAL Air", shell_output("#{bin}/xrctl probe --fixture xreal-air --json")
  end
end
