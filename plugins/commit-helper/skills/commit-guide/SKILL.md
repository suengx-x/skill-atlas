---
name: commit-guide
description: 当用户提到 "创建 commit"、"提交代码"、"commit message"、"git commit" 或需要编写提交信息时使用此 skill
version: 1.0.0
---

# Git Commit 指南

帮助用户编写清晰、规范的 Git commit messages。

## Commit Message 格式

### 标准格式
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Type 类型
- **feat**: 新功能
- **fix**: 修复 bug
- **docs**: 文档更新
- **style**: 代码格式（不影响功能）
- **refactor**: 重构代码
- **test**: 添加测试
- **chore**: 构建工具或辅助工具的变动

### 示例

**好的 commit:**
```
feat(auth): add JWT token validation

- Implement token expiration check
- Add refresh token logic
- Update authentication middleware

Closes #123
```

**不好的 commit:**
```
update stuff
```

## 最佳实践

1. **使用祈使语气**: "add feature" 而非 "added feature"
2. **首行简短**: 不超过 50 字符
3. **主体详细**: 解释 what 和 why，不是 how
4. **引用 issue**: 使用 `Closes #123` 或 `Fixes #456`

## 自动化建议

当用户需要创建 commit 时：
1. 先查看 `git diff` 了解更改
2. 根据更改类型选择合适的 type
3. 编写清晰的 subject
4. 必要时添加详细的 body
