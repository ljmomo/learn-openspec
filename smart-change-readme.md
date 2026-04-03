# OpenSpec 智能选择系统模板文件

本目录包含完整的模板文件，帮助你快速搭建智能 Schema 选择系统。

## 📦 文件列表

| 文件名 | 说明 | 用途 |
|--------|------|------|
| `smart-change-skill.md` | Skill 定义文件 | AI 助手的智能选择技能（~300 行） |
| `smart-change-rules.yaml` | 规则配置模板 | 定义 Schema 选择规则 |
| `quick-start.sh` | 快速启动脚本 | 一键创建完整目录结构 |

## 🚀 快速开始

### 方式一：使用快速启动脚本（推荐）

```bash
# 1. 下载脚本（替换为实际的下载地址）
curl -O https://github.com/ljmomo/learn-openspec/raw/main/templates/quick-start.sh

# 2. 添加执行权限
chmod +x quick-start.sh

# 3. 运行脚本
./quick-start.sh

# 4. 安装 OpenSpec CLI
npm install -g @fission-ai/openspec@latest

# 5. 测试
openspec new change test-feature --schema default
```

### 方式二：手动配置

```bash
# 1. 创建目录结构
mkdir -p openspec/schemas/{simple,default,comprehensive}
mkdir -p openspec/{changes,specs,archive}

# 2. 复制规则文件
cp smart-change-rules.yaml openspec/

# 3. 创建 Schema 文件
# (参考博客文章中的 Schema 文件内容)

# 4. 安装 OpenSpec CLI
npm install -g @fission-ai/openspec@latest
```

## 📋 Skill 文件说明

### 什么是 Skill 文件？

Skill 文件是 AI 助手的"技能定义"，告诉 AI 如何执行智能选择逻辑。

### Skill 文件结构

```markdown
---
name: openspec-smart-change
description: 智能选择 OpenSpec Schema
version: 1.0.0
---

## TRIGGER
触发条件：用户创建变更时的关键词

## OVERVIEW
核心逻辑：分析用户输入 → 匹配规则 → 选择 Schema

## REQUIREMENTS
依赖检查：OpenSpec CLI、Schema 目录、规则文件

## STEPS
执行步骤：检查依赖 → 分析输入 → 创建变更

## EXAMPLES
示例：简单修复、数据库迁移、功能添加
```

### 如何使用

1. **如果你的 AI 助手支持 Skill 系统**：
   ```bash
   # 复制到 customized_skills 目录
   cp smart-change-skill.md ~/.your-ai/customized_skills/openspec-smart-change/SKILL.md
   ```

2. **如果你使用其他工具**：
   - 参考 `smart-change-skill.md` 中的逻辑
   - 自己实现关键词匹配和 Schema 选择

### 核心逻辑

Skill 的核心逻辑可以总结为：

```python
# 伪代码示例
def smart_change(user_input):
    # 1. 提取关键词
    keywords = extract_keywords(user_input)
    
    # 2. 匹配规则
    matched_rules = []
    for rule in rules:
        for keyword in keywords:
            if keyword in rule.keywords:
                matched_rules.append(rule)
    
    # 3. 选择最高优先级
    best_rule = max(matched_rules, key=lambda r: r.priority)
    
    # 4. 创建变更
    schema = best_rule.schema
    change_name = generate_change_name(user_input)
    execute(f"openspec new change {change_name} --schema {schema}")
```

## 📋 规则文件说明

### 规则结构

```yaml
rules:
  - name: "规则名称"              # 唯一标识
    keywords: ["关键词1", "关键词2"]  # 关键词列表
    priority: 10                  # 优先级（1-10）
    schema: "comprehensive"       # 对应的 Schema
    reason: "规则原因"            # 文档说明
```

### 优先级说明

| 优先级 | 适用场景 | Schema |
|--------|---------|--------|
| **10** | 数据库、安全、架构 | comprehensive |
| **8-9** | 重构、API、破坏性变更 | comprehensive |
| **5-7** | 功能、修复、性能、测试 | default |
| **1-4** | 文档、配置、typo、样式 | simple |

### 自定义规则

根据项目特点添加规则：

```yaml
# 前端项目
- name: "frontend"
  keywords: ["frontend", "前端", "UI", "页面"]
  priority: 7
  schema: "default"
  reason: "前端变更需要 UI 设计文档"

# 后端项目
- name: "backend"
  keywords: ["backend", "后端", "service", "服务"]
  priority: 8
  schema: "comprehensive"
  reason: "后端变更影响范围大"
```

## 🎯 Schema 选择建议

### simple Schema

**适用场景**：
- typo 修复
- 文档更新
- 配置调整
- 样式微调

**生成文件**：
- `proposal.md` - 简要说明
- `tasks.md` - 实施清单

### default Schema

**适用场景**：
- 功能开发
- Bug 修复
- 性能优化
- 测试相关

**生成文件**：
- `proposal.md` - 变更提案
- `design.md` - 技术设计
- `tasks.md` - 实施清单

### comprehensive Schema

**适用场景**：
- 数据库迁移
- 安全相关
- 重构
- API 变更
- 架构调整

**生成文件**：
- `proposal.md` - 详细提案
- `specs/` - 规格说明
- `design.md` - 技术设计
- `tasks.md` - 实施清单

## 💡 使用技巧

### 1. 规则优先级冲突处理

当多个规则匹配时，选择优先级最高的：

```yaml
用户输入: "修复数据库 typo"

匹配规则:
- database (priority: 10) ✅ 最高优先级
- fix (priority: 6)
- typo (priority: 3)

结果: Schema = comprehensive
```

### 2. 团队协作配置

创建团队规则配置文件：

```yaml
# openspec/team-rules.yaml
project: "team-project"
description: "团队协作规则"

rules:
  # 团队特定规则
  - name: "team-frontend"
    keywords: ["frontend", "前端", "UI"]
    priority: 8
    schema: "default"
    reason: "前端变更需要 UI 设计文档"
```

### 3. 项目特点定制

根据项目类型调整规则：

```yaml
# 微服务项目
- name: "microservice"
  keywords: ["microservice", "微服务", "RPC"]
  priority: 9
  schema: "comprehensive"
  reason: "微服务变更需要考虑调用链"

# 数据分析项目
- name: "analytics"
  keywords: ["report", "报表", "analysis", "分析"]
  priority: 7
  schema: "default"
  reason: "数据分析变更需要验证逻辑"
```

## 📚 参考资料

- [OpenSpec 官方文档](https://github.com/fission-ai/openspec)
- [博客文章：从踩坑到精通](../openspec-smart-schema-system.md)

## 🤝 贡献

如果你有好的规则配置或改进建议，欢迎提交 Issue 或 PR！

## 📄 License

MIT License
