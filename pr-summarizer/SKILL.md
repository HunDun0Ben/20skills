---
name: pr-summarizer
description: 为特定日期或日期范围生成 GitHub 拉取请求（PR）摘要。当用户想要了解项目进展、创建每日总结或查看上游更改时使用。例如："summary PRs from the cli remote" 或 "summary pr from cli"。
---

# PR 摘要工具

此技能帮助您获取并总结 GitHub 仓库在特定日期或日期范围内的拉取请求（PR）。
例子: 
- "summary PRs from the cli remote" 和 "summary pr from cli." 代表要查看远程仓库的在本地的名称<remote_name> 为 cli。
- "summary PRs" 代表要查看远程仓库的在本地的名称<remote_name> 为 origin。
## 工作流程

按照以下步骤生成 PR 摘要：

1.  **确定日期范围**：
    - 确定要生成摘要的日期或日期范围。如果未指定，默认为“今天”。
    - 日期格式为 `YYYY-MM-DD`。

2.  **获取 PR**：
    - **工具假设**：默认假设已安装并配置 `git` 和 `gh`。
    - 使用 GitHub CLI (`gh`) 获取在指定时间内创建和关闭的 PR。
    - **获取创建的 PR**：
          ```bash
          gh pr list --repo $(git remote get-url <remote_name> | sed -E 's/.*github.com[:\/]//; s/\.git$//') --state all --search "created:<YYYY-MM-DD>" --json number,title,state,createdAt,author
          ```
    - **获取关闭的 PR**：
          ```bash
          gh pr list --repo $(git remote get-url <remote_name> | sed -E 's/.*github.com[:\/]//; s/\.git$//') --state all --search "closed:<YYYY-MM-DD>" --json number,title,state,closedAt,author
          ```

3.  **处理与总结**：
    - **高层总结**：提供当天整体活动的高层总结（PR 总数、主要关注点）。
    - **完整清单列表**：使用 Markdown 表格列出所有 PR。
    - **包含超链接**：表格中的标题必须是直接指向 PR 的链接，格式为 `[标题](https://github.com/<owner>/<repo>/pull/<number>)`。
    - **状态区分 (Emoji)**：在状态列使用以下 Emoji 区分：
        - 🔵 **OPEN**
        - 🔴 **CLOSED**
        - 🟣 **MERGED**
    - **示例格式**：

      | 编号 | OPEN PRs | 作者 | 状态 |
      | :--- | :--- | :--- | :--- |
      | #123 | [feat: add new feature] (https://github.com/owner/repo/pull/123) | user | 🔵 **OPEN** |

      | 编号 | MERGED/CLOSED PRs | 作者 | 状态 |
      | :--- | :--- | :--- | :--- |
      | #123 | [feat: add new feature] (https://github.com/owner/repo/pull/123) | user | 🟣 **MERGED** |
      | #123 | [feat: add new feature] (https://github.com/owner/repo/pull/123) | user | 🟣 **CLOSED** |

## 原则
- **全量展示**：除非用户明确要求“简要摘要”，否则应在表格中列出所有获取到的 PR。
- **准确性**：使用 `gh` 输出中的确切标题和编号。
- **简洁**：高层总结应简明扼要，关注更改的“是什么”和“为什么”。
- **工具优先**：始终尝试立即使用 `git` 和 `gh`。
- **列表语言** : 全局语言要求 > 提问时携带的语言要求 > 提问使用的语言
- **直接使用示例命令. 不要使用`git remote`check. 不要拆分命令进行执行,bash支持命令替换.**
