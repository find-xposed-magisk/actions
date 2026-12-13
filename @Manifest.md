| Module Name | Relative Path | Functionality | Dependencies |
| --- | --- | --- | --- |
| Keep Actions Active | .github/workflows/keep-actions-active.yml | Updates the root keepalive marker monthly and commits it to keep repository activity current. | GitHub Actions, actions/checkout@v4, GITHUB_TOKEN contents write permission |
| xixu-me-xget Sync Fork | .github/workflows/(web_proxy)-xixu-me-xget _Sync Fork.yaml | Syncs xixu-me/xget fork and release data; schedule moved off the hour to reduce cron congestion. | GitHub Actions, actions/checkout@v2, actions/setup-node@v2 |
| Keepalive Marker | keepalive.txt | Stores the latest keepalive timestamp. | keep-actions-active workflow |
| Batch Sync Fork (Config Matrix) | .github/workflows/batch-sync-fork.yml | Config-driven dynamic matrix workflow; resolves upstream default branches, filters by manually supplied name, and syncs fork branches plus releases without per-repo YAML files. | GitHub Actions, sync-repos.json, sync-repos.jq, actions/checkout@v4, actions/setup-node@v4, jq |
| Batch Sync Repo List | sync-repos.json | Declarative JSON list with only source and target per entry; both accept owner/repo shorthand or full GitHub URLs. | batch-sync-fork.yml, sync-repos.jq |
| Sync Config Parser | sync-repos.jq | jq program normalizing source/target URLs, filling the default owner and upstream branch, de-duplicating entries, and matching the manual trigger name. | jq, sync-repos.json |
