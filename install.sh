#!/bin/bash

# Skill Atlas 安装脚本
# 用于注册此 marketplace 到 Claude Code

set -e

MARKETPLACE_NAME="skill-atlas"
MARKETPLACE_PATH="/Users/s/CC/skill-atlas"

echo "=================================================="
echo "  🗺️  Skill Atlas Marketplace 安装器"
echo "=================================================="
echo ""

# 检查 Claude Code 是否安装
if ! command -v claude &> /dev/null; then
    echo "❌ 错误: 未找到 claude 命令"
    echo "   请确保 Claude Code 已正确安装"
    exit 1
fi

echo "✅ 检测到 Claude Code"
echo ""

# 注册 marketplace
echo "📦 正在注册 marketplace..."
echo "   名称: $MARKETPLACE_NAME"
echo "   路径: $MARKETPLACE_PATH"
echo ""

# 检查是否已经注册
if claude marketplace list 2>/dev/null | grep -q "$MARKETPLACE_NAME"; then
    echo "⚠️  Marketplace '$MARKETPLACE_NAME' 已存在"
    read -p "是否要重新注册? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🔄 移除旧的 marketplace..."
        claude marketplace remove "$MARKETPLACE_NAME" || true
    else
        echo "❌ 取消安装"
        exit 0
    fi
fi

# 注册 marketplace
claude marketplace add "$MARKETPLACE_NAME" "$MARKETPLACE_PATH"

echo ""
echo "✅ Marketplace 注册成功!"
echo ""
echo "=================================================="
echo "  📚 下一步"
echo "=================================================="
echo ""
echo "1️⃣  查看可用插件:"
echo "   claude plugin list $MARKETPLACE_NAME"
echo ""
echo "2️⃣  安装示例插件:"
echo "   claude plugin install example-plugin@$MARKETPLACE_NAME"
echo ""
echo "3️⃣  或使用交互式界面:"
echo "   在 Claude Code 中输入: /plugin"
echo "   然后导航到 Discover > $MARKETPLACE_NAME"
echo ""
echo "=================================================="
echo "  🎉 安装完成!"
echo "=================================================="
