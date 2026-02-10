#!/bin/bash

# 快速创建新插件的脚本

set -e

if [ $# -lt 2 ]; then
    echo "用法: $0 <plugin-name> <skill-name> [category]"
    echo "示例: $0 python-helper pytest-guide development"
    exit 1
fi

PLUGIN_NAME=$1
SKILL_NAME=$2
CATEGORY=${3:-productivity}

echo "🚀 创建新插件: $PLUGIN_NAME"
echo "   Skill: $SKILL_NAME"
echo "   分类: $CATEGORY"
echo ""

# 创建目录结构
mkdir -p "plugins/$PLUGIN_NAME/.claude-plugin"
mkdir -p "plugins/$PLUGIN_NAME/skills/$SKILL_NAME"

# 创建插件元数据
cat > "plugins/$PLUGIN_NAME/.claude-plugin/plugin.json" << EOF
{
  "name": "$PLUGIN_NAME",
  "description": "TODO: 添加插件描述",
  "version": "1.0.0",
  "author": {
    "name": "s"
  }
}
EOF

# 创建 skill 模板
cat > "plugins/$PLUGIN_NAME/skills/$SKILL_NAME/SKILL.md" << 'EOF'
---
name: SKILL_NAME_PLACEHOLDER
description: 当用户提到 "关键词1"、"关键词2" 或讨论相关主题时使用此 skill
version: 1.0.0
---

# Skill Name

简短描述这个 skill 的作用。

## 📋 何时使用

- ✅ 场景 1
- ✅ 场景 2
- ✅ 场景 3

## 🎯 提供的指导

### 部分 1

内容...

### 部分 2

内容...

## 💡 最佳实践

- 建议 1
- 建议 2
- 建议 3

## 📚 参考资源

- [链接 1](url)
- [链接 2](url)
EOF

# 替换占位符
sed -i '' "s/SKILL_NAME_PLACEHOLDER/$SKILL_NAME/g" "plugins/$PLUGIN_NAME/skills/$SKILL_NAME/SKILL.md"

# 创建 README
cat > "plugins/$PLUGIN_NAME/README.md" << EOF
# $PLUGIN_NAME

TODO: 添加插件描述

## 包含的 Skills

### $SKILL_NAME

TODO: 添加 skill 描述

**触发条件**:
- TODO: 列出触发条件

## 使用方法

\`\`\`bash
claude plugin install $PLUGIN_NAME@skill-atlas
\`\`\`
EOF

echo "✅ 插件结构创建成功！"
echo ""
echo "📝 下一步："
echo "   1. 编辑 plugins/$PLUGIN_NAME/.claude-plugin/plugin.json"
echo "   2. 编辑 plugins/$PLUGIN_NAME/skills/$SKILL_NAME/SKILL.md"
echo "   3. 编辑 plugins/$PLUGIN_NAME/README.md"
echo "   4. 手动添加到 .claude-plugin/marketplace.json"
echo ""
echo "   添加以下内容到 marketplace.json 的 plugins 数组："
echo ""
cat << EOF
    {
      "name": "$PLUGIN_NAME",
      "description": "TODO: 添加描述",
      "version": "1.0.0",
      "author": {
        "name": "s"
      },
      "source": "./plugins/$PLUGIN_NAME",
      "category": "$CATEGORY"
    }
EOF
echo ""
echo "   5. git add . && git commit -m 'Add $PLUGIN_NAME' && git push"
