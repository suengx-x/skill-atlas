# Skill Atlas

我的个人 Claude Code 插件市场，用于管理自定义 skills、commands 和 agents。

## 📁 结构

```
skill-atlas/
├── .claude-plugin/
│   └── plugin.json          # Marketplace 元数据
├── plugins/                 # 所有插件存放在这里
│   └── example-plugin/      # 示例插件
│       ├── .claude-plugin/
│       │   └── plugin.json  # 插件元数据
│       └── skills/          # Skills 定义
│           └── example-skill/
│               └── SKILL.md
├── README.md               # 本文件
└── .gitignore
```

## 🚀 使用方法

### 安装 Marketplace

```bash
# 本地开发模式
claude marketplace add skill-atlas /Users/s/CC/skill-atlas

# 或者推送到 Git 后使用 URL
claude marketplace add skill-atlas https://github.com/yourusername/skill-atlas.git
```

### 安装插件

```bash
# 命令行
claude plugin install plugin-name@skill-atlas

# 或交互式
/plugin > Discover > skill-atlas
```

### 更新插件

```bash
# 更新单个插件
claude plugin update plugin-name@skill-atlas

# 更新所有插件
/plugin update
```

## 📝 创建新插件

```bash
# 1. 创建插件结构
cd /Users/s/CC/skill-atlas
mkdir -p plugins/my-new-plugin/.claude-plugin
mkdir -p plugins/my-new-plugin/skills/my-skill

# 2. 创建插件元数据
cat > plugins/my-new-plugin/.claude-plugin/plugin.json << 'EOF'
{
  "name": "my-new-plugin",
  "description": "插件描述",
  "author": {
    "name": "s"
  }
}
EOF

# 3. 创建 skill
cat > plugins/my-new-plugin/skills/my-skill/SKILL.md << 'EOF'
---
name: my-skill
description: 描述何时触发此 skill
version: 1.0.0
---

# My Skill

Skill 内容...
EOF

# 4. 提交到 Git
git add .
git commit -m "Add my-new-plugin"
```

## 🔄 工作流

1. **开发**: 在 `plugins/` 目录下创建或修改插件
2. **测试**: 安装到 Claude Code 测试功能
3. **提交**: Git commit 保存更改
4. **同步**: Git push 到远程仓库（可选）

## 📦 插件列表

- `example-plugin` - 示例插件，演示 skill 的基本结构

## 🤝 贡献

这是个人 marketplace，欢迎添加自己的 skills！

## 📄 许可

根据需要选择许可证。
