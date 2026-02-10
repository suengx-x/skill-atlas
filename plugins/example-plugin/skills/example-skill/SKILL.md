---
name: example-skill
description: 当用户提到 "示例技能"、"如何创建 skill"、"skill 模板" 或需要了解 skill 开发模式时使用此技能
version: 1.0.0
---

# Example Skill - 示例技能

这是一个示例 skill，展示如何为 Claude Code 创建自定义技能。

## 📋 Skill 是什么？

Skills 是 **模型自主调用** 的能力增强：
- 不同于 Commands（用户调用，如 `/commit`）
- 不同于 Agents（Claude 派生的子进程）
- Skills 提供上下文指导，Claude 根据任务自动应用

## 🎯 何时使用此 Skill

此 skill 会在以下情况下激活：
- ✅ 用户想了解如何创建 skills
- ✅ 用户需要 skill 模板或参考
- ✅ 用户询问 skill 开发的最佳实践

## 📁 Skill 结构

### 必需文件

```
skills/
└── your-skill-name/
    └── SKILL.md          # Skill 定义（必需）
```

### 可选支持文件

```
skills/
└── your-skill-name/
    ├── SKILL.md          # 主 skill 定义
    ├── README.md         # 额外文档
    ├── references/       # 参考资料
    │   └── patterns.md
    ├── examples/         # 示例文件
    │   └── sample.md
    └── scripts/          # 辅助脚本
        └── helper.sh
```

## 📝 Frontmatter 选项

```yaml
---
name: skill-name              # (必需) Skill 标识符
description: 触发条件描述       # (必需) 何时使用此 skill
version: 1.0.0                # (可选) 语义化版本
license: MIT                  # (可选) 许可证信息
---
```

## ✍️ 编写有效的 Description

Description 字段**至关重要** - 它告诉 Claude 何时调用此 skill。

### 好的 Description 模式

```yaml
description: 当用户提到 "特定短语"、"另一个短语"、"关键词" 或讨论某个主题时使用此 skill
```

### 应该包含

- ✅ 用户可能说的具体短语（用引号标记）
- ✅ 表示相关性的关键词
- ✅ Skill 覆盖的主题领域

### 示例

```yaml
# ❌ 不好：太模糊
description: 帮助用户处理 Git

# ✅ 好：具体且可操作
description: 当用户提到 "提交代码"、"git commit"、"创建 commit" 或需要编写 commit message 时使用此 skill
```

## 📖 Skill 内容指南

1. **明确目的**: 说明 skill 帮助什么
2. **使用时机**: 定义激活条件
3. **结构化指导**: 逻辑组织信息
4. **可操作指令**: 提供具体步骤
5. **示例**: 在有帮助时包含实际示例

## 🎨 最佳实践

- ✅ 保持 skills 专注于单一领域
- ✅ 编写清楚表明何时激活的 descriptions
- ✅ 对于复杂 skills，在子目录中包含参考资料
- ✅ 测试 skill 是否对预期查询激活
- ✅ 避免与其他 skills 的触发条件重叠
- ✅ 使用清晰的 Markdown 格式
- ✅ 添加 emoji 增加可读性（适度使用）

## 💡 实用技巧

### 测试 Skill 触发

创建 skill 后，测试它是否正确触发：

```
# 应该触发
"如何创建 skill？"
"给我一个 skill 模板"
"展示示例技能"

# 不应该触发
"如何提交代码？"
"运行测试"
```

### 组织复杂 Skills

对于复杂的 skills，使用子目录组织：

```
skills/
└── advanced-skill/
    ├── SKILL.md
    ├── references/
    │   ├── api-docs.md
    │   └── patterns.md
    └── examples/
        ├── basic-usage.md
        └── advanced-usage.md
```

### 版本管理

使用语义化版本：
- `1.0.0` - 初始版本
- `1.1.0` - 添加新功能
- `1.1.1` - 修复 bug
- `2.0.0` - 破坏性更改

## 🚀 创建你自己的 Skill

1. **复制此模板**
   ```bash
   cp -r skills/example-skill skills/your-skill-name
   ```

2. **修改 Frontmatter**
   - 更改 `name`
   - 编写清晰的 `description`
   - 设置 `version`

3. **编写内容**
   - 说明 skill 的目的
   - 提供使用指导
   - 添加示例和最佳实践

4. **测试**
   - 安装插件到 Claude Code
   - 尝试触发 skill
   - 验证 Claude 正确应用指导

5. **迭代**
   - 根据实际使用调整 description
   - 改进内容清晰度
   - 添加更多示例

## 📚 更多资源

- [Claude Code 官方文档](https://code.claude.com/docs/en/plugins)
- [官方插件市场](https://github.com/anthropics/claude-plugins-official)
- [Plugin 开发指南](https://code.claude.com/docs/en/plugins/development)

---

**Happy Skill Building! 🎉**
