---
created: 2026-08-06
tags:
  - Python
  - Agent
  - OpenAI
  - SDK
  - 源码解析
status: active
source_project: C:\\Users\\EDY\\AI_project\\openai-agents-python
---

# openai-agents-python 项目源码解析

> 学习目标：先能运行一个 Agent，再理解 `Agent -> Runner -> Model -> Tool/Handoff -> Result/Tracing` 这条主链路，最后再进入沙箱、会话、语音和实时 Agent。

## 1. 项目定位

这个仓库是 **OpenAI Agents SDK for Python** 的源码仓库，不是一个具体的业务 Agent 应用。它提供了构建 Agent 应用所需的运行时、工具调用、多 Agent 协作、安全检查、会话和追踪能力。

本地项目路径：

```text
C:\Users\EDY\AI_project\openai-agents-python
```

当前配置快照：

- 包名：`openai-agents`
- 版本：`0.19.4`
- Python：`>=3.10`
- 构建：`hatchling`
- 依赖管理：`uv`
- 测试：`pytest`、`pytest-asyncio`
- 代码质量：`ruff`、`mypy`、`pyright`
- 文档：MkDocs Material
- 许可证：MIT

它解决的问题不是“调用一次模型”，而是管理一个多轮 Agent 工作流：模型决定下一步，SDK 执行工具或转移任务，再把结果交给模型，直到得到最终输出或达到停止条件。

## 2. 核心运行链路

```text
用户输入
  -> Runner.run()
  -> Agent 读取 instructions、tools、handoffs、model_settings
  -> 模型决定：直接回答 / 调用工具 / 转移给其他 Agent
  -> SDK 执行工具、Guardrail 或 Handoff
  -> 结果回到运行循环
  -> RunResult.final_output
  -> Tracing 记录全过程
```

最小示例：

```python
import asyncio

from agents import Agent, Runner


async def main() -> None:
    agent = Agent(
        name="Assistant",
        instructions="You are a helpful assistant.",
    )

    result = await Runner.run(agent, "用一句话解释什么是 Python 函数")
    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main())
```

这里的职责分工是：

| 对象 | 作用 |
|---|---|
| `Agent` | 定义角色、指令、模型、工具和协作关系 |
| `Runner` | 启动并推进 Agent 的运行循环 |
| `Model` | 负责与具体模型或模型供应商通信 |
| `Tool` | 把 Python 函数或外部能力暴露给模型 |
| `Handoff` | 把当前任务交给另一个专业 Agent |
| `Guardrail` | 检查输入、输出或工具调用是否符合规则 |
| `RunResult` | 保存最终输出、运行条目和恢复信息 |
| `Trace` | 记录模型调用、工具调用、转移和异常 |

## 3. 目录地图

### 源码目录 `src/agents/`

| 路径 | 学习重点 |
|---|---|
| `agent.py` | `Agent` 的公开配置和行为 |
| `run.py` | `Runner`、`RunConfig` 和运行入口 |
| `run_internal/` | 运行循环、轮次准备、工具执行、流式处理等内部逻辑 |
| `tool.py` | 函数工具、托管工具、MCP 工具、Shell、Computer 等 |
| `function_schema.py` | 从 Python 函数生成工具参数 JSON Schema |
| `strict_schema.py` | 严格结构化输入输出的转换和校验 |
| `handoffs/` | Agent 之间的任务转移和历史记录处理 |
| `guardrail.py`、`tool_guardrails.py` | 输入、输出和工具级安全检查 |
| `models/` | Responses、Chat Completions、第三方模型和 Provider 适配 |
| `result.py`、`items.py` | 最终结果、模型消息、工具调用和运行条目 |
| `memory/` | 会话历史、SQLite、Redis、MongoDB 等会话策略 |
| `tracing/` | Trace、Span、处理器和导出 |
| `sandbox/` | 工作区、文件、命令执行、沙箱会话和权限边界 |
| `voice/` | 语音转文本、Agent 工作流和文本转语音管线 |
| `realtime/` | Realtime WebSocket 低延迟 Agent |
| `extensions/` | 可选或实验性扩展，例如第三方沙箱和内存能力 |

### 其他目录

| 路径                   | 作用                             |
| -------------------- | ------------------------------ |
| `examples/`          | 可以直接阅读和运行的功能示例，建议优先学习          |
| `docs/`              | MkDocs 文档源码；`docs/zh/` 是中文文档目录 |
| `tests/`             | 单元测试、集成测试和行为快照，是理解边界的好材料       |
| `integration_tests/` | 需要外部服务或更完整环境的集成测试              |
| `pyproject.toml`     | 依赖、可选功能、质量工具和测试配置              |
| `uv.lock`            | 已锁定的依赖版本，不建议手工修改               |
| `AGENTS.md`          | 仓库贡献规范、测试命令和源码边界说明             |

## 4. `Agent`：定义能力和行为

`Agent` 不是“自动拥有所有能力的机器人”，而是一个配置对象。最常用的配置包括：

```python
agent = Agent(
    name="Data assistant",
    instructions="只使用已提供的数据回答，不要编造字段。",
    tools=[get_table_schema],
    output_type=AnswerModel,
    handoffs=[sql_agent],
)
```

常用字段：

- `name`：Agent 名称
- `instructions`：角色、目标、边界和输出要求
- `model`：模型名称或模型对象
- `model_settings`：模型调用参数
- `tools`：可调用的工具列表
- `handoffs`：可转移到的其他 Agent
- `input_guardrails`：处理用户输入前的检查
- `output_guardrails`：生成最终输出前的检查
- `output_type`：结构化输出类型，常与 Pydantic 一起使用
- `context`：通过 `Runner.run()` 传入的应用状态，不等于自动发送给模型的文本

## 5. `Runner`：推进运行循环

常用入口：

```python
result = await Runner.run(agent, input="请查询订单数据")
result = Runner.run_sync(agent, input="请生成摘要")
streamed = Runner.run_streamed(agent, input="请逐步输出")
```

- `Runner.run()`：异步运行，适合服务端和异步应用
- `Runner.run_sync()`：同步包装，适合简单脚本和教学示例
- `Runner.run_streamed()`：流式接收运行事件

运行循环通常会处理：

1. 准备 Agent 和上下文
2. 调用模型
3. 解析模型输出
4. 执行函数工具或托管工具
5. 执行 Guardrail、审批和 Handoff
6. 将工具结果放回下一轮输入
7. 判断是否结束、是否超过最大轮次或需要返回错误

阅读顺序建议：先看 `src/agents/run.py` 的公开入口，再看 `src/agents/run_internal/run_loop.py`、`tool_execution.py` 和 `turn_resolution.py`。

## 6. Tool：把 Python 能力交给 Agent

工具本质上是一个有明确输入和输出的 Python 函数。SDK 会根据函数签名、类型标注和文档字符串生成模型可理解的工具描述。

```python
from agents import Agent, Runner
from agents.decorators import tool


@tool
def get_table_schema(table_name: str) -> str:
    """返回指定表的字段结构。"""
    schemas = {
        "dws_order": "order_id: BIGINT, pay_amount: DECIMAL, dt: DATE",
    }
    return schemas.get(table_name, "未找到该表")


agent = Agent(
    name="数据仓库助手",
    instructions="需要表结构时调用工具；没有数据时不要编造。",
    tools=[get_table_schema],
)

result = await Runner.run(agent, "请告诉我 dws_order 的字段")
```

工具设计原则：

- 输入参数清晰、类型明确
- 函数文档字符串说明用途、参数和返回值
- 返回结构稳定，失败时返回可理解的错误信息或抛出明确异常
- 数据库、文件系统和网络操作要在函数内部实现，模型不能直接越过工具访问它们
- 写操作、删除操作和敏感操作要增加审批、权限和 Guardrail

项目中的工具类型还包括 MCP、Web Search、File Search、Code Interpreter、Computer、Shell、Apply Patch 和自定义工具。

## 7. Handoff 与 Agents as Tools

这两个概念都用于多 Agent，但控制权不同。

### Handoff：转移控制权

```text
分流 Agent -> 订单 Agent
分流 Agent -> 退款 Agent
```

被转移的 Agent 接管后续对话，适合不同 Agent 拥有清晰的职责边界。

### Agents as Tools：保留主 Agent 控制权

```text
主 Agent -> 调用订单专家工具 -> 主 Agent 整合结果
```

适合主 Agent 继续负责用户沟通，只把专业问题交给子 Agent 处理。

选择建议：

- 需要换负责人：使用 Handoff
- 需要专家提供意见：使用 Agents as Tools
- 初学阶段先使用一个 Agent 和几个 Tool，不要一开始就设计多 Agent 网络

## 8. Guardrail：把安全要求变成可执行检查

只把限制写进 `instructions` 不够。模型可能误判，因此危险边界要在 Python 代码中再次校验。

典型链路：

```text
用户输入
  -> Input Guardrail
  -> Agent 处理
  -> Tool 输入检查
  -> 工具执行
  -> Output Guardrail
  -> 返回结果
```

数据仓库 Agent 可以检查：

- 是否包含 `DROP`、`DELETE`、`UPDATE`、`INSERT` 等写操作
- 是否使用了允许的表和字段
- 是否包含分区过滤条件
- 是否有 `LIMIT`
- 是否请求导出敏感数据
- 是否需要人工审批

Guardrail 是业务安全检查，不等于数据库权限。生产系统仍应使用只读账号、最小权限、超时和审计日志。

## 9. 会话和上下文

`context` 是应用传入的依赖和运行状态，例如用户信息、权限、数据库客户端；它不一定会自动出现在模型提示词里。

跨轮次记忆通常有几种方式：

- 当前运行内的输入历史
- `SQLiteSession` 等本地会话
- Redis、MongoDB、SQLAlchemy 等外部存储
- OpenAI Conversations API 会话
- Responses API 的服务端状态或压缩策略

选择会话策略前先回答：

1. 是否需要跨进程恢复？
2. 是否需要多用户隔离？
3. 是否需要 TTL、加密或审计？
4. 历史应该由本地应用还是服务端管理？

## 10. Tracing：观察 Agent 的完整过程

Trace 记录一次工作流，Span 记录其中的一段操作。常见 Span 包括：

- Agent Span
- Model Generation Span
- Function Tool Span
- Guardrail Span
- Handoff Span
- 自定义 Span

Tracing 可以帮助回答：

- 模型为什么选择这个工具？
- 工具参数是什么？
- 哪一轮出现了错误？
- 哪个 Agent 发生了 Handoff？
- 每个步骤耗时和消耗如何？

日志和 Trace 可能包含用户输入、工具参数、模型输出和音频数据。生产环境要评估敏感数据采集范围，并在非 OpenAI API Key 或不需要追踪时关闭或替换追踪处理器。

## 11. 模型和第三方 Provider

项目默认面向 OpenAI Responses API，也支持 Chat Completions 和第三方适配方式。

第三方 OpenAI Compatible API 常见方式：

```python
from openai import AsyncOpenAI
from agents import Agent, OpenAIChatCompletionsModel, set_tracing_disabled

set_tracing_disabled(True)

client = AsyncOpenAI(
    api_key="从环境变量读取",
    base_url="https://your-provider.example/v1",
)

model = OpenAIChatCompletionsModel(
    model="your-model-name",
    openai_client=client,
)

agent = Agent(
    name="Assistant",
    instructions="Be concise.",
    model=model,
)
```

注意：不同兼容服务支持能力可能不同。至少要验证：

- Chat Completions 或 Responses API 是否真的支持
- 工具调用和多轮工具结果是否支持
- 流式输出是否支持
- 结构化输出是否支持
- 模型名称是否与服务端实际名称一致
- 是否需要自定义请求头

不要把真实 API Key 写入代码、笔记或 Git 仓库。使用环境变量或系统凭据，并将 `.env` 加入 `.gitignore`。

## 12. Sandbox、Voice 和 Realtime

这些是第二阶段能力，建议在基本 Tool、Handoff、Guardrail 之后再学习。

### Sandbox Agent

用于让 Agent 在隔离工作区中查看文件、运行命令、应用补丁和保持工作区状态。Windows 本地环境不能直接照搬 UnixLocalSandboxClient 示例，项目 README 建议使用 Docker 沙箱客户端或托管沙箱客户端。

### Voice Agent

`VoicePipeline` 将语音输入、语音转文本、Agent 工作流和文本转语音串起来，适合语音助手。

### Realtime Agent

`RealtimeAgent` 和 `RealtimeRunner` 面向低延迟语音、多模态和 WebSocket 场景。它与 Responses WebSocket、Realtime API 和普通文本 Agent 的运行方式不同。

## 13. 推荐源码阅读顺序

### 第一阶段：能运行

- [ ] `README.md`
- [ ] `examples/basic/hello_world.py`
- [ ] `examples/basic/tools.py`
- [ ] `src/agents/agent.py`
- [ ] `src/agents/run.py`

### 第二阶段：理解 Agent 能力

- [ ] `src/agents/tool.py`
- [ ] `src/agents/function_schema.py`
- [ ] `src/agents/result.py`
- [ ] `src/agents/items.py`
- [ ] `src/agents/handoffs/`
- [ ] `src/agents/guardrail.py`
- [ ] `src/agents/tool_guardrails.py`

### 第三阶段：理解运行时

- [ ] `src/agents/run_internal/run_loop.py`
- [ ] `src/agents/run_internal/tool_execution.py`
- [ ] `src/agents/run_internal/turn_resolution.py`
- [ ] `src/agents/run_internal/streaming.py`
- [ ] `src/agents/run_context.py`
- [ ] `src/agents/run_config.py`

### 第四阶段：工程化能力

- [ ] `src/agents/memory/`
- [ ] `src/agents/tracing/`
- [ ] `src/agents/models/`
- [ ] `src/agents/mcp/`
- [ ] `src/agents/sandbox/`
- [ ] `src/agents/voice/`
- [ ] `src/agents/realtime/`

## 14. 面向数仓 Agent 的练习路线

- [ ] 用一个 Agent 回答 Python 或 SQL 基础问题
- [ ] 写 `get_table_schema(table_name)` 工具，先用内存字典模拟
- [ ] 增加 `search_tables(keyword)` 和 `get_partitions(table_name)`
- [ ] 只展示 SQL，不直接执行
- [ ] 用 SQL 解析器检查危险语句和分区条件
- [ ] 增加人工 `approve / edit / reject` 流程
- [ ] 接入只读数据库账号，增加超时和行数限制
- [ ] 用 Pydantic 定义结构化结果
- [ ] 用 Trace 记录表选择、工具参数、SQL 和最终解释
- [ ] 最后再考虑元数据 Agent、SQL Agent 和数据质量 Agent 的 Handoff

## 15. 常见误区

- Agent 不会自动访问数据库，必须通过 Tool 暴露能力。
- `instructions` 不是安全边界，危险操作必须在代码和权限层校验。
- 一开始不需要多个 Agent，一个 Agent 加几个稳定工具更容易调试。
- 示例代码是理解机制的入口，生产代码仍需要鉴权、超时、重试、日志、脱敏、测试和评估。
- 使用第三方 API 时，模型、工具调用、结构化输出和追踪能力要逐项验证。

## 16. 项目资料入口

- [本地项目 README](file:///C:/Users/EDY/AI_project/openai-agents-python/README.md)
- [本地项目文档](file:///C:/Users/EDY/AI_project/openai-agents-python/docs/zh/index.md)
- [本地项目 `pyproject.toml`](file:///C:/Users/EDY/AI_project/openai-agents-python/pyproject.toml)
- [GitHub 仓库](https://github.com/openai/openai-agents-python)
- [官方在线文档](https://openai.github.io/openai-agents-python/)
- [[LangChain学习笔记/09-OpenAI Agents SDK for Python小白入门]]
- [[Python学习笔记/Python学习笔记]]

> 说明：项目源码和文档会随版本变化。阅读源码时以本地仓库的 `pyproject.toml`、`README.md`、示例和测试为准；运行时以当前安装版本的公开 API 为准。
