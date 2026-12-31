cask "teleport-desktop" do
  arch arm: "arm64", intel: "x86_64"

  version "0.12.0"
  sha256 arm:   "0fecca68b5630f1a969027834ce6b9f9586ffd8da2de8360bad40820c4baf89b",
         intel: "ad6703b8d4dede2352d0a9c1bed14773a651d598fdfb8dc38742c51a448913ef"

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

  # The host service (docs/system-service.md, "On macOS"): installed, or on an
  # upgrade reloaded with the new app, after every install. It asks for an
  # administrator's password. A failure (no password, e.g. an unattended
  # upgrade) leaves the app installed; the caveats name the command.
  # sudo sets SUDO_USER, which `daemon install` takes as the desktop's user.
  postflight_steps do
    run "Teleport.app/Contents/MacOS/teleport", args: ["daemon", "install"],
        base: :appdir, sudo: true, must_succeed: false
  end

  # Unload and remove both launchd jobs. Homebrew runs this on an upgrade too,
  # before the postflight above loads the new app's jobs.
  uninstall launchctl: [
    "dev.teleport.agent",
    "dev.teleport.daemon",
  ]

  zap trash: [
    "/Library/Application Support/Teleport",
    "/Library/Logs/Teleport",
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

    The host service is installed (and reloaded on every upgrade). If that
    step failed above, run:
      sudo teleport-desktop daemon install
    Once, to share this Mac: set its Teleport account and listen address:
      teleport-desktop host --identity-dir "$HOME/Library/Application Support/Teleport/host" --set-password NAME
      teleport-desktop host-admin config listen 0.0.0.0:4443
  EOS
end
