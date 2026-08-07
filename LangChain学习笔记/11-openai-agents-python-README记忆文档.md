---
created: 2026-08-06
tags:
  - Python
  - Agent
  - OpenAI
  - 记忆卡片
source: C:\\Users\\EDY\\AI_project\\openai-agents-python\\README.md
---

# openai-agents-python README 记忆文档

> 目标：不看 README，也能用自己的话说清楚这个项目是什么、解决什么问题、如何开始使用。

## 一句话背诵

> OpenAI Agents SDK for Python 是一个用于构建多轮、多工具、多 Agent AI 应用的轻量 Python 框架。

它负责管理模型调用、工具执行、任务转移、安全检查、会话状态和运行追踪。

## 1. 项目是什么

```text
普通 API 调用：用户问题 -> 模型 -> 答案

Agent 工作流：
用户问题 -> 模型判断 -> 调用工具/转移任务 -> 继续运行 -> 最终答案
```

这个仓库是 **SDK 源码**，不是一个具体的客服、数据分析或 SQL 应用。

可以把它理解成：

```text
OpenAI 模型
    + Python Agent 配置
    + 工具调用
    + 多 Agent 协作
    + 安全检查
    + 会话记忆
    + 运行追踪
    = Agent 应用框架
```

## 2. 七个核心概念

记忆口诀：

> Agent 定义，Runner 推进，Tool 做事，Handoff 分工，Guardrail 守门，Session 记忆，Trace 观察。

| 概念          | 必须记住的一句话               |     |
| ----------- | ---------------------- | --- |
| `Agent`     | 定义一个有角色、指令和能力的智能体      |     |
| `Runner`    | 推进 Agent 的多轮运行循环       |     |
| `Tool`      | 把 Python 函数或外部服务交给模型调用 |     |
| `Handoff`   | 把任务转交给另一个专业 Agent      |     |
| `Guardrail` | 在输入、输出或工具执行前后进行安全检查    |     |
| `Session`   | 保存跨轮次的对话和运行状态          |     |
| `Tracing`   | 记录模型、工具、转移和异常，方便调试     |     |

## 3. 必须记住的运行链路

```text
用户输入
  -> Agent 接收任务
  -> Runner 启动运行
  -> 模型判断下一步
  -> 直接回答，或调用 Tool，或 Handoff
  -> Tool 返回结果
  -> 结果回到模型继续处理
  -> Runner 判断是否结束
  -> result.final_output
```

关键理解：

- 模型本身不会自动访问你的数据库、文件和系统。
- Agent 的能力来自 `tools`、`handoffs` 和其他配置。
- `Runner` 才负责把“模型决定”和“工具执行”串成循环。
- `final_output` 是最终答案，不代表整个运行过程只有这一条消息。

### 分五阶段理解

#### 阶段一：定义能力

```python
agent = Agent(
    name="Assistant",
    instructions="你是一个数据分析助手",
    tools=[get_table_schema],
)
```

`Agent` 规定模型的角色、任务要求和可使用的工具。

#### 阶段二：启动运行

```python
result = await Runner.run(agent, "查询订单表结构")
```

`Runner` 接收 Agent 和用户问题，开始运行循环。

#### 阶段三：模型做决定

模型根据问题判断：

```text
我能直接回答吗？
是否需要调用工具？
是否需要转交给其他 Agent？
```

#### 阶段四：执行并继续

如果模型决定调用：

```python
get_table_schema("dws_order")
```

SDK 会执行这个 Python 函数，再把函数结果交给模型。模型可能继续调用工具，也可能生成最终回答。

#### 阶段五：返回结果

任务完成后读取最终答案：

```python
print(result.final_output)
```

### 最核心的记忆

```text
Agent 定义能力
  -> Runner 推进循环
  -> 模型决定行动
  -> Tool 执行任务
  -> 结果返回模型
  -> 输出最终答案
```

## 4. 最小代码骨架

```python
import asyncio

from agents import Agent, Runner


async def main() -> None:
    agent = Agent(
        name="Assistant",
        instructions="You are a helpful assistant.",
    )

    result = await Runner.run(
        agent,
        "请用一句话解释什么是 Python 函数",
    )

    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main())
```

代码记忆：

```text
Agent(...)        定义 Agent
Runner.run(...)   运行 Agent
result.final_output  读取最终答案
asyncio.run(main())  启动异步程序
```

## 5. README 中的安装信息

- Python `3.10` 或更高版本
- 安装 SDK：

```powershell
pip install openai-agents
```

- 使用 `uv` 时：

```powershell
uv init
uv add openai-agents
```

- 运行前需要配置 API Key
- 生产项目不要把 API Key 写进 Python 文件或提交到 GitHub

## 6. README 介绍的 Agent 类型

| 类型             | 用途                    |
| -------------- | --------------------- |
| Text Agent     | 普通文本问答和工具调用           |
| Sandbox Agent  | 在隔离工作区中查看文件、运行命令、修改代码 |
| Realtime Agent | 低延迟、实时语音和多模态交互        |
| Voice Agent    | 语音转文本、Agent 处理、文本转语音  |


Windows 注意：README 中的 Unix 本地沙箱示例不能直接照搬到 Windows。Windows 更适合使用 Docker 沙箱客户端或托管沙箱客户端。

## 7. Tool 和多 Agent

### Tool

```python
from agents.decorators import tool


@tool
def get_table_schema(table_name: str) -> str:
    """返回指定表的字段结构。"""
    return "order_id: BIGINT, amount: DECIMAL"
```

记住：

```text
Python 函数 + 类型标注 + 文档字符串
        -> 模型可以理解并调用的 Tool
```

### Handoff

任务负责人发生变化：

```text
分流 Agent -> SQL Agent
```

### Agents as Tools

主 Agent 仍然负责和用户沟通，只把专业任务作为工具交给子 Agent：

```text
主 Agent -> 调用专业 Agent 工具 -> 主 Agent 整合结果
```

记忆区别：

> Handoff 是“换人负责”；Agents as Tools 是“请专家帮忙，但我继续负责”。

## 8. 这个项目的工程工具

```text
uv       依赖管理
pytest   测试
ruff     格式化和静态检查
mypy     类型检查
pyright  类型分析
MkDocs   文档构建
```

源码目录记忆：

```text
src/agents/       SDK 核心源码
examples/         功能示例
docs/             项目文档
tests/            测试
pyproject.toml    项目配置和依赖
uv.lock           锁定依赖版本
```

## 9. README 自测题

### 问：这个项目是一个完整的业务 Agent 吗？

答：不是。它是用于构建 Agent 应用的 Python SDK。

### 问：Agent 和 Runner 分别做什么？

答：`Agent` 定义角色和能力，`Runner` 推进实际运行。

### 问：模型如何访问数据库？

答：开发者把数据库查询封装成 Tool，模型只能通过 Tool 间接访问。

### 问：Handoff 和 Agents as Tools 有什么区别？

答：Handoff 转移任务控制权；Agents as Tools 保留主 Agent 的控制权。

### 问：为什么需要 Tracing？

答：为了查看模型为什么调用工具、调用了什么参数、哪一步报错以及每一步耗时。

### 问：README 之后应该看什么？

答：先看 `examples/basic`，再看 `src/agents/agent.py`、`run.py` 和 `tool.py`。

## 10. 30 秒复述模板

不看资料，尝试复述：

> `openai-agents-python` 是一个 Python Agent SDK。它用 `Agent` 定义角色和能力，用 `Runner` 推进运行循环。模型可以通过 Tool 调用 Python 函数，也可以通过 Handoff 把任务交给专业 Agent。Guardrail 负责安全检查，Session 负责保存对话，Tracing 负责记录运行过程。项目还支持沙箱、语音和实时 Agent。

## 11. 复习计划

- [x] 第 1 遍：只背“一句话背诵”和“七个核心概念”
- [ ] 第 2 遍：自己画出运行链路
- [ ] 第 3 遍：不看资料写出最小代码骨架
- [ ] 第 4 遍：给 Agent 增加一个 `get_table_schema` 工具
- [ ] 第 5 遍：解释 Handoff、Guardrail 和 Tracing
- [ ] 第 6 遍：打开源码，对照 `Agent`、`Runner`、`Tool` 的定义

相关笔记：

- [[LangChain学习笔记/10-openai-agents-python项目源码解析]]
- [[LangChain学习笔记/09-OpenAI Agents SDK for Python小白入门]]
- [[Python学习笔记/Python学习笔记]]

## 12. 第一个可运行的第三方 API Agent

源文件：`C:\Users\EDY\Desktop\hello_agent.py`

接口配置：

```text
Base URL: https://api.tokenskingdom.com/v1
API: Responses API
Model: gpt-5.6-sol
```

### 完整代码

```python
# 导入 asyncio，用于运行 Python 异步程序
import asyncio

# 导入 os，用于读取系统环境变量
import os

# 从 openai SDK 中导入异步客户端
from openai import AsyncOpenAI

# 从 Agents SDK 中导入需要使用的功能
from agents import (
    Agent,                    # 定义一个 Agent
    Runner,                   # 运行 Agent
    set_default_openai_api,   # 设置默认使用哪种 API
    set_default_openai_client,# 设置默认的模型客户端
    set_tracing_disabled,     # 是否关闭运行追踪
)


# 创建一个异步 OpenAI 客户端
client = AsyncOpenAI(
    # 从 PowerShell 环境变量中读取 API Key
    # 这里写的是环境变量名，不是真实的 API Key
    api_key=os.environ["TOKENS_KINGDOM_API_KEY"],

    # 设置第三方 API 的 Base URL
    # SDK 会在这个地址后面拼接 /responses 等接口路径
    base_url="https://api.tokenskingdom.com/v1",
)


# 告诉 Agents SDK：以后默认使用刚才创建的 client
set_default_openai_client(
    # 指定第三方 API 客户端
    client=client,

    # 不使用第三方 API Key 上传 OpenAI Tracing
    # 因为这个 Key 属于第三方服务，不是 OpenAI 官方 Key
    use_for_tracing=False,
)


# 指定使用 Responses API
# 你的第三方接口支持的是 Responses API
set_default_openai_api("responses")


# 关闭 Agents SDK 的 Tracing
# 避免 SDK 使用第三方 Key 访问 OpenAI 的追踪服务
set_tracing_disabled(True)


# 定义一个异步函数
# async 表示函数内部可以使用 await
async def main() -> None:
    # 创建一个 Agent
    agent = Agent(
        # 给 Agent 起一个名字，方便识别
        name="Assistant",

        # instructions 是 Agent 的行为说明
        # 它告诉模型应该扮演什么角色、如何回答
        instructions="You are a helpful assistant.",

        # 指定第三方服务支持的模型名称
        # 模型名称必须和服务商后台提供的名称完全一致
        model="gpt-5.6-sol",
    )


    # 运行 Agent
    # Runner 会把用户问题发送给模型，并处理返回结果
    result = await Runner.run(
        # 指定要运行的 Agent
        agent,

        # 传给 Agent 的用户问题
        "请用一句话解释什么是 Python 函数",
    )


    # 读取 Agent 的最终回答
    # final_output 通常是字符串
    print(result.final_output)


# 判断当前文件是否是直接运行的主程序
# 如果这个文件被其他文件 import，这里的代码不会执行
if __name__ == "__main__":
    # 启动 asyncio 事件循环，并运行异步 main 函数
    asyncio.run(main())

### 运行方式

先在当前 PowerShell 终端设置环境变量。真实 Key 不能写入代码、笔记或 Git：

```powershell
$env:TOKENS_KINGDOM_API_KEY = "你的API Key"
python .\hello_agent.py
```

成功输出：

```text
Python 函数是一段可重复调用、用于完成特定任务的代码块。
```

### 本次排错记录

1. `No such file or directory`：终端目录和 `hello_agent.py` 所在目录不同。
2. `KeyError: 'sk-...'`：错误地把真实 Key 当成了环境变量名称。
3. 正确读取方式：`os.environ["TOKENS_KINGDOM_API_KEY"]`。
4. `model_not_found`：模型 ID 必须与服务端支持的名称完全一致。
5. 本次验证可用的模型 ID 是 `gpt-5.6-sol`。

### 代码运行链路

```text
PowerShell 环境变量
  -> AsyncOpenAI 读取 API Key 和 Base URL
  -> 注册为 Agents SDK 默认客户端
  -> 指定 Responses API
  -> Agent 使用 gpt-5.6-sol
  -> Runner.run() 发起请求并推进运行
  -> result.final_output
  -> print() 输出答案
```
