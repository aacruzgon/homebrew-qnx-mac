# qnx-mac's formula. The layout it installs is the one qnx-mac's tests/install.sh builds and checks:
# keep the two in step.
class QnxMac < Formula
  desc "Build QNX 8.0 programs natively on Apple Silicon Macs and run them in QEMU"
  homepage "https://github.com/aacruzgon/qnx-mac"
  url "https://github.com/aacruzgon/qnx-mac/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "202a992b72d81cfdf234cd1832e34f7ab30288a6b930b5c151031e0e8aba6b35"
  license "Apache-2.0"
  head "https://github.com/aacruzgon/qnx-mac.git", branch: "main"

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on "lld"
  depends_on "llvm"
  depends_on :macos
  depends_on "qemu"

  def install
    # The MCP server, built here so that users need no Rust; qnx-mac runs it from libexec/qnx-mac.
    system "cargo", "install", *std_cargo_args(root: buildpath/"mcp-install", path: "mcp")
    (libexec/"qnx-mac").install buildpath/"mcp-install/bin/qnx-mac-mcp"

    # A checkout's relative layout: bin/qnx-clang -> ../libexec/qnx-mac/qnx-clang, and
    # share/qnx-mac/qnx-mac.toolchain.cmake finds ../../bin. The tools image's build context and the
    # Agent Skill move to where qnx-mac looks for them in an installation.
    (libexec/"qnx-mac").install Dir["libexec/qnx-mac/*"]
    (libexec/"qnx-mac").install "container"
    (share/"qnx-mac").install Dir["share/qnx-mac/*"]
    (share/"qnx-mac").install "skills"
    pkgshare.install "examples"
    bin.install Dir["bin/*"]

    # Paths that qnx-mac writes into editors', MCP clients' and projects' files name opt_prefix,
    # which outlives upgrades, rather than this version's Cellar folder, which brew cleanup deletes.
    (libexec/"qnx-mac/install.conf").write <<~EOS
      QNX_MAC_INSTALL=homebrew
      QNX_MAC_STABLE_ROOT=#{opt_prefix}
      QNX_MAC_VERSION=#{version}
    EOS
  end

  def caveats
    <<~EOS
      qnx-mac also needs a Docker-compatible runtime that runs linux/amd64 images,
      such as OrbStack (brew install --cask orbstack) or Docker Desktop, and your
      own QNX SDP 8.0 license from myQNX (the free non-commercial one works).
      Then download the QNX Software Center for Linux Hosts into ~/Downloads and run:
        qnx-mac setup
        qnx-mac doctor
      After brew upgrade, run qnx-mac doctor: it says what else to update.
      brew uninstall leaves the SDP, the VM images and your cores in place:
      run qnx-mac uninstall first to list and remove them.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/qnx-mac --version")
    assert_equal "aarch64-unknown-nto-qnx8.0.0", shell_output("#{bin}/qnx-clang -dumpmachine").strip
    assert_match "qnx-mac-mcp", shell_output("#{libexec}/qnx-mac/qnx-mac-mcp --version 2>&1")
    assert_path_exists libexec/"qnx-mac/container/Dockerfile"
    assert_path_exists pkgshare/"skills/qnx-mac/SKILL.md"
    # No container runtime, SDP or target files here: doctor says so as JSON, and exits 1.
    ENV["QNX_MAC_HOME"] = testpath/"home"
    output = shell_output("#{bin}/qnx-mac doctor --json", 1)
    assert_match "\"ok\":false", output
    assert_match "\"version\":\"#{version}\"", output
  end
end
