# Rewards Script for Windows

This Windows distribution adds a bilingual guided installer, manual sign-in
setup, and a launcher with an update prompt to TheNetsky's Microsoft Rewards
Script. The source is licensed under GPL-3.0-or-later. See [LICENSE](LICENSE).

[Original project](https://github.com/TheNetsky/Microsoft-Rewards-Script)

## Publishing

This source snapshot is custom version 1.0.5. Publish stable tags
in boboman-188/rewards-script-windows. A tag must match the version in
release-channel.json, for example v1.0.5.
The launcher checks that repository for stable releases and asks before
installing an update. Anyone can download the public release without signing in.
Attach the standalone Windows installer to your first release for new installs.

Keep the account .env, config.json, browser data, and session databases on
the user's PC. The included env.example and config.example.json are templates.
