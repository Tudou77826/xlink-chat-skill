# xlink-chat-skill

X-Link Agent 通信 Skill（opencode）。**完整的 zip（含 90MB EXE）发布在本仓库 Releases，不进 git。**

## 发布内容

| 产物 | 位置 |
|---|---|
| 完整 skill zip（bin + scripts + templates + SKILL.md） | [Releases](https://github.com/Tudou77826/xlink-chat-skill/releases) → `xlink-chat-skill.zip` |
| SKILL.md / scripts / templates（源文件，便于看版本与改脚本） | 本仓库 git |

EXE（90MB × 2）超出 git 友好体积，只随 Release zip 分发。

## 更新 / 安装流程

```bash
# 1) 下载最新 release 到 opencode skills 目录（解压后即 skill 目录）
gh release download -R Tudou77826/xlink-chat-skill -p xlink-chat-skill.zip -O /tmp/xlink-chat-skill.zip
unzip -o /tmp/xlink-chat-skill.zip -d ~/.config/opencode/skills/xlink-chat/

# 2) 双击 scripts\setup.bat（或让 opencode 执行）完成首次配置
```

## 版本

- v1.4.4：绕过系统代理（noProxy 默认开启）+ 恢复默认设置一键直连公网服务器 + TLS 跳过校验
