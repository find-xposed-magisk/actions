# Changelog

[2026-05-21 04:04:02] - Added monthly keepalive workflow, root keepalive marker, and moved xixu-me-xget schedule off the hour.
[2026-11-26 22:27:36] [重构] (.github/workflows/, .github/rm/, .gitignore) - 审计全部 104 个 Actions 工作流与上游仓库状态，将上游 404 的 (文件传输工具)HuayongHu-KV-clipboard _Sync Fork.yaml 及上游空库的 xjh22222228-nav _Sync Fork.yaml 移入 .github/rm/，修复 SagerNet-sing-box _Sync Fork.yaml 的 UPSTREAM_BRANCH 为 testing，并新增 .gitignore 忽略 tmp/
[2026-11-26 23:24:07] [新增] (.github/workflows/batch-sync-fork.yml, sync-repos.json, @Manifest.md) - 落地配置清单驱动的动态矩阵批量同步工作流，并通过 Eynnzerr/TelemetryCleaner (main) -> find-xposed-magisk/TelemetryCleaner (dev) 完成云端 Actions 端到端实测（Run 45847665338 全部成功，dev 分支提交 4d0867c1 与 Release dev_v1.6 同步通过）
[2026-12-13 10:25:21] [重构] (sync-repos.json, sync-repos.jq, .github/workflows/batch-sync-fork.yml, @Manifest.md) - 将配置清单精简为 source/target 两个地址（均兼容 owner/repo 简写与完整 GitHub 链接，target 支持三种写法和多级分支），新增 sync-repos.jq 做归一化校验与同名去重，手工触发改为填写 name 并支持逗号和空格分隔多个，默认分支改为 API 失败时用 git ls-remote 兜底而非猜测 main
[2026-12-13 10:56:14] [重构] (.github/workflows/batch-sync-fork.yml, sync-repos.jq) - 默认分支解析改为三层自适应：带 token 查 API、git ls-remote --symref 读远端声明、最后按 master/main 探测真实存在的分支，main/master/testing 等任意默认分支均按上游实际值走；prepare 步骤 token 回退链改为 MYGITHUB_TOKEN -> GITHUB_TOKEN -> github.token，不再打匿名 60 次/小时的请求
[2026-12-16 22:01:59] [重构] (.github/workflows/, .github/rm/, @Manifest.md) - 将无已验证替代的 0-8-4-miui-auto-tasks 同步工作流移入 .github/rm/ 停用；除 batch-sync-fork.yml（sync-repos.json 驱动）外的 101 个工作流 cron 统一改为每 7 天一次，同步修正 sync_all_to_gitee 注释与 Manifest 调度描述
