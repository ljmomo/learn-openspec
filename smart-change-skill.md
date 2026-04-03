---
name: openspec-smart-change
description: 智能选择 OpenSpec Schema（simple/default/comprehensive）创建变更
version: 1.0.0
---

## TRIGGER

当用户需要创建 OpenSpec 变更时，使用此 Skill 自动选择合适的 Schema：

- 用户说"创建变更"、"新增变更"、"提变更"、"我想改"
- 用户提到关键词：fix、feature、refactor、database、docs、typo 等
- 用户直接使用 `/smart-change` 命令
- 用户描述要做什么改动，但没有明确指定 Schema

## OVERVIEW

根据规则文件匹配用户输入中的关键词，自动选择合适的 Schema（simple/default/comprehensive）创建 OpenSpec 变更。

**核心逻辑**：
1. 分析用户输入，提取关键词
2. 匹配规则文件中的规则
3. 选择优先级最高的规则对应的 Schema
4. 执行 OpenSpec CLI 创建变更

## REQUIREMENTS

### 必需条件

| 条件 | 说明 | 检查命令 |
|------|------|----------|
| OpenSpec CLI | 必须全局安装 | `which openspec` |
| Schema 目录 | 必须使用目录格式 | `ls openspec/schemas/*/schema.yaml` |
| 规则文件 | 可选，有默认规则 | `cat openspec/smart-change-rules.yaml` |

### 安装 OpenSpec CLI

```bash
npm install -g @fission-ai/openspec@latest
```

### Schema 目录格式（重要）

OpenSpec CLI **只识别目录格式**，不识别单文件格式：

```bash
# ✅ 正确格式（目录格式）
openspec/schemas/
├── simple/
│   └── schema.yaml      # 必须包含 version 字段
├── default/
│   └── schema.yaml
└── comprehensive/
    └── schema.yaml

# ❌ 错误格式（单文件格式）
openspec/schemas/
├── simple.yaml          # CLI 不识别
├── default.yaml
└── comprehensive.yaml
```

### Schema 文件格式

```yaml
# schemas/simple/schema.yaml
name: simple
version: 1                    # 必须包含 version 字段
description: 简单变更流程
artifacts:
  - id: proposal
    generates: proposal.md
    template: proposal.md
    requires: []
apply:
  requires:
    - tasks
  tracks: tasks.md
```

## CONFIG

### 规则文件路径

默认路径：`openspec/smart-change-rules.yaml`

自定义路径（环境变量）：
```bash
export OPENSPEC_RULES_FILE=/path/to/rules.yaml
```

### 规则文件格式

```yaml
# openspec/smart-change-rules.yaml
project: "my-project"
description: "智能 Schema 选择规则"

rules:
  - name: "database-migration"
    keywords: ["migrate", "database", "数据库", "迁移"]
    priority: 10                # 优先级：数字越大越优先
    schema: "comprehensive"
    reason: "数据库迁移影响大，必须完整规划"
    
  - name: "feature"
    keywords: ["add", "feature", "implement", "添加", "功能"]
    priority: 7
    schema: "default"
    reason: "功能添加需要标准规划流程"
    
  - name: "typo"
    keywords: ["typo", "typo", "错别字", "拼写"]
    priority: 3
    schema: "simple"
    reason: "简单修复，快速迭代"
```

### 默认规则（无规则文件时使用）

| 规则名称 | 关键词 | 优先级 | Schema |
|---------|--------|--------|--------|
| database | database, 数据库, migration, 迁移 | 10 | comprehensive |
| security | security, 安全, auth, 认证 | 10 | comprehensive |
| refactor | refactor, 重构, rewrite, 重写 | 9 | comprehensive |
| api | api, 接口, endpoint, route | 8 | comprehensive |
| feature | feature, 功能, add, implement | 7 | default |
| fix | fix, 修复, bug, issue | 6 | default |
| docs | docs, 文档, readme, comment | 4 | simple |
| typo | typo, 错别字, 拼写错误 | 3 | simple |

## STEPS

### Step 1：检查依赖

```bash
# 检查 OpenSpec CLI
if ! command -v openspec &> /dev/null; then
    echo "❌ OpenSpec CLI 未安装"
    echo "请执行: npm install -g @fission-ai/openspec@latest"
    exit 1
fi

# 检查 Schema 目录
if [ ! -d "openspec/schemas" ]; then
    echo "❌ Schema 目录不存在: openspec/schemas/"
    exit 1
fi

# 检查 Schema 文件
for schema in simple default comprehensive; do
    if [ ! -f "openspec/schemas/$schema/schema.yaml" ]; then
        echo "⚠️  Schema 不存在: openspec/schemas/$schema/schema.yaml"
    fi
done
```

### Step 2：读取规则文件

```bash
# 读取规则文件
if [ -f "openspec/smart-change-rules.yaml" ]; then
    echo "✅ 使用自定义规则文件"
    RULES_FILE="openspec/smart-change-rules.yaml"
else
    echo "ℹ️  使用默认规则"
    RULES_FILE=""  # 使用内置默认规则
fi
```

### Step 3：分析用户输入

**AI 分析任务**：
1. 提取用户输入中的关键词
2. 匹配规则文件中的关键词
3. 选择优先级最高的规则
4. 确定最终 Schema

**示例分析过程**：

用户输入：`修复数据库连接问题`

关键词提取：
- "修复" → 匹配规则 fix（priority: 6）
- "数据库" → 匹配规则 database（priority: 10）
- "连接" → 匹配规则 fix（priority: 6）
- "问题" → 匹配规则 fix（priority: 6）

规则匹配结果：
- database（priority: 10）✅ 最高优先级
- fix（priority: 6）

选择：**comprehensive** Schema

### Step 4：生成变更名称

将用户描述转换为 kebab-case 格式：

```
"修复数据库连接问题" → "fix-database-connection-issue"
"添加用户登录功能" → "add-user-login-feature"
"修复 typo" → "fix-typo"
```

### Step 5：创建变更

```bash
openspec new change "<change-name>" --schema "<schema>"
```

**示例**：
```bash
openspec new change "fix-database-connection-issue" --schema "comprehensive"
```

### Step 6：确认创建结果

```bash
# 检查变更目录是否创建成功
ls -la openspec/changes/<change-name>/

# 预期输出：
# openspec/changes/fix-database-connection-issue/
# ├── proposal.md
# ├── design.md           # comprehensive schema 包含
# ├── specs/              # comprehensive schema 包含
# └── tasks.md
```

## EXAMPLES

### 示例 1：简单修复

**用户输入**：`修复 README 中的 typo`

**执行过程**：
```
关键词：["修复", "README", "typo"]
匹配规则：
  - typo（priority: 3）✅
  - fix（priority: 6）
  - docs（priority: 4）

最高优先级：fix（priority: 6）
选择 Schema：default

执行命令：
openspec new change "fix-readme-typo" --schema "default"
```

**实际结果**：虽然 typo 规则匹配，但 fix 规则优先级更高（6 > 3），选择 default Schema。

### 示例 2：数据库迁移

**用户输入**：`数据库迁移到 PostgreSQL`

**执行过程**：
```
关键词：["数据库", "迁移", "PostgreSQL"]
匹配规则：
  - database（priority: 10）✅
  - migration（priority: 10）✅

最高优先级：database（priority: 10）
选择 Schema：comprehensive

执行命令：
openspec new change "migrate-to-postgresql" --schema "comprehensive"
```

### 示例 3：功能添加

**用户输入**：`添加用户登录功能`

**执行过程**：
```
关键词：["添加", "用户", "登录", "功能"]
匹配规则：
  - feature（priority: 7）✅
  - add（priority: 7）✅

最高优先级：feature（priority: 7）
选择 Schema：default

执行命令：
openspec new change "add-user-login-feature" --schema "default"
```

## TROUBLESHOOTING

### 问题 1：Schema 不存在

**错误信息**：
```
Error: Schema 'comprehensive' not found
```

**解决方案**：
```bash
# 检查 Schema 目录结构
ls -la openspec/schemas/comprehensive/

# 确保存在 schema.yaml 文件
# openspec/schemas/comprehensive/schema.yaml
```

### 问题 2：OpenSpec CLI 未安装

**错误信息**：
```
command not found: openspec
```

**解决方案**：
```bash
npm install -g @fission-ai/openspec@latest
```

### 问题 3：规则文件格式错误

**错误信息**：
```
Error parsing YAML file
```

**解决方案**：
```bash
# 检查 YAML 语法
cat openspec/smart-change-rules.yaml

# 常见错误：
# 1. 缩进不一致（必须使用空格，不能用 Tab）
# 2. 关键词列表格式错误
# 3. 缺少必需字段（name, keywords, priority, schema）
```

### 问题 4：多个规则优先级相同

**现象**：多个规则匹配且优先级相同

**解决方案**：使用第一个匹配的规则，或手动指定 Schema：
```bash
openspec new change "my-change" --schema "comprehensive"
```

## NOTES

### 规则优先级设计原则

1. **高优先级（8-10）**：影响范围大、风险高的变更
   - 数据库迁移、安全相关、API 变更、重构
   
2. **中等优先级（5-7）**：标准功能开发
   - 功能添加、Bug 修复、性能优化
   
3. **低优先级（1-4）**：简单、快速的变更
   - 文档更新、typo 修复、配置调整

### 自定义规则建议

1. 根据项目特点调整规则
2. 添加项目特定的关键词
3. 定期审查规则优先级
4. 记录每个规则的原因（reason 字段）

### Schema 选择建议

| Schema | 适用场景 | 包含文件 |
|--------|---------|---------|
| simple | typo、文档、简单配置 | proposal.md, tasks.md |
| default | 功能开发、Bug 修复 | proposal.md, specs/, tasks.md |
| comprehensive | 重构、数据库、API 变更 | proposal.md, design.md, specs/, tasks.md |

## SEE ALSO

- OpenSpec 官方文档：https://github.com/fission-ai/openspec
- Schema 最佳实践：`openspec/schemas/README.md`
- 规则文件示例：`openspec/smart-change-rules.yaml`
