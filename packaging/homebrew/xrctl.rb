class Xrctl < Formula
  desc "Inspect XREAL and Rokid AR glasses, display modes and IMU sensors"
  homepage "https://github.com/raydeoliveira/xrctl"
  version "0.2.3"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/xrctl/releases/download/v0.2.3/xrctl-0.2.3-macos-arm64.tar.gz"
    sha256 "9269ab477a759e12cddf274ce43b65f6c89dcdb3e9a144fee562bad35e6f544f"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/xrctl/releases/download/v0.2.3/xrctl-0.2.3-linux-x86_64.tar.gz"
    sha256 "d8d6e87d45cb90a74d7d741effcedb5c40dd77444ce1085c41f125f747514ebc"
  end

  def install
    bin.install "xrctl"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
    doc.install "docs" if Dir.exist?("docs")
  end

  test do
    assert_match "xrctl 0.2.3", shell_output("#{bin}/xrctl --version")
    describe_json = shell_output("#{bin}/xrctl --describe")
    assert_match "\"schema_version\":1", describe_json
    assert_match "0x3318", shell_output("#{bin}/xrctl profiles --vendor xreal --json")
    assert_match "XREAL Air", shell_output("#{bin}/xrctl probe --fixture xreal-air --json")
  end
end
