cask "salt" do
  arch arm: "arm64", intel: "x86_64"

  version "3008.7"
  sha256 arm:   "e36579be07c3fd6c16f85ebdb58f2b62196dabefc1486b44c22ed7cb283d3adf",
         intel: "81dec2a904fa3bb39b5aca7c08ccdc519563998aeeb2532a08f308e0bf675420"

  url "https://github.com/saltstack/salt/releases/download/v#{version}/salt-#{version}-py3-#{arch}.pkg"
  name "Salt #{version} LTS"
  desc "Automation and infrastructure management engine"
  homepage "https://saltproject.io/"

  livecheck do
    url :url
    regex(/^v?(\d+\.\d+(?:-\d+)?)$/i)
  end

  depends_on :macos

  pkg "salt-#{version}-py3-#{arch}.pkg"

  postflight_steps do
    run "/bin/sh",
        args:         [
          "-c",
          <<~SH,
            for daemon in api master minion syndic; do
              plist="/Library/LaunchDaemons/com.saltstack.salt.${daemon}.plist"
              plutil -insert EnvironmentVariables -dictionary "$plist" 2>/dev/null
              plutil -replace EnvironmentVariables.HOMEBREW_PREFIX -string "{{HOMEBREW_PREFIX}}" "$plist"
              plutil -replace EnvironmentVariables.PATH \\
                -string "{{HOMEBREW_PREFIX}}/bin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" "$plist"
            done
            # The pkg has already started the minion with the unpatched plist. bootout can return
            # before the minion exits, so retry until launchd accepts it again.
            minion="com.saltstack.salt.minion"
            launchctl bootout "system/${minion}"
            for _ in $(seq 30); do
              launchctl bootstrap system "/Library/LaunchDaemons/${minion}.plist" 2>/dev/null && break
              sleep 1
            done
          SH
        ],
        sudo:         true,
        must_succeed: false
  end

  uninstall launchctl: [
              "com.saltstack.salt.api",
              "com.saltstack.salt.master",
              "com.saltstack.salt.minion",
              "com.saltstack.salt.syndic",
            ],
            pkgutil:   "com.saltstack.salt"

  zap trash: "/etc/salt"

  caveats do
    <<~CAVEATS
      Included services:

      sudo launchctl load -w /Library/LaunchDaemons/com.saltstack.salt.api.plist
      sudo launchctl load -w /Library/LaunchDaemons/com.saltstack.salt.master.plist
      sudo launchctl load -w /Library/LaunchDaemons/com.saltstack.salt.minion.plist
      sudo launchctl load -w /Library/LaunchDaemons/com.saltstack.salt.syndic.plist
    CAVEATS
  end
end
