# 🚀 Skill Atlas 快速开始

## 1️⃣ 注册 Marketplace

### 方式 A: 使用安装脚本（推荐）

```bash
cd /Users/s/CC/skill-atlas
./install.sh
```

### 方式 B: 手动注册

```bash
# 本地开发模式
claude marketplace add skill-atlas /Users/s/CC/skill-atlas

# 或者推送到 GitHub 后使用 URL
claude marketplace add skill-atlas https://github.com/yourusername/skill-atlas.git
```

## 2️⃣ 验证安装

```bash
# 查看已注册的 marketplaces
claude marketplace list

# 查看 skill-atlas 中的插件
claude plugin list skill-atlas
```

## 3️⃣ 安装示例插件

```bash
# 安装 example-plugin
claude plugin install example-plugin@skill-atlas

# 或使用交互式界面
# 在 Claude Code 中输入: /plugin
# 导航到: Discover > skill-atlas > example-plugin
```

## 4️⃣ 测试示例 Skill

安装插件后，在 Claude Code 中尝试以下对话：

```
"如何创建 skill？"
"给我一个 skill 模板"
"展示示例技能"
```

如果配置正确，Claude 会自动应用 `example-skill` 的指导。

## 5️⃣ 创建你的第一个 Skill

```bash
cd /Users/s/CC/skill-atlas

# 1. 创建新插件
mkdir -p plugins/my-first-plugin/.claude-plugin
mkdir -p plugins/my-first-plugin/skills/my-skill

# 2. 创建插件元数据
cat > plugins/my-first-plugin/.claude-plugin/plugin.json << 'EOF'
{
  "name": "my-first-plugin",
  "description": "我的第一个自定义插件",
  "version": "1.0.0",
  "author": {
    "name": "s"
  }
}
EOF

# 3. 创建 skill
cat > plugins/my-first-plugin/skills/my-skill/SKILL.md << 'EOF'
---
name: my-skill
description: 当用户提到 "我的技能" 或需要特定帮助时使用
version: 1.0.0
---

# My First Skill

这是我的第一个自定义 skill！

## 功能

- 做某事
- 做另一件事

## 使用场景

当用户需要...
EOF

# 4. 提交更改
git add .
git commit -m "Add my-first-plugin"

# 5. 更新 marketplace（如果使用 Git URL）
# git push

# 6. 安装新插件
claude plugin install my-first-plugin@skill-atlas
```

## 6️⃣ 常见命令

```bash
# 查看已安装的插件
claude plugin list

# 更新插件
claude plugin update plugin-name@skill-atlas

# 更新所有插件
claude plugin update --all

# 卸载插件
claude plugin uninstall plugin-name@skill-atlas

# 移除 marketplace
claude marketplace remove skill-atlas
```

## 🎯 实用技巧

### 开发工作流

1. **本地开发**: 在 `skill-atlas/plugins/` 下创建/修改插件
2. **实时测试**: 使用 `claude plugin update` 重新加载更改
3. **Git 管理**: 定期 commit 保存进度
4. **远程备份**: Push 到 GitHub/GitLab（可选）

### 组织 Skills

```
plugins/
├── code-helpers/          # 代码相关的 skills
│   ├── commit-helper/
│   ├── code-review/
│   └── refactoring/
├── productivity/          # 生产力工具
│   ├── time-tracking/
│   └── task-management/
└── learning/             # 学习辅助
    ├── concept-explainer/
    └── code-patterns/
```

### Skill 命名约定

- 使用 kebab-case: `my-skill-name`
- 保持描述性: `git-commit-helper` 优于 `helper`
- 避免版本号: `python-linter` 优于 `python-linter-v1`

## 🐛 故障排除

### Marketplace 未显示

```bash
# 检查 marketplace 是否正确注册
claude marketplace list

# 如果未显示，重新注册
claude marketplace add skill-atlas /Users/s/CC/skill-atlas
```

### Plugin 无法安装

```bash
# 检查插件结构
ls -la plugins/plugin-name/.claude-plugin/plugin.json

# 验证 JSON 格式
cat plugins/plugin-name/.claude-plugin/plugin.json | python3 -m json.tool
```

### Skill 未触发

- 检查 `description` 字段是否清晰
- 使用更具体的触发短语
- 避免与其他 skills 冲突

## 📚 更多资源

- 主 README: [README.md](README.md)
- 示例插件: [plugins/example-plugin/](plugins/example-plugin/)
- 官方文档: https://code.claude.com/docs/en/plugins

---

**Have fun building skills! 🎉**
