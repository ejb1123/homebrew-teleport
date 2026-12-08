cask "teleport-desktop" do
  arch arm: "arm64", intel: "x86_64"

  version "0.7.0"
  sha256 arm:   "e4f2e43fd5c6af2feb7893d45a3d88974db78d89c1c89a016956e322ba60ee7c",
         intel: "82ba925e6ddd925f8d234fe4c953e77324d9a7179ad492c9898342db3f544878"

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
