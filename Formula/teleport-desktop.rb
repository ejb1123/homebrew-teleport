class TeleportDesktop < Formula
  desc "Remote desktop host and client over Media over QUIC"
  homepage "https://github.com/ejb1123/teleport"
  url "https://github.com/ejb1123/teleport/releases/download/v0.11.0/teleport-0.11.0-x86_64-linux.tar.gz"
  sha256 "daafaf82319d8bfa96af4de0da5638c1ed6db6ac173756274fb83c55213e0adc"
  license :cannot_represent

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    libexec.install Dir["*"]
    (bin/"teleport-desktop").write <<~SH
      #!/bin/sh
      exec "#{libexec}/AppRun" "$@"
    SH
    share.install_symlink libexec/"usr/share/applications", libexec/"usr/share/icons"
    pkgshare.install_symlink libexec/"usr/share/teleport/system"
  end

  def caveats
    <<~EOS
      The command is `teleport-desktop` (homebrew-core's `teleport` is
      Gravitational's). The client and launcher need nothing else.

      Running the host needs system setup Homebrew does not do: the files in
        #{opt_pkgshare}/system
      (systemd user unit, udev rules for virtual gamepads, UDP buffer sysctl).
      The .deb, .rpm and Arch packages install them; see
        https://github.com/ejb1123/teleport/blob/main/docs/distribution.md
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/teleport-desktop --version")
    system bin/"teleport-desktop", "doctor"
  end
end
