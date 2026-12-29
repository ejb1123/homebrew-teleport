cask "teleport-desktop" do
  arch arm: "arm64", intel: "x86_64"

  version "0.10.0"
  sha256 arm:   "ec9b44f5d1e809690ad6de23e61a6b04d95df07a10e79ecb270a87a4ea8778fa",
         intel: "5ddb1e988de1d7ce2cae90367f1956e1f63d1ad6b74a4043187520c6da263c25"

  url "https://github.com/ejb1123/teleport/releases/download/v#{version}/Teleport-#{version}-#{arch}.dmg"
  name "Teleport"
  desc "Remote desktop client for Linux hosts over Media over QUIC"
  homepage "https://github.com/ejb1123/teleport"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The bundled Homebrew libraries from the macos-14 runner set the floor
  # (tools/macos-app.sh copies their minos into LSMinimumSystemVersion).
  depends_on macos: :sonoma

  app "Teleport.app"
  binary "#{appdir}/Teleport.app/Contents/MacOS/teleport", target: "teleport-desktop"

  zap trash: [
    "~/Library/Application Support/Teleport",
    "~/Library/Caches/Teleport",
    "~/Library/Preferences/dev.teleport.Teleport.plist",
    "~/Library/Saved Application State/dev.teleport.Teleport.savedState",
  ]

  caveats <<~EOS
    Unless this release was notarised, Teleport.app is only ad-hoc signed and
    macOS refuses to open it. Right-click Teleport in Applications and choose
    Open, or run:
      xattr -dr com.apple.quarantine #{appdir}/Teleport.app

    The command-line client is linked as `teleport-desktop`.
  EOS
end
