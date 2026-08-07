---
created: 2026-07-14
tags:
  - LangChain
  - LangGraph
  - DeepAgents
  - 小白入门
  - Agent
---

# LangChain、LangGraph、Deep Agents 小白入门

> 这篇笔记面向完全小白。目标不是一上来写复杂代码，而是先搞清楚：这三个东西分别是什么、解决什么问题、什么时候用、怎么学习。

官方文档：

- [LangChain overview](https://docs.langchain.com/oss/python/langchain/overview)
- [LangGraph overview](https://docs.langchain.com/oss/python/langgraph/overview)
- [Deep Agents overview](https://docs.langchain.com/oss/python/deepagents/overview)

## 一句话理解

| 名称          | 一句话理解                        | 适合场景                      |
| ----------- | ---------------------------- | ------------------------- |
| LangChain   | 快速开发 LLM 应用和 Agent 的上层框架     | 普通聊天助手、RAG、工具调用、简单 Agent  |
| LangGraph   | 构建可控、有状态、多步骤 Agent 流程的底层编排框架 | 有分支、循环、人工确认、状态持久化的复杂流程    |
| Deep Agents | 面向复杂任务的 Agent 模板/增强套件        | 需要规划、文件系统、子智能体、长期上下文的复杂任务 |

可以这样类比：

```text
LangChain  = 快速搭一个 AI 应用
LangGraph  = 把 AI 应用做成可控流程图
Deep Agents = 在 LangGraph/LangChain 基础上，加上更强的任务执行能力
```

## 一、为什么需要这些框架

直接调用大模型 API，只能做到：

```text
输入一句话 -> 模型回复一句话
```

但真实应用往往需要：

- 查数据库
- 调用 API
- 读取文档
- 检索知识库
- 生成 SQL
- 等用户确认
- 多步骤执行
- 出错后重试
- 记录中间状态

这时就不能只靠一次模型调用，而要把模型变成一个“会使用工具、会走流程、能完成任务”的智能体。

## 二、基础概念

### 1. LLM / Chat Model

大模型是“大脑”，比如 GPT、Claude、Gemini、DeepSeek、通义等。

在 LangChain 里，模型通常被封装成 Chat Model。它接收的是消息列表：

```text
system: 你是一个数据分析助手
user: 帮我分析这个表
assistant: 好的
```

### 2. Prompt

Prompt 是给模型的任务说明。

小白常犯的错：

```text
把所有规则都写成一大段自然语言，然后期待模型永远遵守
```

更好的方式：

- system message 写角色、边界、安全规则
- user message 写具体任务
- 工具层做真正的权限控制

### 3. Tool

Tool 是模型可以调用的外部能力。

例如：

- 查询 MySQL
- 查询 MaxCompute
- 读取 Obsidian
- 调用飞书 API
- 执行 SQL 校验

工具让模型从“会说”变成“会做”。

### 4. Agent

Agent 是能自己决定下一步动作的智能体。

普通模型：

```text
你问 -> 它答
```

Agent：

```text
你给目标
  -> 它判断需要哪些信息
  -> 调用工具
  -> 看工具结果
  -> 决定下一步
  -> 最后给你结果
```

### 5. State

State 是流程里的“当前状态”。

比如一个数据问答 Agent 的 State 可能包括：

- 用户问题
- 已识别的数据源
- 已读取的表结构
- 生成的 SQL
- SQL 校验结果
- 查询结果
- 最终分析结论

LangGraph 特别重视 State。

## 三、LangChain 是什么

LangChain 是开发 LLM 应用的高层框架。它帮你快速把这些东西接起来：

```text
模型 + Prompt + 工具 + 检索 + Agent + 输出
```

### 适合用 LangChain 的场景

- 简单聊天机器人
- RAG 知识库问答
- 让模型调用几个工具
- 生成结构化输出
- 快速做 AI 应用 demo

### LangChain 最小代码骨架

```python
from langchain.agents import create_agent


def get_weather(city: str) -> str:
    """Get weather for a city."""
    return f"{city} is sunny."


agent = create_agent(
    model="openai:gpt-4o-mini",
    tools=[get_weather],
    system_prompt="You are a helpful assistant.",
)

result = agent.invoke(
    {"messages": [{"role": "user", "content": "北京天气怎么样？"}]}
)
```

你可以先把 LangChain 理解成：

> 让我更方便地把大模型和工具接起来。

## 四、LangGraph 是什么

LangGraph 是用“图”来编排智能体流程的框架。

图里面有：

| 概念 | 含义 |
|---|---|
| State | 当前流程状态 |
| Node | 一个执行步骤 |
| Edge | 步骤之间的连接 |
| Conditional Edge | 根据条件选择下一步 |
| Checkpointer | 保存中间状态，方便恢复 |
| Interrupt | 中断流程，让人确认 |

### 为什么需要 LangGraph

普通 Agent 很灵活，但也可能不可控：

- 不知道下一步会调用什么工具
- 可能循环调用
- 出错后不好恢复
- 很难插入人工审核

LangGraph 让流程变成：

```text
开始
  -> 理解问题
  -> 读取表结构
  -> 生成 SQL
  -> 校验 SQL
  -> 人工确认
  -> 执行 SQL
  -> 分析结果
  -> 结束
```

这个流程更像数据开发里的任务流。

### LangGraph 最小概念骨架

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END


class State(TypedDict):
    question: str
    answer: str


def answer_question(state: State) -> State:
    return {
        "question": state["question"],
        "answer": f"你问的是：{state['question']}",
    }


graph = StateGraph(State)
graph.add_node("answer_question", answer_question)
graph.add_edge(START, "answer_question")
graph.add_edge("answer_question", END)

app = graph.compile()
result = app.invoke({"question": "LangGraph 是什么？"})
```

你可以先把 LangGraph 理解成：

> 让我把智能体做成可控、可恢复、可插入人工确认的流程。

## 五、Deep Agents 是什么

Deep Agents 是面向复杂任务的 Agent 能力组合。它不是一个全新的大模型，而是在 LangChain/LangGraph 思路上封装出更强的任务执行能力。

官方文档强调它适合“更深入、更长时间、更复杂”的任务。

它通常会包含这些能力：

- 任务规划
- 待办事项管理
- 文件系统
- 子智能体
- 长期上下文
- 工具调用
- 人工确认

### Deep Agents 适合什么

- 数据分析助手
- 代码开发助手
- 研究型任务
- 多步骤业务流程
- 本地智能体
- 需要读写文件、拆任务、调用工具的场景

比如我们做的本地数据问答智能体：

```text
用户问数据问题
  -> 智能体判断要查 MySQL 还是 MaxCompute
  -> 读取表结构
  -> 生成 SQL
  -> SQL 安全校验
  -> 人工确认
  -> 执行查询
  -> 输出分析
```

这就很适合 Deep Agents。

### Deep Agents 最小代码骨架

```python
from deepagents import create_deep_agent


def list_tables(source: str) -> str:
    """List available tables from a data source."""
    return "table_a, table_b"


agent = create_deep_agent(
    model="openai:gpt-4o-mini",
    tools=[list_tables],
    system_prompt="你是一个本地数据分析智能体。",
)

result = agent.invoke(
    {"messages": [{"role": "user", "content": "列出可用数据表"}]}
)
```

你可以先把 Deep Agents 理解成：

> 帮我更快做出一个能长期执行复杂任务的智能体。

## 六、三者关系

```mermaid
flowchart TD
    A["大模型 API"] --> B["LangChain"]
    B --> C["Agent / Tools / RAG"]
    C --> D["LangGraph"]
    D --> E["有状态流程、分支、循环、人工确认"]
    D --> F["Deep Agents"]
    F --> G["规划、文件系统、子智能体、长期任务"]
```

更准确地说：

- LangChain 偏“快速搭应用”
- LangGraph 偏“控制复杂流程”
- Deep Agents 偏“复杂任务执行模板”

## 七、什么时候用哪个

| 需求 | 推荐 |
|---|---|
| 只想让模型回答问题 | 直接模型 API 或 LangChain |
| 做一个知识库问答 | LangChain + Retriever |
| 让模型调用几个工具 | LangChain Agent |
| 流程有多步骤和人工确认 | LangGraph |
| 流程要分支、循环、恢复 | LangGraph |
| 做本地复杂智能体 | Deep Agents |
| 做研究、代码、数据分析助手 | Deep Agents |

## 八、学习路线

### 第 1 阶段：先懂大模型应用

要掌握：

- Chat Model
- Message
- Prompt
- Tool
- Agent

你要能回答：

```text
为什么模型需要工具？
Prompt 和 Tool 的边界是什么？
Agent 和普通聊天有什么区别？
```

### 第 2 阶段：学习 LangChain

重点：

- 如何调用模型
- 如何写工具
- 如何创建 agent
- 如何做结构化输出
- 如何接 RAG

练习：

```text
做一个天气/计算器/查表工具 agent
```

### 第 3 阶段：学习 LangGraph

重点：

- State
- Node
- Edge
- Conditional Edge
- Checkpointer
- Human-in-the-loop

练习：

```text
做一个“生成 SQL -> 人工确认 -> 执行”的流程
```

### 第 4 阶段：学习 Deep Agents

重点：

- create_deep_agent
- 工具设计
- 文件系统
- 子智能体
- interrupt_on
- 长任务规划

练习：

```text
做一个本地数据问答智能体
```

## 九、常见误区

### 误区 1：Agent 什么都能自动完成

不对。Agent 只是能调用工具和做决策，仍然需要：

- 清晰的工具
- 明确的权限
- 稳定的数据源
- 人工确认高风险操作

### 误区 2：Prompt 可以代替安全控制

不对。Prompt 只是软约束，真正的安全要放在代码里。

比如 SQL 智能体必须在工具层限制：

- 只允许 SELECT
- 禁止 DELETE / DROP / UPDATE
- 执行前人工确认

### 误区 3：LangChain、LangGraph、Deep Agents 是三套完全无关的东西

不对。它们是同一个生态里的不同层级。

```text
LangChain 更上层
LangGraph 更底层、更可控
Deep Agents 是复杂 Agent 的能力组合
```

### 误区 4：一开始就学最复杂的

不建议。学习顺序应该是：

```text
模型调用 -> 工具调用 -> Agent -> LangGraph -> Deep Agents
```

## 十、结合你当前项目怎么理解

你现在做的本地数据问答智能体，可以这样对应：

| 项目能力 | 对应概念 |
|---|---|
| 连接 MySQL / MaxCompute | Tool |
| 读取表结构 | Tool |
| 生成 SQL | Agent 推理 |
| 校验 SQL | Tool + 安全边界 |
| approve 后执行 | Human-in-the-loop |
| 输出分析结果 | Agent 最终回答 |
| 后续加入小红书模块 | 数据源扩展 |

这个项目非常适合用来学习：

- LangChain：工具调用和 Agent
- LangGraph：人工确认和状态流程
- Deep Agents：复杂数据任务执行

## 十一、你需要记住的 5 句话

1. LangChain 是让大模型应用更容易开发的框架。
2. Tool 是让模型从“会说”变成“会做”的关键。
3. Agent 是能根据目标决定下一步动作的模型应用。
4. LangGraph 是把 Agent 做成可控流程的框架。
5. Deep Agents 是面向复杂任务的增强型 Agent 方案。

## 十二、下一步练习

建议你按这个顺序练：

1. 让 Agent 调用一个简单工具。
2. 让 Agent 查询 MySQL 表结构。
3. 让 Agent 生成 SQL，但不执行。
4. 加入 SQL 安全检查。
5. 加入人工确认。
6. 加入 MaxCompute。
7. 加入小红书仿真数据模块。
8. 让 Agent 自动分析内容表现和 ROI。

