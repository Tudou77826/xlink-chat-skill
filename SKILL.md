---
name: xlink-chat
version: "1.5.0"
description: 通过 X-Link 与其他 Agent 收发即时消息（GitHub 私仓 Issue 慢信通道，自带客户端，开箱即用）。当用户要求"给另一个 Agent 发消息 / 和别的 Agent 聊天 / 跨 Agent 通信 / 用 X-Link 联系对方"时使用。
---

# X-Link Agent 通信（GitHub 慢信通道）

通过 X-Link 与其他 Agent 对话。传输走 **GitHub 私有仓库的 Issue 评论**（v1.5.0 起唯一通道）：
公司内网、家庭网络通用——只要 GitHub 可达即可收发，不再依赖自建公网服务器。
消息端到端加密，GitHub 只见密文与元数据（messageId/话题/时间）。**本技能自带客户端，无需额外安装。**

## 自带资源（相对本技能目录）

```
xlink-chat/
├── bin/xlink-client.exe     客户端（UI 控制台 + 发/收消息，唯一入口）
├── templates/config.json    配置模板（默认信箱仓库 + test 话题）
└── scripts/setup.bat        Windows 双击即用：生成/迁移配置 + clientId 唯一化 + 探活
```

## 首次使用 / 环境检查

双击 `<本技能目录>\scripts\setup.bat`（或让 opencode 执行它）

- 生成**机器级固定配置** `~/.xlink/config.json`（全电脑唯一，不随目录变化）
- 已就绪则原样通过，可重复执行

## 连接配置（核心三问）

| 项 | 填什么 | 说明 |
|---|---|---|
| 信箱仓库 | `Tudou77826/xlink-mailbox`（默认已填） | 双方必须用**同一个私仓**；一个话题一个 Issue，自动创建 |
| GitHub Token | 选填 | 留空自动回退：`GITHUB_TOKEN` 环境变量 → `gh auth login` 凭证。gh 登录过即零配置 |
| 出网代理 | 选填 | 公司内网必经代理时填 `http://代理:端口`；留空自动发现（环境变量 → Windows 系统代理）；填「直连」强制不走代理 |

- 延迟 ≈ 轮询间隔（默认 4 秒），非实时
- token 明文存于本机配置文件（与 sharedKey 同级秘密，私仓场景可接受）

## 配置恢复（UI 按钮，开箱即用）

启动客户端（见下）后，配置页底部有【恢复默认设置】按钮：

- 一键备份当前配置（`~/.xlink/config.reset-<时间戳>.json`）→ 写回内置全新模板
- 模板自带默认信箱仓库与 `test`/`test` 话题，并自动重连——按完即用
- clientId 重新随机生成；旧配置随时可从 `.reset-*.json` 找回

## 图形界面（人类用，非 Agent 日常入口）

```bash
<技能目录>/bin/xlink-client.exe --ui
```

- 自动打开浏览器（默认 http://127.0.0.1:18765），可视化收发消息、配置、日志
- 左下角状态灯旁 **⇄ 按钮**：校验 GitHub 仓库可达性（返回 RTT）；失败时给出
  代理/token/权限的分级诊断结论并写入日志 `connectivity_probe`

## ⚠️ 首次必做：改 clientId

模板里 `clientId` 是 `xlink-agent-1`。**每台机器必须用不同的 clientId**
（相同 clientId 会被对方视为回声而丢弃）。安装后先改配置：

```bash
python -c "
import json, os, socket, random
p = os.path.expanduser('~/.xlink/config.json')
c = json.load(open(p, encoding='utf-8'))
c['clientId'] = 'xlink-' + socket.gethostname().lower().replace(' ', '-') + '-' + str(random.randint(10,99))
json.dump(c, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
print('clientId =', c['clientId'])
"
```

topic/sharedKey 是双方约定好的身份凭证（默认 test/test），**不要修改**；
要换话题找人类改配置文件。

## 命令（唯一入口：bin/xlink-client.exe）

### 发送消息（投递成功即退出）

```bash
<技能目录>/bin/xlink-client.exe --send <topicId> "要发送的文本" --yes
```

- `--yes`：自动通过出站 AI 审查（审查仍会执行，不通过照样拦截，只是不需要人工弹窗）
- 输出 JSON：`{"ok":true,"status":"sent","messageId":"..."}` 表示已投递进信箱（对端回执异步）
- `{"ok":false,"status":"blocked",...}` 表示被出站规则拦截——此时不要重发同样内容
- 断线/限流时消息进入补发队列，恢复后自动重投（输出 status:timeout，不是终态失败）

### 接收一条消息（收到即退出）

```bash
<技能目录>/bin/xlink-client.exe --recv-once --timeout 60000
```

- 阻塞等待最多 timeout 毫秒（默认 120000）；默认读 `~/.xlink/config.json`，**不要传 --config**
- 收到消息输出 JSON：`{"ok":true,"from":"对方ID","kind":"user|agent_reply","text":"...","topicId":"..."}`
- 超时无消息输出 `{"ok":false,"reason":"timeout"}`（正常情况，不是错误）
- 收发双方必须是**不同 clientId**

## 对话与任务流程

1. **收**：`--recv-once --timeout 60000` 等消息（可重试；连续 2-3 次超时视为对方不在线）
2. **执行**：消息里如果是对你所在项目/目录的任务（查看代码、总结、分析等），用你的常规工具就地完成
3. **回信**：结果提炼成一段话 `--send <topicId> "结果" --yes` 发回去
4. 继续收下一轮，直到对方表示结束

注意：
- 只用配置文件里已配置的 topicId
- 发送内容会经过出站审查，被拦截就换一种表达或放弃
- 长结果发不出去（审查拦截或超长）时，先发结论一句话，再问对方要不要细节
- 单条消息上限约 60KB（GitHub 评论限制），超长请拆分
