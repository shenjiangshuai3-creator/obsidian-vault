---
created: 2026-08-05
tags:
  - Agent
  - OpenAI
  - Python
  - SDK
  - 小白入门
status: active
---

# OpenAI Agents SDK for Python 小白入门

> 学习目标：理解 Agent、Tool、Runner、Guardrail 和 Handoff，并用它们做出一个可以查询数仓元数据的最小 Agent。

这篇笔记配合 [[08-利用GitHub学习Agent路线]] 使用。先掌握一条完整的调用链，再逐步接入 MaxCompute、MySQL 和 SQL 校验，不需要一开始就学习所有高级功能。

## 一、先用一句话理解 Agent

普通程序通常是：

```text
输入 -> 按固定代码执行 -> 输出
```

Agent 程序通常是：

```text
用户问题
  -> 模型理解任务
  -> 判断是否需要工具
  -> 调用工具并读取结果
  -> 必要时继续调用工具
  -> 组织最终回答
```

因此，Agent 不是“模型自动拥有所有能力”，而是：

```text
Agent = 模型 + 规则 + 工具 + 执行循环 + 安全限制
```

例如，模型本身不能直接知道你的 MySQL 表结构。你需要提供一个“查询表结构”的 Tool，Agent 才能在合适的时候调用它。

## 二、这个 SDK 解决什么问题

OpenAI Agents SDK for Python 是一个用 Python 构建 Agent 应用的工具包。它帮助我们处理这些重复工作：

- 定义 Agent 的角色、目标和行为规则。
- 把 Python 函数包装成模型可以调用的 Tool。
- 运行模型和工具之间的多轮调用过程。
- 把一个任务交给更适合的另一个 Agent，即 Handoff。
- 在输入、工具调用或输出附近增加 Guardrail。
- 记录一次运行过程，方便调试和观察。

它不会自动替你设计数据库权限、SQL 安全规则和业务口径。这些仍然需要由开发者明确实现。

## 三、最重要的 6 个概念

| 概念 | 小白理解 | 数仓分析 Agent 中的例子 |
|---|---|---|
| `Agent` | 一个有任务说明和能力清单的智能角色 | 数仓分析助手 |
| `Runner` | 负责启动并推进 Agent 运行的执行器 | 执行“提问 -> 工具 -> 回答” |
| `Tool` | Agent 可以调用的 Python 函数 | 查询表字段、查询分区 |
| `Guardrail` | 对输入或输出进行检查的安全规则 | 拒绝删除数据或越权查询 |
| `Handoff` | 把任务交给另一个专业 Agent | 把 SQL 优化交给 SQL 专家 |
| `Trace` | 一次运行过程的记录 | 查看调用了哪些工具、耗时和错误 |

学习顺序建议是：`Agent -> Runner -> Tool -> Guardrail -> Handoff -> Trace`。先不要从多 Agent 编排开始。

## 四、准备环境

### 1. 创建虚拟环境

```powershell
python -m venv .venv
\.venv\Scripts\Activate.ps1
```

### 2. 安装 SDK

```powershell
pip install openai-agents
```

### 3. 配置 API Key

PowerShell 临时设置：

```powershell
$env:OPENAI_API_KEY = "你的 API Key"
```

长期开发时建议使用 `.env`，并把 `.env` 加入 `.gitignore`。不要把真实 API Key 写进 Python 文件、截图或 GitHub 仓库。

## 五、运行第一个 Agent

新建 `hello_agent.py`：

```python
import asyncio

from agents import Agent, Runner


async def main() -> None:
    agent = Agent(
        name="Python 学习助手",
        instructions="你是一个面向 Python 初学者的助手。请用中文、短句和简单例子回答。",
    )

    result = await Runner.run(agent, "用一句话解释什么是 Python 函数。")
    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main())
```

运行：

```powershell
python hello_agent.py
```

### 代码逐段解释

- `Agent(...)`：定义一个 Agent。
- `name`：给 Agent 一个便于识别的名称。
- `instructions`：告诉 Agent 任务目标、回答风格和限制。
- `Runner.run(...)`：启动一次运行。它是异步调用，所以前面有 `await`。
- `result.final_output`：读取 Agent 最终生成的回答。
- `asyncio.run(main())`：启动 Python 的异步程序。

这一步只验证模型能正常运行，还没有使用 Tool。

## 六、让 Agent 调用一个 Tool

下面用一个内存字典模拟表结构。这样可以先学习 Agent 的调用流程，不需要马上连接真实数据库。

```python
import asyncio

from agents import Agent, Runner, function_tool


@function_tool
def get_table_schema(table_name: str) -> str:
    """返回示例表的字段信息。"""
    schemas = {
        "dws_order": "order_id: BIGINT, user_id: BIGINT, pay_amount: DECIMAL, dt: DATE",
        "dim_user": "user_id: BIGINT, user_name: STRING, register_date: DATE",
    }
    return schemas.get(table_name, f"没有找到表 {table_name} 的结构")


async def main() -> None:
    agent = Agent(
        name="数仓分析助手",
        instructions=(
            "你负责帮助用户了解表结构。需要字段信息时调用 get_table_schema。"
            "如果找不到表，要明确告诉用户，不要编造字段。"
        ),
        tools=[get_table_schema],
    )

    result = await Runner.run(agent, "请告诉我 dws_order 有哪些字段。")
    print(result.final_output)


if __name__ == "__main__":
    asyncio.run(main())
```

### Tool 调用过程

```text
用户：请告诉我 dws_order 有哪些字段
  -> 模型判断需要表结构
  -> SDK 调用 get_table_schema("dws_order")
  -> Python 函数返回字段信息
  -> 模型根据真实返回值组织回答
```

`@function_tool` 会读取函数名称、参数和文档字符串，帮助模型理解这个函数能做什么、需要什么参数。真正连接数据库时，函数内部才替换为 PyODPS、PyMySQL 或 SQLAlchemy 代码。

## 七、把示例改造成数仓 Agent

建议按照以下顺序增加能力：

### 第 1 步：元数据 Tool

- `get_table_schema(table_name)`：返回字段、类型、注释和粒度。
- `get_partitions(table_name)`：返回分区字段和最新分区。
- `search_tables(keyword)`：按业务关键词搜索相关表。

这一阶段只读元数据，不执行 SQL，风险最低。

### 第 2 步：SQL 生成

让 Agent 根据问题生成 SQL，但先只展示 SQL：

```text
用户问题
  -> 读取表结构和分区
  -> 选择表和字段
  -> 生成 SQL
  -> 说明统计口径
  -> 等待人工检查
```

必须让 Agent 说明使用了哪些表、关联键、过滤条件和时间范围。这样即使 SQL 有问题，也容易发现。

### 第 3 步：SQL 安全校验

把 SQL 执行拆成独立步骤：

```text
生成 SQL -> SQLGlot 解析 -> 安全规则检查 -> 人工确认 -> 执行
```

至少检查：

- 只允许 `SELECT`、`WITH` 和必要的 `EXPLAIN`。
- 拒绝 `DROP`、`DELETE`、`UPDATE`、`INSERT`、`ALTER` 等写操作。
- 限制查询超时、扫描范围、返回行数和 `LIMIT`。
- 对没有分区条件、笛卡尔积和全表扫描发出警告。
- 数据库账号使用只读权限和最小访问范围。

### 第 4 步：真实查询和结果解释

最后才接入 MaxCompute 或 MySQL。执行结果还需要经过 Agent 解释：

- 结果使用了什么统计口径。
- `COUNT(*)` 和 `COUNT(DISTINCT key)` 是否有差异。
- 关联是否造成重复放大。
- 空值、匹配率和异常值是否影响结论。
- 是否需要下一步数据探查。

## 八、Guardrail 为什么重要

只在 `instructions` 中写“不要执行危险 SQL”是不够的，因为安全边界不能只依赖模型是否听话。

Guardrail 的作用是把关键限制变成可检查的程序规则。例如：

```text
输入问题
  -> 检查是否要求删除、修改或导出敏感数据
  -> 如果违规，立即停止
  -> 如果通过，再交给 Agent 处理
```

实际项目中，SQLGlot 负责理解 SQL 结构，Guardrail 或普通 Python 校验函数负责执行安全策略。两者是互补关系，不要把 Guardrail 当成数据库权限的替代品。

## 九、Handoff 什么时候使用

当一个 Agent 需要处理太多不同类型的任务时，可以把任务分给专业 Agent：

```text
总控 Agent
  ├─ 元数据 Agent：查表结构和分区
  ├─ SQL Agent：生成和解释 SQL
  └─ 数据质量 Agent：检查空值、重复值和匹配率
```

初学阶段可以先只用一个 Agent 和几个 Tool。只有当提示词变得难以维护、任务边界确实不同，才引入 Handoff。

## 十、常见误区

### 误区 1：以为 Agent 会自动访问数据库

Agent 默认不知道你的数据库、文件和内部系统。必须把能力封装为 Tool，并在运行环境中配置连接。

### 误区 2：一开始就做多 Agent

多 Agent 会增加状态传递、调试和权限管理的复杂度。先完成一个 Agent 的“问题 -> Tool -> 回答”闭环。

### 误区 3：让模型直接执行任意 SQL

模型生成的 SQL 必须先解析、校验、限制，再执行。执行账号也要使用只读权限。

### 误区 4：只看最终答案，不记录过程

出现错误时，需要知道 Agent 是否选错了表、调用了错误 Tool、生成了错误 SQL，还是数据库本身报错。因此要保留运行记录和错误信息。

### 误区 5：把示例代码直接当生产代码

官方示例用于理解机制。生产版本还需要认证、权限、超时、重试、日志、脱敏、测试和评测。

## 十一、面向小白的练习顺序

- [ ] 运行不带 Tool 的 `hello_agent.py`。
- [ ] 增加一个返回固定文本的 Tool，观察 Tool 是否被调用。
- [ ] 把固定文本改成查询内存字典。
- [ ] 增加“表不存在时不能编造字段”的规则。
- [ ] 增加一个只允许 `SELECT` 的 SQL 校验函数。
- [ ] 先展示 SQL，加入人工 `approve / edit / reject` 流程。
- [ ] 把内存字典替换为 MySQL 或 MaxCompute 的只读元数据查询。
- [ ] 为 20 个真实业务问题建立评测集，检查表选择、SQL 正确性和结果解释。

每完成一项，都应该留下一个能运行的版本，而不是只阅读源码。

## 十二、排错清单

| 现象 | 优先检查 |
|---|---|
| 找不到 `agents` 模块 | 是否安装了 `openai-agents`，当前 Python 是否使用了正确虚拟环境 |
| 提示缺少 API Key | 是否设置 `OPENAI_API_KEY`，运行程序的终端是否能读取它 |
| Agent 没有调用 Tool | Tool 名称、函数参数、Agent instructions 和用户问题是否匹配 |
| Tool 返回错误 | 先单独运行 Python 函数，再检查数据库连接和参数 |
| SQL 结果不可信 | 检查表粒度、关联键、分区条件和去重逻辑 |
| 运行过程难以理解 | 保存输入、Tool 参数、Tool 返回值、最终答案和异常信息 |

## 十三、与当前项目的对应关系

| SDK 能力 | `warehouse-analysis-agent` 中的落点 |
|---|---|
| `Agent` | 数仓分析助手的角色和行为规则 |
| `Tool` | 表结构、分区、SQL 校验和只读查询函数 |
| `Runner` | 推进问题、工具调用和最终回答 |
| `Guardrail` | 拒绝危险 SQL、越权请求和敏感数据处理 |
| `Handoff` | 元数据、SQL 和数据质量等专业 Agent 之间的分工 |
| `Trace` | 记录调用链、耗时、错误和人工修改情况 |

最终闭环：

```text
自然语言问题
  -> 查询元数据
  -> 生成 SQL
  -> 校验安全性
  -> 人工确认
  -> 执行只读查询
  -> 解释结果
  -> 保存运行记录
```

## 十四、相关笔记和资料

- [[08-利用GitHub学习Agent路线]]
- [[05-LangChain LangGraph Deep Agents小白入门]]
- [[07-本地Deep Agent项目文件功能梳理]]
- [OpenAI Agents SDK for Python GitHub](https://github.com/openai/openai-agents-python)
- [OpenAI Agents SDK 官方文档](https://openai.github.io/openai-agents-python/)
- [OpenAI Agents SDK Quickstart](https://openai.github.io/openai-agents-python/quickstart/)

> SDK 的类名、参数和示例可能随版本变化。运行代码前，以仓库 README 和官方文档中与你安装版本对应的示例为准。

## 十五、下一步

- [ ] 在本地运行第一个不带 Tool 的 Agent。
- [ ] 将 `get_table_schema` 替换为真实的只读元数据查询。
- [ ] 为 SQL 生成和 SQL 校验分别保存测试样例。
- [ ] 将本笔记中的示例整合到 `warehouse-analysis-agent` 项目。
