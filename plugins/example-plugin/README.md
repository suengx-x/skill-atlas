# Example Plugin

这是一个示例插件，展示如何为 Claude Code 创建自定义 skills。

## 包含的 Skills

### example-skill

一个简单的示例 skill，展示基本的 skill 结构和最佳实践。

**触发条件**:
- 用户提到 "示例技能"
- 用户询问 "如何创建 skill"
- 用户需要 skill 模板

## 使用方法

```bash
# 安装此插件
claude plugin install example-plugin@skill-atlas

# 或使用交互式界面
/plugin > Discover > skill-atlas > example-plugin
```

## 开发说明

可以基于此示例创建你自己的 skills：

1. 复制 `skills/example-skill/` 目录
2. 重命名为你的 skill 名称
3. 修改 `SKILL.md` 的 frontmatter 和内容
4. 测试 skill 是否正确触发

## 结构

```
example-plugin/
├── .claude-plugin/
│   └── plugin.json      # 插件元数据
├── skills/
│   └── example-skill/
│       └── SKILL.md     # Skill 定义
└── README.md           # 本文件
```
