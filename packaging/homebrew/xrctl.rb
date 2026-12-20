class Xrctl < Formula
  desc "Inspect XREAL and Rokid AR glasses, display modes and IMU sensors"
  homepage "https://github.com/raydeoliveira/xrctl"
  version "0.2.1"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/xrctl/releases/download/v0.2.1/xrctl-0.2.1-macos-arm64.tar.gz"
    sha256 "b763347b074080f1705d5c23ceda8fc566c937844230941c0cbbed5f5d45d055"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/xrctl/releases/download/v0.2.1/xrctl-0.2.1-linux-x86_64.tar.gz"
    sha256 "a4a4c80790053fe29f16311025356584abbfb89c0778d4c27cebf167ba5b6927"
  end

  def install
    bin.install "xrctl"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
    doc.install "docs" if Dir.exist?("docs")
  end

  test do
    assert_match "xrctl 0.2.1", shell_output("#{bin}/xrctl --version")
    describe_json = shell_output("#{bin}/xrctl --describe")
    assert_match "\"schema_version\":1", describe_json
    assert_match "0x3318", shell_output("#{bin}/xrctl profiles --vendor xreal --json")
    assert_match "XREAL Air", shell_output("#{bin}/xrctl probe --fixture xreal-air --json")
  end
end
