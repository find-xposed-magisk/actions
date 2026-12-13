# sync-repos.json 解析与校验，供 .github/workflows/batch-sync-fork.yml 调用
#
# 每条配置只需要两个字段：
#   source  上游，写 owner/repo 或完整 GitHub 链接，可带 /tree/<分支>
#           不写分支时自动取该上游自己的默认分支（main、master、testing 之类都按远端声明来，
#           由工作流用 API / git ls-remote --symref 解析后通过 --argjson defs 传入）
#   target  目标，写 仓库/tree/<分支>、owner/仓库/tree/<分支> 或完整 GitHub 链接
# 可选项（都有默认值，平时不用写）：
#   name          默认就是上游的 owner/repo，用于手工触发时点名
#   enabled       默认 true，改 false 即停用这一条
#   sync_fork     默认 true，只同步分支不想管 Release 时改 false
#   sync_release  默认 true
#   docker_build  默认 "NO"
#
# 入参：
#   --arg owner     当前仓库所属 owner，target 只写仓库名时用它补全
#   --argjson defs  上游默认分支映射 {"owner/repo":"main"}
#   --arg tr        手工触发时填写的 name，可逗号或空格分隔多个，空串表示全部
# 输出：{ok:true, count, names, fork:[...], release:[...]} 或 {ok:false, errors:[...]}

def norm: tostring | gsub("^\\s+|\\s+$"; "");

def hpath:
  norm
  | sub("^git@github\\.com:"; "")
  | sub("^ssh://git@github\\.com/"; "")
  | sub("^(https?://)?(www\\.)?github\\.com/"; "")
  | sub("/+$"; "")
  | sub("\\.git$"; "")
  | sub("/+$"; "")
  | gsub("/{2,}"; "/");

def segs: split("/") | map(select(length > 0));

def as_bool($v; $d):
  if $v == null then $d
  elif ($v | type) == "boolean" then $v
  else (($v | tostring | ascii_downcase) as $s
        | ($s != "false" and $s != "no" and $s != "0" and $s != ""))
  end;

def parse_entry:
  . as $e
  | (($e.source // $e.upstream // "") | hpath) as $sp
  | (($e.target // $e.destination // "") | hpath) as $tp
  | ($sp | segs) as $s
  | ($tp | segs) as $t
  | ($s | index("tree")) as $si
  | ($t | index("tree")) as $ti
  | {
      enabled: as_bool($e.enabled; true),
      sync_fork: as_bool($e.sync_fork; true),
      sync_release: as_bool($e.sync_release; true),
      docker_build: (($e.docker_build // "NO") | tostring | ascii_upcase),
      source: $sp,
      target: $tp,
      original_owner: ($s[0] // ""),
      original_repository: ($s[1] // ""),
      upstream_branch: (if $si == null then "" else ($s[($si + 1):] | join("/")) end),
      my_owner: (if $ti == null then "" elif $ti == 2 then $t[0] else $owner end),
      myoriginal_repository: (if $ti == null then "" else $t[$ti - 1] end),
      my_branch: (if $ti == null then "" else ($t[($ti + 1):] | join("/")) end),
      opt_name: (($e.name // "") | norm)
    }
  | if ($s | length) < 2 then . + {error: "source 至少要写 owner/repo"}
    elif ($si == null and ($s | length) > 2) then . + {error: "source 只支持 owner/repo 或 owner/repo/tree/分支"}
    elif ($si != null and $si != 2) then . + {error: "source 只支持 owner/repo 或 owner/repo/tree/分支"}
    elif ($si != null and .upstream_branch == "") then . + {error: "source 的 /tree/ 后面没写分支"}
    elif $ti == null then . + {error: "target 必须写成 仓库/tree/分支、owner/仓库/tree/分支 或完整 GitHub 链接"}
    elif ($ti != 1 and $ti != 2) then . + {error: "target 的 tree 前面只能有 1 段或 2 段"}
    elif (.my_branch == "") then . + {error: "target 缺少分支名"}
    else . end;

def tokens:
  ($tr // "")
  | [ splits("[,\\s]+") ]
  | map(select(length > 0))
  | map(hpath | ascii_downcase);

# 每个令牌同时保留完整形式和去掉 /tree/<分支> 之后的形式
def variants: [ .[] | ., (split("/tree/") | .[0]) ] | unique;

def picker($t):
  . as $e
  | ($e.original_owner + "/" + $e.original_repository | ascii_downcase) as $src
  | ($e.original_repository | ascii_downcase) as $short
  | ($e.my_owner + "/" + $e.myoriginal_repository | ascii_downcase) as $dst
  | ($e.my_owner + "/" + $e.myoriginal_repository + "/tree/" + $e.my_branch | ascii_downcase) as $dstfull
  | {
      exact: (($t | length) == 0
              or ($t | index($src) != null)
              or ($t | index($src + "/tree/" + ($e.upstream_branch | ascii_downcase)) != null)
              or ($t | index($dst) != null)
              or ($t | index($dstfull) != null)
              or ($t | index($e.name | ascii_downcase) != null)),
      loose: (($t | index($short) != null) or ($t | index($e.myoriginal_repository | ascii_downcase) != null))
    };

(if type != "array" then error("sync-repos.json 顶层必须是数组") else . end)
| [ .[] | parse_entry ] as $all
| [ $all[] | select(.error != null) ] as $bad
| if ($bad | length) > 0 then
    { ok: false, errors: [ $bad[] | {source, target, error} ] }
  else
    [ $all[]
      | if .upstream_branch == "" then
          # 查不到就留空，交给 sync 阶段用 git ls-remote 兜底，避免猜成 main 猜错
          .upstream_branch = ($defs[(.original_owner + "/" + .original_repository)] // "")
        else . end
    ] as $filled
    | [ $filled[]
        | (.original_owner + "/" + .original_repository) as $src
        | . + {key: $src,
               name: (if .opt_name != "" then .opt_name else $src end),
               label: ($src + " -> " + .myoriginal_repository + "/" + .my_branch)}
      ] as $draft
    | tokens as $tkraw
    | ($tkraw | variants) as $tk
    | [ $draft[] | select(.enabled) | . + {m: picker($tk)} ] as $scored
    | [ $scored[] | select(.m.exact) ] as $exact
    | (if ($exact | length) > 0 then $exact else [ $scored[] | select(.m.loose) ] end) as $hit
    | [ $hit[]
        | del(.m, .opt_name, .error)
        | (.key + "=>" + .my_owner + "/" + .myoriginal_repository + "/tree/" + .my_branch) as $id
        | . + {id: $id}
      ] as $raw
    | (reduce $raw[] as $e ({seen: [], out: []};
         if any(.seen[]; . == $e.id)
         then .
         else {seen: (.seen + [$e.id]), out: (.out + [$e])}
         end
       ) | .out) as $final
    | {
        ok: true,
        count: ($final | length),
        names: [ $final[].name ],
        labels: [ $final[].label ],
        fork: [ $final[] | select(.sync_fork)
                | {name, label, original_owner, original_repository, my_owner,
                   myoriginal_repository, upstream_branch, my_branch, docker_build} ],
        release: [ $final[] | select(.sync_release)
                   | {name, label, original_owner, original_repository, my_owner,
                      myoriginal_repository, upstream_branch, my_branch, docker_build} ]
      }
  end
