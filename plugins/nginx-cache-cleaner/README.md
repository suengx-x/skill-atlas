# Nginx Cache Cleaner

清理客户端域名缓存（DNS、HSTS、浏览器）以便调试 Nginx 配置的专业工具。

## 🎯 功能特性

当调试 Nginx 配置时，客户端缓存（DNS、HSTS、浏览器）常导致不同客户端对同一域名的访问行为不一致。本插件提供：

- 🔧 **自动化脚本**：跨平台 DNS 缓存清理和综合域名测试
- 📚 **详细指南**：浏览器 HSTS 缓存清理和 Nginx 调试检查清单
- ✅ **系统化流程**：完整的缓存清理和验证工作流

## 📦 包含内容

### Skill: `clear-domain-cache`

主技能，提供：
- DNS 缓存清理（macOS/Linux）
- HSTS 缓存清理指导
- 浏览器缓存清理建议
- 域名测试和验证

### 脚本工具

- **`flush-dns.sh`** - 智能 DNS 缓存清理
  - 自动检测操作系统（macOS/Linux）
  - 支持多种 DNS 服务（systemd、nscd、dnsmasq）

- **`test-domain.sh`** - 综合域名测试
  - HTTP/HTTPS 响应测试
  - HSTS 头检测
  - DNS 解析验证
  - 缓存绕过测试

### 参考文档

- **`browser-hsts-guide.md`** - 浏览器 HSTS 缓存详细清理指南
  - Chrome/Firefox/Safari/Edge/Opera 具体步骤
  - 手动文件编辑方法
  - HSTS preload 列表处理

- **`nginx-debug-checklist.md`** - Nginx 调试完整检查清单
  - 系统化调试流程
  - 配置验证步骤
  - 常见场景解决方案

## 🚀 使用方法

### 安装插件

```bash
# 确保已添加 skill-atlas marketplace
claude marketplace add skill-atlas suengx-x/skill-atlas

# 安装插件
claude plugin install nginx-cache-cleaner@skill-atlas
```

### 触发技能

在 Claude Code 中说出以下任何短语：

- "清理 example.com 的缓存"
- "重置 example.com 访问状态"
- "刷新 example.com 的 DNS"
- "清理 HSTS 缓存"
- "调试 nginx 配置"
- "测试 nginx"
- "不同客户端访问行为不一致"

### 典型工作流

1. **修改 Nginx 配置后验证**
   ```bash
   # Claude 会帮助您执行：
   sudo nginx -t && sudo nginx -s reload
   ./scripts/flush-dns.sh
   ./scripts/test-domain.sh yourdomain.com
   ```

2. **处理 HSTS 问题**
   - 技能会指导您清理浏览器 HSTS 缓存
   - 或提供使用 curl 绕过的方法

3. **系统化调试**
   - 参考详细的 Nginx 调试检查清单
   - 完整的故障排查流程

## 📋 使用示例

### 场景 1：刚配置好 Nginx，想确认生效

```
用户：请帮我测试 jiangmingbai.cn 的 nginx 配置是否生效

Claude 会：
1. 清理您的 DNS 缓存
2. 运行测试脚本检查 HTTP/HTTPS 响应
3. 检测是否有 HSTS 头
4. 提供详细的诊断信息
5. 告诉您如何验证配置正确
```

### 场景 2：修改了配置但浏览器还是显示旧内容

```
用户：我改了 nginx 配置，但浏览器还是老样子

Claude 会：
1. 帮您验证 Nginx 配置已重载
2. 清理 DNS 缓存
3. 指导清理浏览器缓存和 HSTS 缓存
4. 提供 curl 命令验证服务器响应
5. 诊断问题根源
```

### 场景 3：HSTS 导致无法测试 HTTP

```
用户：浏览器总是自动跳转到 HTTPS，我想测试 HTTP 配置

Claude 会：
1. 解释 HSTS 缓存的影响
2. 提供详细的浏览器 HSTS 缓存清理步骤
3. 或建议使用 curl 绕过 HSTS
4. 帮您验证 HTTP 配置
```

## 🎓 技能质量

- ✅ Skill-reviewer 评级：**优秀 (9/10)**
- ✅ 遵循 Claude Code 插件最佳实践
- ✅ 完整的渐进式披露设计
- ✅ 生产就绪的脚本和工具
- ✅ 详细的参考文档

## 🔧 高级用法

### 直接运行脚本

```bash
# 进入技能目录
cd ~/.claude/plugins/nginx-cache-cleaner@skill-atlas/skills/clear-domain-cache/scripts

# 清理 DNS 缓存
./flush-dns.sh

# 测试域名
./test-domain.sh jiangmingbai.cn

# 测试特定路径
./test-domain.sh jiangmingbai.cn /api/health
```

### 查看参考文档

```bash
cd ~/.claude/plugins/nginx-cache-cleaner@skill-atlas/skills/clear-domain-cache/references

# 查看浏览器 HSTS 清理指南
cat browser-hsts-guide.md

# 查看 Nginx 调试检查清单
cat nginx-debug-checklist.md
```

## 📝 注意事项

### 技能会提供指导，但某些步骤需要您手动操作：

- ✅ **自动执行**：DNS 缓存清理（需要确认 sudo 权限）
- ✅ **自动执行**：域名测试脚本
- ⚠️ **需要手动**：浏览器 HSTS 缓存清理（技能会提供详细步骤）
- ⚠️ **需要手动**：浏览器普通缓存清理（或使用 curl 绕过）

### 权限要求

- DNS 缓存清理需要 `sudo` 权限（macOS/Linux）
- 脚本需要可执行权限（已自动设置）

## 🤝 适用场景

- Nginx 配置调试
- 域名迁移验证
- HTTPS/SSL 配置测试
- 域名解析问题排查
- 多客户端行为一致性验证
- 开发环境配置测试

## 📄 版本

- **当前版本**：1.0.0
- **作者**：s
- **类别**：DevOps

## 🔗 相关资源

- [Nginx 官方文档](https://nginx.org/en/docs/)
- [HSTS 规范](https://tools.ietf.org/html/rfc6797)
- [Claude Code 文档](https://docs.anthropic.com/claude-code)
