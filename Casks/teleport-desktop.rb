cask "teleport-desktop" do
  arch arm: "arm64", intel: "x86_64"

  version "0.11.0"
  sha256 arm:   "3551c214f73948e8ed6094094273c36e1f58fdafaf3b2277423573fbbfc18e01",
         intel: "922c173996cd8b7ab94472a2d8a55c8933c2202b9d5e39dcb24a19af705f681b"

  url "https://github.com/ejb1123/teleport/releases/download/v#{version}/Teleport-#{version}-#{arch}.dmg"
  name "Teleport"
  desc "Remote desktop client for Linux hosts over Media over QUIC"
  homepage "https://github.com/ejb1123/teleport"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The floor is the app's LSMinimumSystemVersion, which tools/macos-app.sh
  # copies from the binary: 14.0 with the release runners' Homebrew libraries.
  # Check a release's Info.plist before lowering it.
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
