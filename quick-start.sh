#!/bin/bash
# quick-start.sh - 快速创建 OpenSpec 智能选择系统
# 使用方法：chmod +x quick-start.sh && ./quick-start.sh

set -e

echo "🚀 开始创建 OpenSpec 智能选择系统..."
echo ""

# 检查是否在项目根目录
if [ -f "openspec/schemas" ]; then
    echo "⚠️  检测到 openspec 目录已存在"
    read -p "是否继续？(y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ 已取消"
        exit 1
    fi
fi

# 1. 创建目录结构
echo "📁 创建目录结构..."
mkdir -p openspec/schemas/{simple,default,comprehensive}
mkdir -p openspec/changes
mkdir -p openspec/specs
mkdir -p openspec/archive
echo "✅ 目录创建完成"
echo ""

# 2. 创建 Schema 文件
echo "📝 创建 Schema 文件..."

# simple schema
cat > openspec/schemas/simple/schema.yaml << 'EOF'
name: simple
version: 1
description: 简单变更，快速流程 - proposal → tasks
artifacts:
  - id: proposal
    generates: proposal.md
    description: 简要说明变更内容和原因
    template: proposal.md
    requires: []
  - id: tasks
    generates: tasks.md
    description: 实施清单
    template: tasks.md
    requires:
      - proposal
apply:
  requires:
    - tasks
  tracks: tasks.md
EOF

# 创建 simple 模板文件
cat > openspec/schemas/simple/proposal.md << 'EOF'
# Proposal: [变更名称]

## 变更内容

简要描述要做什么变更。

## 变更原因

为什么需要这个变更？

## 影响范围

- 影响哪些模块？
- 是否需要通知其他人？

## 备注

其他需要说明的内容。
EOF

cat > openspec/schemas/simple/tasks.md << 'EOF'
# Tasks: [变更名称]

## 实施步骤

- [ ] 步骤 1：描述具体操作
- [ ] 步骤 2：描述具体操作
- [ ] 步骤 3：描述具体操作

## 测试验证

- [ ] 如何验证变更正确？

## 完成标准

- [ ] 所有步骤完成
- [ ] 测试通过
- [ ] 代码审查通过
EOF

echo "  ✅ simple schema 创建完成"

# default schema
cat > openspec/schemas/default/schema.yaml << 'EOF'
name: default
version: 1
description: 默认变更，标准流程 - proposal → design → tasks
artifacts:
  - id: proposal
    generates: proposal.md
    description: 变更提案，说明为什么和做什么
    template: proposal.md
    requires: []
  - id: design
    generates: design.md
    description: 技术设计文档
    template: design.md
    requires:
      - proposal
  - id: tasks
    generates: tasks.md
    description: 实施清单
    template: tasks.md
    requires:
      - design
apply:
  requires:
    - tasks
  tracks: tasks.md
EOF

# 创建 default 模板文件
cat > openspec/schemas/default/proposal.md << 'EOF'
# Proposal: [变更名称]

## 背景

描述变更的背景和上下文。

## 目标

- 目标 1
- 目标 2

## 方案概要

简要描述实现方案。

## 影响范围

- 影响的模块/服务
- 依赖的其他变更
- 需要通知的团队/人员

## 风险评估

- 潜在风险 1：描述风险和应对措施
- 潜在风险 2：描述风险和应对措施

## 时间估算

- 设计：X 天
- 开发：X 天
- 测试：X 天
- 总计：X 天
EOF

cat > openspec/schemas/default/design.md << 'EOF'
# Design: [变更名称]

## 技术方案

### 架构设计

描述技术架构，可以包含架构图。

### 核心逻辑

描述核心实现逻辑。

### 关键接口

```typescript
// 示例代码或接口定义
interface Example {
  // ...
}
```

## 数据设计

### 数据结构

描述涉及的数据结构。

### 数据库变更

```sql
-- SQL 变更语句
```

## 测试方案

### 单元测试

- 测试用例 1
- 测试用例 2

### 集成测试

- 测试场景 1
- 测试场景 2

## 兼容性方案

### 向后兼容

如何保证向后兼容？

### 迁移方案

如果需要迁移，如何执行？

## 回滚方案

如果出现问题，如何回滚？
EOF

cat > openspec/schemas/default/tasks.md << 'EOF'
# Tasks: [变更名称]

## 前置准备

- [ ] 准备开发环境
- [ ] 了解相关背景知识
- [ ] 阅读设计文档

## 开发任务

### 第一阶段：基础实现

- [ ] 任务 1：描述具体操作
  - 预计时间：X 小时
  - 负责人：@xxx
- [ ] 任务 2：描述具体操作
  - 预计时间：X 小时
  - 负责人：@xxx

### 第二阶段：功能完善

- [ ] 任务 3：描述具体操作
- [ ] 任务 4：描述具体操作

## 测试任务

- [ ] 编写单元测试
- [ ] 编写集成测试
- [ ] 执行测试验证

## 文档任务

- [ ] 更新 API 文档
- [ ] 更新用户文档
- [ ] 更新 CHANGELOG

## 发布任务

- [ ] 代码审查
- [ ] 合并代码
- [ ] 发布通知

## 完成标准

- [ ] 所有开发任务完成
- [ ] 所有测试通过
- [ ] 代码审查通过
- [ ] 文档更新完成
EOF

echo "  ✅ default schema 创建完成"

# comprehensive schema
cat > openspec/schemas/comprehensive/schema.yaml << 'EOF'
name: comprehensive
version: 1
description: 复杂变更，完整流程 - proposal → specs → design → tasks
artifacts:
  - id: proposal
    generates: proposal.md
    description: 变更提案，说明为什么和做什么
    template: proposal.md
    requires: []
  - id: specs
    generates: specs/**/*.md
    description: 详细规格说明
    template: spec.md
    requires:
      - proposal
  - id: design
    generates: design.md
    description: 技术设计文档
    template: design.md
    requires:
      - specs
  - id: tasks
    generates: tasks.md
    description: 实施清单
    template: tasks.md
    requires:
      - design
      - specs
apply:
  requires:
    - tasks
  tracks: tasks.md
EOF

# 创建 comprehensive 模板文件
cat > openspec/schemas/comprehensive/proposal.md << 'EOF'
# Proposal: [变更名称]

## 执行摘要

用 2-3 句话概括变更内容和价值。

## 背景与动机

### 当前问题

描述当前存在的问题或需要改进的地方。

### 业务价值

- 价值 1：描述业务价值
- 价值 2：描述业务价值

### 技术价值

- 价值 1：描述技术价值
- 价值 2：描述技术价值

## 目标与范围

### 目标

- 目标 1（必须）
- 目标 2（必须）
- 目标 3（可选）

### 范围

**包含**：
- 功能 1
- 功能 2

**不包含**：
- 功能 3（原因：xxx）
- 功能 4（原因：xxx）

## 方案概要

### 方案 A（推荐）

简要描述方案 A。

**优点**：
- 优点 1
- 优点 2

**缺点**：
- 缺点 1
- 缺点 2

### 方案 B（备选）

简要描述方案 B。

**优点**：
- 优点 1

**缺点**：
- 缺点 1

### 方案选择理由

为什么选择方案 A？

## 影响范围分析

### 影响的系统/模块

| 系统/模块 | 影响类型 | 影响程度 | 应对措施 |
|----------|---------|---------|---------|
| 系统 A   | API 变更 | 高      | 兼容性方案 |
| 系统 B   | 数据变更 | 中      | 数据迁移 |

### 依赖关系

- 依赖的变更：xxx
- 被依赖的变更：xxx

### 需要通知的团队

- [ ] 前端团队
- [ ] 后端团队
- [ ] 测试团队
- [ ] 运维团队
- [ ] 产品团队

## 风险评估

### 高风险

| 风险 | 概率 | 影响 | 应对措施 | 负责人 |
|-----|------|------|---------|--------|
| 风险 1 | 高 | 高 | 应对措施 | @xxx |

### 中风险

| 风险 | 概率 | 影响 | 应对措施 | 负责人 |
|-----|------|------|---------|--------|
| 风险 2 | 中 | 中 | 应对措施 | @xxx |

### 低风险

| 风险 | 概率 | 影响 | 应对措施 | 负责人 |
|-----|------|------|---------|--------|
| 风险 3 | 低 | 低 | 应对措施 | @xxx |

## 时间与资源估算

### 时间估算

| 阶段 | 任务 | 预计时间 | 负责人 |
|-----|------|---------|--------|
| 设计 | 详细设计 | X 天 | @xxx |
| 开发 | 编码实现 | X 天 | @xxx |
| 测试 | 测试验证 | X 天 | @xxx |
| 发布 | 发布上线 | X 天 | @xxx |
| **总计** | | **X 天** | |

### 资源需求

- 人力：X 人
- 服务器：X 台
- 其他资源：xxx

## 里程碑

- [ ] M1：设计完成（YYYY-MM-DD）
- [ ] M2：开发完成（YYYY-MM-DD）
- [ ] M3：测试完成（YYYY-MM-DD）
- [ ] M4：发布上线（YYYY-MM-DD）

## 验收标准

### 功能验收

- [ ] 功能点 1：验收标准
- [ ] 功能点 2：验收标准

### 性能验收

- [ ] 性能指标 1：验收标准
- [ ] 性能指标 2：验收标准

### 质量验收

- [ ] 代码覆盖率 ≥ X%
- [ ] 无 P0/P1 级别 Bug
- [ ] 代码审查通过

## 批准

- [ ] 技术负责人：@xxx
- [ ] 产品负责人：@xxx
- [ ] 架构师：@xxx

## 附录

### 参考资料

- 文档 1
- 文档 2

### 会议记录

- 会议 1：YYYY-MM-DD，参会人员，决议内容
EOF

cat > openspec/schemas/comprehensive/spec.md << 'EOF'
# Spec: [规范名称]

## 概述

简要描述规范的目的和范围。

## 需求

### 功能需求

#### FR-1: [需求名称]

**描述**：详细描述需求内容。

**优先级**：P0/P1/P2

**验收标准**：
- [ ] 验收标准 1
- [ ] 验收标准 2

#### FR-2: [需求名称]

...

### 非功能需求

#### NFR-1: [需求名称]

**描述**：详细描述非功能需求。

**指标**：
- 指标 1：具体数值
- 指标 2：具体数值

## 接口规范

### API 接口

#### 接口 1

**路径**：`GET /api/v1/resource`

**请求参数**：

| 参数名 | 类型 | 必填 | 说明 |
|-------|------|------|------|
| param1 | string | 是 | 参数说明 |

**响应示例**：

```json
{
  "code": 0,
  "message": "success",
  "data": {
    // ...
  }
}
```

### 数据接口

#### 数据结构 1

```typescript
interface DataStructure {
  field1: string;    // 字段说明
  field2: number;    // 字段说明
}
```

## 状态机

```mermaid
stateDiagram-v2
    [*] --> 状态1
    状态1 --> 状态2: 事件1
    状态2 --> 状态3: 事件2
    状态3 --> [*]: 事件3
```

## 流程图

```mermaid
graph TD
    A[开始] --> B{条件判断}
    B -->|是| C[操作1]
    B -->|否| D[操作2]
    C --> E[结束]
    D --> E
```

## 约束条件

### 业务约束

- 约束 1：描述约束内容
- 约束 2：描述约束内容

### 技术约束

- 约束 1：描述约束内容
- 约束 2：描述约束内容

## 异常处理

### 异常 1

**触发条件**：描述触发条件。

**处理方式**：描述处理方式。

**影响范围**：描述影响范围。

## 测试场景

### 场景 1：[场景名称]

**前置条件**：
- 条件 1
- 条件 2

**测试步骤**：
1. 步骤 1
2. 步骤 2

**预期结果**：
- 结果 1
- 结果 2

## 变更记录

| 版本 | 日期 | 变更内容 | 作者 |
|-----|------|---------|------|
| 1.0 | YYYY-MM-DD | 初始版本 | @xxx |
EOF

echo "  ✅ comprehensive schema 创建完成"

# 3. 创建规则文件
echo ""
echo "⚙️  创建规则文件..."
cat > openspec/smart-change-rules.yaml << 'EOF'
# OpenSpec 智能选择规则配置

project: "my-project"
description: "智能 Schema 选择规则"

rules:
  # ==================== 最高优先级（10）====================
  
  - name: "database"
    keywords: ["database", "数据库", "migration", "迁移"]
    priority: 10
    schema: "comprehensive"
    reason: "数据库迁移影响大，必须完整规划"
    
  - name: "security"
    keywords: ["security", "auth", "安全", "认证"]
    priority: 10
    schema: "comprehensive"
    reason: "安全相关变更必须详细规划"
  
  # ==================== 高优先级（8-9）====================
  
  - name: "refactor"
    keywords: ["refactor", "重构", "rewrite", "重写"]
    priority: 9
    schema: "comprehensive"
    reason: "重构需要详细规划，避免引入 Bug"
    
  - name: "api"
    keywords: ["api", "接口", "endpoint", "route"]
    priority: 8
    schema: "comprehensive"
    reason: "API 变更影响客户端，需要详细规划"
  
  # ==================== 中等优先级（5-7）====================
  
  - name: "feature"
    keywords: ["add", "feature", "添加", "功能"]
    priority: 7
    schema: "default"
    reason: "功能添加需要标准规划流程"
    
  - name: "fix"
    keywords: ["fix", "bug", "修复", "问题"]
    priority: 6
    schema: "default"
    reason: "Bug 修复需要标准流程"
  
  # ==================== 低优先级（1-4）====================
  
  - name: "docs"
    keywords: ["docs", "文档", "readme", "comment"]
    priority: 4
    schema: "simple"
    reason: "文档更新，快速迭代"
    
  - name: "typo"
    keywords: ["typo", "错别字", "拼写"]
    priority: 3
    schema: "simple"
    reason: "简单修复，快速迭代"
EOF

echo "✅ 规则文件创建完成"

# 4. 创建 .gitkeep 文件
touch openspec/changes/.gitkeep
touch openspec/specs/.gitkeep
touch openspec/archive/.gitkeep

echo ""
echo "✅ 创建完成！"
echo ""
echo "📋 目录结构："
echo "openspec/"
echo "├── schemas/"
echo "│   ├── simple/"
echo "│   │   ├── schema.yaml"
echo "│   │   ├── proposal.md"
echo "│   │   └── tasks.md"
echo "│   ├── default/"
echo "│   │   ├── schema.yaml"
echo "│   │   ├── proposal.md"
echo "│   │   ├── design.md"
echo "│   │   └── tasks.md"
echo "│   └── comprehensive/"
echo "│       ├── schema.yaml"
echo "│       ├── proposal.md"
echo "│       ├── spec.md"
echo "│       ├── design.md"
echo "│       └── tasks.md"
echo "├── smart-change-rules.yaml"
echo "├── changes/"
echo "├── specs/"
echo "└── archive/"
echo ""
echo "📖 下一步："
echo "1. 安装 OpenSpec CLI:"
echo "   npm install -g @fission-ai/openspec@latest"
echo ""
echo "2. 测试创建变更:"
echo "   openspec new change test-feature --schema default"
echo ""
echo "3. 根据项目需求修改规则文件:"
echo "   vim openspec/smart-change-rules.yaml"
echo ""
echo "4. 开始使用智能选择:"
echo "   /smart-change 添加用户登录功能"
echo ""
