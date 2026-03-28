# OpenSpec 深入学习：规范驱动开发框架详解

> 本文是 OpenSpec 的深度学习笔记，帮助你理解这个专为 AI 编码助手设计的规范驱动开发框架。

---

## 一、OpenSpec 是什么？

### 1.1 背景与问题

AI 编码助手（如 Claude Code、Cursor、Copilot）越来越强大，但存在一个核心问题：**需求往往只存在于聊天历史中**。这导致：

- AI 的输出不可预测
- 人机对齐困难
- 需求变更时难以追踪
- 团队协作缺乏共识

### 1.2 OpenSpec 的解决方案

OpenSpec 是一个**规范驱动开发（Spec-Driven Development, SDD）框架**，专门为 AI 编码助手设计。核心理念：

```
在写代码之前，先在规范层面对齐"做什么"
```

### 1.3 设计哲学

OpenSpec 的四个核心原则：

| 原则 | 含义 |
|------|------|
| **fluid not rigid** | 流畅而非僵化 — 没有严格的阶段门禁 |
| **iterative not waterfall** | 迭代而非瀑布 — 边学边做，边做边改 |
| **easy not complex** | 简单而非复杂 — 轻量设置，最小仪式 |
| **brownfield-first** | 既有项目优先 — 适用于现有代码库 |

---

## 二、核心概念

### 2.1 目录结构

OpenSpec 在项目中创建一个 `openspec/` 目录，包含两大部分：

```
openspec/
├── specs/              # Source of Truth — 当前系统的行为规范
│   ├── auth/
│   │   └── spec.md     # 认证行为规范
│   ├── payments/
│   │   └── spec.md     # 支付处理规范
│   └── ui/
│       └── spec.md     # UI 行为规范
│
└── changes/            # 变更提案
    ├── add-dark-mode/  # 活跃变更
    │   ├── proposal.md # 为什么做、做什么
    │   ├── design.md   # 技术方案
    │   ├── tasks.md    # 实施清单
    │   └── specs/      # Delta 规范
    │       └── ui/spec.md
    │
    └── archive/        # 已完成变更
        └── 2025-01-23-add-dark-mode/
```

**关键设计**：
- `specs/` 是系统的"真相源" — 描述当前行为
- `changes/` 是工作区 — 每个变更独立文件夹，可并行开发
- `archive/` 是历史记录 — 保留完整的变更上下文

### 2.2 Specs（规范）

Specs 描述系统当前行为，包含 **Requirements（需求）** 和 **Scenarios（场景）**：

```markdown
# Auth Specification

## Purpose
Authentication and session management for the application.

## Requirements

### Requirement: User Authentication
The system SHALL issue a JWT token upon successful login.

#### Scenario: Valid credentials
- GIVEN a user with valid credentials
- WHEN the user submits login form
- THEN a JWT token is returned
- AND the user is redirected to dashboard

#### Scenario: Invalid credentials
- GIVEN invalid credentials
- WHEN the user submits login form
- THEN an error message is displayed
- AND no token is issued

### Requirement: Session Expiration
The system MUST expire sessions after 30 minutes of inactivity.

#### Scenario: Idle timeout
- GIVEN an authenticated session
- WHEN 30 minutes pass without activity
- THEN the session is invalidated
- AND the user must re-authenticate
```

**关键要素**：

| 元素 | 用途 |
|------|------|
| `## Purpose` | 该规范领域的高层描述 |
| `### Requirement:` | 系统必须有的具体行为 |
| `#### Scenario:` | 需求的具体示例 |
| SHALL/MUST/SHOULD | RFC 2119 关键词，表示需求强度 |

**RFC 2119 关键词**：
- **MUST/SHALL** — 绝对要求
- **SHOULD** — 推荐，但允许例外
- **MAY** — 可选

**Spec 应该包含什么**：
- ✅ 可观察的行为（用户或下游系统依赖的）
- ✅ 输入、输出、错误条件
- ✅ 外部约束（安全、隐私、可靠性）
- ✅ 可测试或可验证的场景

**Spec 不应该包含什么**：
- ❌ 内部类/函数名
- ❌ 库或框架选择
- ❌ 逐步实现细节
- ❌ 详细执行计划（这些属于 `design.md` 或 `tasks.md`）

### 2.3 Delta Specs（增量规范）

这是 OpenSpec 最重要的创新之一。**Delta Specs 只描述变化**，而不是重写整个规范：

```markdown
# Delta for Auth

## ADDED Requirements

### Requirement: Two-Factor Authentication
The system MUST support TOTP-based two-factor authentication.

#### Scenario: 2FA enrollment
- GIVEN a user without 2FA enabled
- WHEN the user enables 2FA in settings
- THEN a QR code is displayed for authenticator app setup
- AND the user must verify with a code before activation

## MODIFIED Requirements

### Requirement: Session Expiration
The system MUST expire sessions after 15 minutes of inactivity.

> Previously: 30 minutes

#### Scenario: Idle timeout
- GIVEN an authenticated session
- WHEN 15 minutes pass without activity
- THEN the session is invalidated

## REMOVED Requirements

### Requirement: Remember Me

> Deprecated in favor of 2FA. Users should re-authenticate each session.
```

**Delta Sections 含义**：

| Section | 含义 | Archive 时发生 |
|---------|------|---------------|
| `## ADDED Requirements` | 新行为 | 追加到主规范 |
| `## MODIFIED Requirements` | 变更行为 | 替换现有需求 |
| `## REMOVED Requirements` | 废弃行为 | 从主规范删除 |

**为什么用 Delta 而不是完整 Specs**：

1. **清晰** — Delta 精确展示变化，无需心算 diff
2. **避免冲突** — 两个变更可以修改同一 spec 文件的不同需求
3. **审查效率** — 审查者只看变化，不看未改动的上下文
4. **适用既有项目** — 大多数工作修改现有行为，Delta 让修改变成一等公民
### 2.4 Artifacts（产物）

每个 Change 包含多个 Artifacts，它们形成依赖关系：

```
proposal ───► specs ───► design ───► tasks ───► implement
   │           │           │           │
 why/what   what's      how        steps
            changing
```

#### Proposal（提案）

提案捕获 **Intent（意图）**、**Scope（范围）** 和 **Approach（方法）**：

```markdown
# Proposal: Add Dark Mode

## Intent
Users have requested a dark mode option to reduce eye strain during 
nighttime usage and match system preferences.

## Scope

In scope:
- Theme toggle in settings
- System preference detection
- Persist preference in localStorage

Out of scope:
- Custom color themes (future work)
- Per-page theme overrides

## Approach
Use CSS custom properties for theming with a React context for state 
management. Detect system preference on first load, allow manual override.
```

#### Design（设计）

设计捕获 **技术方案** 和 **架构决策**：

```markdown
# Design: Add Dark Mode

## Technical Approach
Theme state managed via React Context to avoid prop drilling. 
CSS custom properties enable runtime switching without class toggling.

## Architecture Decisions

### Decision: Context over Redux
Using React Context for theme state because:
- Simple binary state (light/dark)
- No complex state transitions
- Avoids adding Redux dependency

### Decision: CSS Custom Properties
Using CSS variables instead of CSS-in-JS because:
- Works with existing stylesheet
- No runtime overhead
- Browser-native solution

## Data Flow
```
ThemeProvider (context)
       │
       ▼
ThemeToggle ◄──► localStorage
       │
       ▼
CSS Variables (applied to :root)
```

## File Changes
- `src/contexts/ThemeContext.tsx` (new)
- `src/components/ThemeToggle.tsx` (new)
- `src/styles/globals.css` (modified)
```

#### Tasks（任务）

任务是 **实施清单** — 带复选框的具体步骤：

```markdown
# Tasks

## 1. Theme Infrastructure
- [ ] 1.1 Create ThemeContext with light/dark state
- [ ] 1.2 Add CSS custom properties for colors
- [ ] 1.3 Implement localStorage persistence
- [ ] 1.4 Add system preference detection

## 2. UI Components
- [ ] 2.1 Create ThemeToggle component
- [ ] 2.2 Add toggle to settings page
- [ ] 2.3 Update Header to include quick toggle

## 3. Styling
- [ ] 3.1 Define dark theme color palette
- [ ] 3.2 Update components to use CSS variables
- [ ] 3.3 Test contrast ratios for accessibility
```

---

## 三、OPSX 工作流

OPSX 是 OpenSpec 的标准工作流，采用 **"动作而非阶段"** 的设计理念。

### 3.1 核心理念

**传统工作流的问题**：

```
PLANNING ────────► IMPLEMENTING ────────► DONE
    │                   │
    └── "无法回头" ─────┘
```

**OPSX 的解决方案**：

```
proposal ──► specs ──► design ──► tasks ──► implement
    │          │          │          │
    └──────────┴──────────┴──────────┘
              任意顺序，随时可更新
```

关键原则：
- **动作，不是阶段** — 命令是可以做的事，不是被困在的阶段
- **依赖是使能者** — 显示什么可以做，不是下一步必须做什么

### 3.2 核心命令（Core Profile）

默认安装使用 `core` profile，包含四个核心命令：

| 命令 | 功能 | 用途 |
|------|------|------|
| `/opsx:propose` | 创建变更 + 规划产物 | 快速默认路径 |
| `/opsx:explore` | 探索想法、调查问题 | 需求不明确时 |
| `/opsx:apply` | 实施任务 | 准备写代码时 |
| `/opsx:archive` | 归档完成变更 | 所有工作完成时 |

**典型流程**：

```
/opsx:propose ──► /opsx:apply ──► /opsx:archive
     │                 │              │
   规划              实施            归档
```

### 3.3 扩展命令

如果需要更精细的控制，可以启用扩展命令：

| 命令 | 功能 |
|------|------|
| `/opsx:new` | 创建变更脚手架 |
| `/opsx:continue` | 创建下一个 artifact（逐步创建） |
| `/opsx:ff` | Fast-forward：一次性创建所有规划产物 |
| `/opsx:verify` | 验证实现是否匹配规范 |
| `/opsx:sync` | 同步 delta specs 到主规范 |
| `/opsx:bulk-archive` | 批量归档多个变更 |
| `/opsx:onboard` | 引导式端到端演练 |

**启用方式**：

```bash
openspec config profile
openspec update
```
### 3.4 工作流模式

#### Quick Feature（快速功能）

当你清楚要做什么，直接执行：

```
/opsx:new ──► /opsx:ff ──► /opsx:apply ──► /opsx:archive
```

**示例对话**：

```
You: /opsx:new add-logout-button
AI:  Created openspec/changes/add-logout-button/
     Ready to create: proposal

You: /opsx:ff
AI:  Creating all planning artifacts...
     ✓ proposal.md
     ✓ specs/
     ✓ design.md
     ✓ tasks.md
     Ready for implementation!

You: /opsx:apply
AI:  Working through tasks...
     ✓ Added logout button to header
     ✓ Implemented session clearing
     ✓ Added confirmation dialog
     All tasks complete!

You: /opsx:archive
AI:  ✓ Merged specs
     ✓ Archived change
```

**适用场景**：小到中型功能、bug 修复、简单变更

#### Exploratory（探索式）

当需求不明确，需要先调查：

```
/opsx:explore ──► /opsx:new ──► /opsx:continue ──► ... ──► /opsx:apply
```

**示例对话**：

```
You: /opsx:explore
AI:  What would you like to explore?

You: I want to improve page load performance but I'm not sure 
     where the bottlenecks are.

AI:  Let me help investigate...
     [Analyzes bundle sizes, identifies slow queries, reviews render patterns]
     
     I found three main bottlenecks:
     1. Large unoptimized images
     2. Synchronous data fetching in ProductList
     3. Re-renders from context changes
     
     Which would you like to address first?

You: Let's tackle the data fetching issue.
You: /opsx:new optimize-product-list-fetching

AI:  Created change. Ready to create: proposal

You: /opsx:continue
AI:  Creating proposal based on our exploration...
     [Writes proposal incorporating investigation insights]
```

**适用场景**：性能优化、调试、架构决策、需求不明确

#### Parallel Changes（并行变更）

同时处理多个变更：

```
Change A: /opsx:new ──► /opsx:ff ──► /opsx:apply (进行中)
                                    │
                                    │ context switch
                                    ▼
Change B: /opsx:new ──► /opsx:ff ──► /opsx:apply
```

**示例**：

```
You: I'm working on add-dark-mode but got pulled into a bug fix
You: /opsx:new fix-login-redirect
AI:  Created openspec/changes/fix-login-redirect/

You: /opsx:ff
AI:  ✓ Created planning artifacts

You: /opsx:apply
AI:  Working on fix-login-redirect...
     [Implements the fix]
     All tasks complete!

You: /opsx:archive
AI:  ✓ Archived fix-login-redirect

You: Let's get back to dark mode
You: /opsx:apply add-dark-mode
AI:  Resuming add-dark-mode...
     Picking up at task 2.3: Update Header...
```

**适用场景**：并行工作流、紧急中断、团队协作

### 3.5 验证与归档

#### Verify：检查工作

```
You: /opsx:verify
AI:  Verifying add-auth...

     COMPLETENESS
     ✓ All 12 tasks in tasks.md are checked
     ✓ All requirements in specs have corresponding code
     ⚠ Scenario "Session timeout after inactivity" not tested

     CORRECTNESS
     ✓ Implementation matches spec intent
     ✓ Edge cases from scenarios are handled
     ✓ Error states match spec definitions

     COHERENCE
     ✓ Design decisions reflected in code structure
     ✓ Naming conventions consistent with design.md
     ⚠ Design mentions "event-driven" but implementation uses polling

     SUMMARY
     ────────────────────────────
     Critical issues: 0
     Warnings: 2
     Ready to archive: Yes (with warnings)
```

#### Archive：完成变更

```
You: /opsx:archive
AI:  Archiving add-auth...

     Artifact status:
     ✓ proposal.md exists
     ✓ specs/ exists
     ✓ design.md exists
     ✓ tasks.md exists (12/12 tasks complete)

     Delta specs:
     Not yet synced to main → Would you like to sync now?

You: Yes
AI:  ✓ Synced specs to openspec/specs/auth/spec.md
     ✓ Moved to openspec/changes/archive/2025-01-24-add-auth/
     Change archived successfully.
```

---

## 四、Schema 系统

### 4.1 什么是 Schema

Schema 定义了 artifact 类型及其依赖关系：

```yaml
# openspec/schemas/spec-driven/schema.yaml
name: spec-driven
artifacts:
  - id: proposal
    generates: proposal.md
    requires: []  # 无依赖，可先创建

  - id: specs
    generates: specs/**/*.md
    requires: [proposal]  # 需要 proposal

  - id: design
    generates: design.md
    requires: [proposal]  # 可与 specs 并行

  - id: tasks
    generates: tasks.md
    requires: [specs, design]  # 需要 specs 和 design
```

**依赖图**：

```
proposal (root node)
    │
    ├─────────────┴─────────────┐
    │                           │
    ▼                           ▼
 specs                       design
 (requires: proposal)        (requires: proposal)
    │                           │
    └─────────────┬─────────────┘
                  │
                  ▼
               tasks
          (requires: specs, design)
                  │
                  ▼
             implement
```

### 4.2 自定义 Schema

创建适合自己团队的工作流：

```bash
# 从头创建
openspec schema init my-workflow

# 从现有 schema 复制
openspec schema fork spec-driven my-workflow

# 验证 schema 结构
openspec schema validate my-workflow
```

**自定义示例 — Research-First 工作流**：

```yaml
# openspec/schemas/research-first/schema.yaml
name: research-first
artifacts:
  - id: research
    generates: research.md
    requires: []  # 先做研究

  - id: proposal
    generates: proposal.md
    requires: [research]  # 提案基于研究

  - id: tasks
    generates: tasks.md
    requires: [proposal]  # 跳过 specs/design，直接到任务
```

**依赖图**：

```
research ──► proposal ──► tasks
```

### 4.3 项目配置

在 `openspec/config.yaml` 中配置项目默认值：

```yaml
# openspec/config.yaml
schema: spec-driven

context: |
  Tech stack: TypeScript, React, Node.js
  API conventions: RESTful, JSON responses
  Testing: Vitest for unit tests, Playwright for e2e
  Style: ESLint with Prettier, strict TypeScript

rules:
  proposal:
    - Include rollback plan
    - Identify affected teams
  specs:
    - Use Given/When/Then format for scenarios
  design:
    - Include sequence diagrams for complex flows
```

**配置字段**：

| 字段 | 类型 | 描述 |
|------|------|------|
| `schema` | string | 新变更的默认 schema |
| `context` | string | 注入到所有 artifact 的项目上下文 |
| `rules` | object | 按 artifact ID 分类的规则 |

**Context 注入**：
- Context 会被添加到每个 artifact 指令的前面
- 用 `<context>...</context>` 标签包裹
- 帮助 AI 理解项目约定
---

## 五、CLI 命令参考

### 5.1 安装与初始化

```bash
# 全局安装
npm install -g @fission-ai/openspec@latest

# 在项目中初始化
cd your-project
openspec init

# 更新 AI 指令（确保最新 slash commands 生效）
openspec update

# 配置 profile
openspec config profile
```

### 5.2 变更管理

```bash
# 查看变更状态
openspec status --change "add-dark-mode"

# 以 JSON 格式输出
openspec status --change "add-dark-mode" --json

# 列出所有变更
openspec list
```

### 5.3 Schema 管理

```bash
# 列出可用 schemas
openspec schemas

# 查看所有 schemas 及其来源
openspec schema which --all

# 创建新 schema
openspec schema init my-workflow

# 从现有 schema 复制
openspec schema fork spec-driven my-workflow

# 验证 schema 结构
openspec schema validate my-workflow
```

### 5.4 非交互式设置

用于 CI/CD 或脚本化设置：

```bash
# 配置特定工具
openspec init --tools claude,cursor

# 配置所有支持的工具
openspec init --tools all

# 跳过工具配置
openspec init --tools none

# 覆盖 profile
openspec init --profile core
```

---

## 六、支持的 AI 工具

OpenSpec 支持 **20+ AI 编码助手**：

### 6.1 主要工具

| 工具 | Skills 路径 | Commands 路径 |
|------|------------|---------------|
| **Claude Code** | `.claude/skills/openspec-*/SKILL.md` | `.claude/commands/opsx/<id>.md` |
| **Cursor** | `.cursor/skills/openspec-*/SKILL.md` | `.cursor/commands/opsx-<id>.md` |
| **Windsurf** | `.windsurf/skills/openspec-*/SKILL.md` | `.windsurf/workflows/opsx-<id>.md` |
| **Gemini CLI** | `.gemini/skills/openspec-*/SKILL.md` | `.gemini/commands/opsx-<id>.toml` |
| **GitHub Copilot** | `.github/skills/openspec-*/SKILL.md` | `.github/prompts/opsx-<id>.prompt.md` |
| **Kiro** | `.kiro/skills/openspec-*/SKILL.md` | `.kiro/prompts/opsx-<id>.prompt.md` |

### 6.2 完整支持列表

`amazon-q`, `antigravity`, `auggie`, `claude`, `cline`, `codex`, `codebuddy`, `continue`, `costrict`, `crush`, `cursor`, `factory`, `gemini`, `github-copilot`, `iflow`, `kilocode`, `kiro`, `opencode`, `pi`, `qoder`, `qwen`, `roocode`, `trae`, `windsurf`

### 6.3 生成的 Skills

当通过 profile/workflow 配置选择时，OpenSpec 生成这些 skills：

- `openspec-propose`
- `openspec-explore`
- `openspec-new-change`
- `openspec-continue-change`
- `openspec-apply-change`
- `openspec-ff-change`
- `openspec-sync-specs`
- `openspec-archive-change`
- `openspec-bulk-archive-change`
- `openspec-verify-change`
- `openspec-onboard`

---

## 七、与 Superpowers 的关系

### 7.1 定位对比

| 维度 | Superpowers | OpenSpec |
|------|-------------|----------|
| **定位** | 技能系统 | 规范系统 |
| **解决问题** | 教 AI **如何做** | 让 AI 和人对齐**做什么** |
| **核心文件** | `SKILL.md` 定义能力 | `proposal/specs/tasks` 定义范围 |
| **适用场景** | 重复性任务、最佳实践 | 功能开发、需求对齐 |

### 7.2 配合使用

两者可以很好地配合：

```
OpenSpec    →  定义"做什么"（需求对齐）
    ↓
Superpowers →  定义"怎么做"（技能执行）
```

**示例场景**：

1. 用 OpenSpec 创建一个变更 `add-auth`
2. OpenSpec 生成 `proposal.md`、`specs/`、`design.md`、`tasks.md`
3. 当执行 `/opsx:apply` 时，AI 可以调用 Superpowers 的技能：
   - `git-commit-conventions` — 按规范提交代码
   - `code-review-checklist` — 代码审查检查清单
   - `rpi` — 研究→计划→实施工作流

### 7.3 选择建议

| 场景 | 推荐 |
|------|------|
| 开发新功能 | OpenSpec + Superpowers |
| 修复 Bug | OpenSpec（小变更可简化） |
| 重构代码 | Superpowers（RPI 工作流） |
| 代码审查 | Superpowers（检查清单） |
| 需求对齐 | OpenSpec |
| 团队协作 | OpenSpec |

---

## 八、与其他工具对比

### 8.1 vs Spec Kit (GitHub)

| 维度 | Spec Kit | OpenSpec |
|------|----------|----------|
| 设计理念 | 彻底但重量级 | 轻量且灵活 |
| 阶段管理 | 严格阶段门禁 | 流畅无门禁 |
| 设置复杂度 | 大量 Markdown，Python 设置 | 简单初始化 |
| 迭代能力 | 瀑布式 | 迭代式 |

### 8.2 vs Kiro (AWS)

| 维度 | Kiro | OpenSpec |
|------|------|----------|
| IDE 绑定 | 锁定 Kiro IDE | 支持多种工具 |
| 模型限制 | 限于 Claude 模型 | 支持多种模型 |
| 自定义能力 | 有限 | Schema 完全可自定义 |

### 8.3 vs 无规范

| 维度 | 无规范 | OpenSpec |
|------|--------|----------|
| 需求管理 | 聊天历史中 | 结构化文件 |
| 可预测性 | 低 | 高 |
| 团队协作 | 困难 | 容易 |
| 变更追踪 | 无 | 完整历史 |

---

## 九、最佳实践

### 9.1 保持变更聚焦

一个变更 = 一个逻辑工作单元。如果你在做"添加功能 X 并重构 Y"，考虑分成两个变更。

**为什么重要**：
- 更容易审查和理解
- 更清晰的归档历史
- 可独立发布
- 需要时更简单的回滚

### 9.2 使用 Explore 明确需求

在创建变更前探索问题空间：

```
You: /opsx:explore
AI:  What would you like to explore?

You: How should we handle rate limiting for our API?

AI:  Let me investigate your current setup and options...
     [Researches codebase, considers patterns]
     
     I see three approaches we could take:
     1. Middleware-based (simple, per-endpoint)
     2. Redis-backed (scalable, shared state)
     3. Token bucket per user (fair, complex)
     
     Your current stack suggests #1 or #2. What's your scale?
```

### 9.3 归档前验证

使用 `/opsx:verify` 检查实现是否匹配规范：

```
You: /opsx:verify
AI:  Verifying add-dark-mode...
     ✓ All tasks in tasks.md are checked
     ✓ Requirements in specs have corresponding code
     ✓ Design decisions are reflected in implementation
     Ready to archive!
```

### 9.4 命名清晰

好的名称让 `openspec list` 更有用：

```
✅ Good:              ❌ Avoid:
add-dark-mode         feature-1
fix-login-redirect    update
optimize-product-query changes
implement-2fa         wip
```

### 9.5 上下文整洁

OpenSpec 受益于干净的上下文窗口。开始实施前清理上下文，并在整个会话中保持良好的上下文卫生。

### 9.6 何时更新 vs 新建变更

**更新现有变更**：
- 相同意图，优化执行
- 范围缩小（MVP 优先）
- 学习驱动的修正（代码库与预期不符）

**新建变更**：
- 意图根本改变
- 范围爆炸式增长
- 原变更可独立完成

**判断流程**：

```
是同一个工作吗？
    │
    ├── 相同意图？ ── YES ──► 更新
    │       │
    │       NO
    │       │
    │       ▼
    ├── >50% 范围重叠？ ── YES ──► 更新
    │       │
    │       NO
    │       │
    │       ▼
    └── 原变更能否独立完成？ ── YES ──► 新建
            │
            NO
            │
            ▼
          更新
```

---

## 十、快速开始

### 10.1 安装

```bash
# 安装（需要 Node.js 20.19.0+）
npm install -g @fission-ai/openspec@latest
```

### 10.2 初始化项目

```bash
cd your-project
openspec init
```

### 10.3 开始第一个变更

```
/opsx:propose "add user profile page"
```

### 10.4 实施并归档

```
/opsx:apply
/opsx:archive
```

---

## 十一、资源链接

- **GitHub**: https://github.com/Fission-AI/OpenSpec/
- **官网**: https://openspec.dev/
- **Discord**: https://discord.gg/YctCnvvshC
- **Twitter**: https://x.com/0xTab

---

## 总结

OpenSpec 通过规范驱动开发解决了 AI 编码助手的核心痛点：**需求对齐**。其核心创新包括：

1. **Delta Specs** — 只描述变化，适合既有项目
2. **OPSX 工作流** — 动作而非阶段，灵活迭代
3. **Schema 系统** — 可自定义工作流
4. **多工具支持** — 支持 20+ AI 编码助手

配合 Superpowers 等技能系统，可以形成完整的 AI 辅助开发工作流：**OpenSpec 定义"做什么"，Superpowers 定义"怎么做"**。

---

*本文是 OpenSpec 的学习笔记，基于官方文档整理。*
