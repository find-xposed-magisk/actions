# Changelog

[2026-05-21 04:04:02] - Added monthly keepalive workflow, root keepalive marker, and moved xixu-me-xget schedule off the hour.
[2026-11-26 22:27:36] [重构] (.github/workflows/, .github/rm/, .gitignore) - 审计全部 104 个 Actions 工作流与上游仓库状态，将上游 404 的 (文件传输工具)HuayongHu-KV-clipboard _Sync Fork.yaml 及上游空库的 xjh22222228-nav _Sync Fork.yaml 移入 .github/rm/，修复 SagerNet-sing-box _Sync Fork.yaml 的 UPSTREAM_BRANCH 为 testing，并新增 .gitignore 忽略 tmp/
[2026-11-26 23:24:07] [新增] (.github/workflows/batch-sync-fork.yml, sync-repos.json, @Manifest.md) - 落地配置清单驱动的动态矩阵批量同步工作流，并通过 Eynnzerr/TelemetryCleaner (main) -> find-xposed-magisk/TelemetryCleaner (dev) 完成云端 Actions 端到端实测（Run 45847665338 全部成功，dev 分支提交 4d0867c1 与 Release dev_v1.6 同步通过）
