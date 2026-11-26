| Module Name | Relative Path | Functionality | Dependencies |
| --- | --- | --- | --- |
| Keep Actions Active | .github/workflows/keep-actions-active.yml | Updates the root keepalive marker monthly and commits it to keep repository activity current. | GitHub Actions, actions/checkout@v4, GITHUB_TOKEN contents write permission |
| xixu-me-xget Sync Fork | .github/workflows/(web_proxy)-xixu-me-xget _Sync Fork.yaml | Syncs xixu-me/xget fork and release data; schedule moved off the hour to reduce cron congestion. | GitHub Actions, actions/checkout@v2, actions/setup-node@v2 |
| Keepalive Marker | keepalive.txt | Stores the latest keepalive timestamp. | keep-actions-active workflow |
| Batch Sync Fork (Config Matrix) | .github/workflows/batch-sync-fork.yml | Config-driven dynamic matrix workflow syncing fork branches and releases for newly added repositories without creating per-repo YAML files. | GitHub Actions, sync-repos.json, actions/checkout@v4, actions/setup-node@v4, jq |
| Batch Sync Repo List | sync-repos.json | Declarative JSON list of upstream/target repository sync rules consumed by batch-sync-fork.yml. | batch-sync-fork.yml |
