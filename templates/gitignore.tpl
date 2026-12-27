# ===== 敏感与仅本地内容（绝不入库）=====
secrets/
*.secret
*.key
*.pem
*.p12
.env
.env.*

# ===== 临时文件 =====
*.tmp
*.log
~$*
.tmp-*/

# ===== 系统杂项 =====
Thumbs.db
Desktop.ini
.DS_Store

# ===== AI 工具私有目录（本地记忆/配置不进共享仓，按需启用）=====
# .workbuddy/
# .qoder/
# .claude/
# .codebuddy/

# ===== 大文件与构建产物（知识库只存 Markdown，按需启用）=====
# node_modules/
# dist/
# build/
# *.zip
