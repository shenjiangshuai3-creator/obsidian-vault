---
created: 2026-07-15
tags:
  - LangChain
  - DeepAgents
  - Python
  - 项目拆解
  - 小白入门
---

# 本地 Deep Agent 项目文件功能梳理

> 项目路径：`C:\Users\EDY\Documents\obs\deepagents-quickstart`

这篇笔记用于理解本地数据问答智能体项目里的 Python 文件、Markdown 文件和配置文件分别做什么。

## 一、项目整体是什么

这个项目是一个本地数据问答智能体：

```text
你输入数据问题
  -> Agent 判断要不要查数据源
  -> 调用 Python 工具
  -> 读取 MySQL / MaxCompute 表结构
  -> 生成 SQL
  -> 校验 SQL
  -> 执行前让你 approve / edit / reject
  -> 查询数据
  -> 输出中文分析
```

一句话：

> 这个项目不是模型直接查数据库，而是模型通过工具调用 Python 函数，Python 函数再安全地连接数据库或数仓。

## 二、根目录文件/文件夹功能

| 文件/文件夹 | 功能 | 小白理解 |
|---|---|---|
| `.venv/` | Python 虚拟环境 | 项目的独立 Python 工具箱 |
| `__pycache__/` | Python 自动缓存 | 可以忽略，Python 自动生成 |
| `data_qa_agent/` | 智能体核心模块 | 真正的工具、连接、提示词、安全检查都在这里 |
| `xhs_mock_module/` | 小红书仿真数据模块 | 用来造模拟数据，练习数据分析 |
| `.env` | 真实配置 | 放 API key、数据库账号密码，不要上传 |
| `.env.example` | 配置模板 | 告诉你 `.env` 应该填什么 |
| `.gitignore` | Git 忽略规则 | 防止 `.env`、`.venv` 这类文件被提交 |
| `app.py` | 项目启动入口 | 运行智能体的主开关 |
| `PYTHON脚本小白梳理.md` | 项目脚本说明文档 | 我们刚整理的本地 Markdown 说明 |
| `README.md` | 项目说明 | 安装、配置、运行方式 |
| `requirements.txt` | Python 依赖 | 需要安装哪些包 |

## 三、Python 文件功能

### 1. `app.py`

作用：启动本地数据问答智能体。

它负责：

- 读取 `.env`
- 创建大模型对象
- 创建 Deep Agent
- 注册工具
- 处理命令行问题
- 进入交互式问答
- SQL 执行前处理人工确认

重点函数：

| 函数 | 作用 |
|---|---|
| `build_agent()` | 创建 Deep Agent |
| `run_once(question)` | 单次提问 |
| `repl()` | 交互式聊天 |
| `_review_interrupt()` | 处理 approve / edit / reject |
| `_content_from_result()` | 从结果里取最后回答 |

小白理解：

```text
app.py 是总开关。
你运行 python app.py，真正执行的就是它。
```

### 2. `data_qa_agent/config.py`

作用：读取 `.env` 里的配置。

它负责：

- 读取 MySQL 配置
- 读取 MaxCompute 配置
- 读取 SQL 默认 limit
- 读取 SQL 最大 limit

小白理解：

```text
.env 里放账号密码。
config.py 把账号密码整理成 Python 能用的对象。
```

### 3. `data_qa_agent/prompts.py`

作用：保存 Agent 的系统提示词。

它告诉模型：

- 你是一个本地数据问答智能体
- 要先看数据源和表结构
- 要生成只读 SQL
- 要调用 `validate_sql`
- 真正执行 SQL 前要人工确认
- 输出格式怎么组织

小白理解：

```text
prompts.py 是模型的行为说明书。
```

### 4. `data_qa_agent/tools.py`

作用：定义模型可以调用的工具。

里面的工具：

| 工具 | 作用 |
|---|---|
| `list_data_sources` | 列出哪些数据源已配置 |
| `list_tables` | 列出 MySQL / MaxCompute 表 |
| `get_table_schema` | 查看表结构 |
| `validate_sql` | 校验 SQL 是否安全 |
| `execute_readonly_sql` | 执行只读 SQL |

小白理解：

```text
tools.py 是 Agent 的工具箱。
模型自己不会查数据库，但它可以调用这里的函数。
```

### 5. `data_qa_agent/connections.py`

作用：真正连接 MySQL 和 MaxCompute。

里面有：

- `MySQLClient`
- `MaxComputeClient`
- `get_client`

小白理解：

```text
tools.py 给模型一个按钮。
connections.py 负责按钮按下去以后真正干活。
```

例如：

```text
模型调用 list_tables
  -> tools.py 接到请求
  -> get_client("mysql")
  -> MySQLClient.list_tables()
  -> 真正连接 MySQL 查 information_schema
```

### 6. `data_qa_agent/sql_safety.py`

作用：执行 SQL 前做安全检查。

它会拦截：

- `DELETE`
- `DROP`
- `UPDATE`
- `INSERT`
- `ALTER`
- `TRUNCATE`
- `CREATE`
- `GRANT`
- `REVOKE`

小白理解：

```text
sql_safety.py 是 SQL 执行前的保安。
```

它不是数据库权限的替代品，但能减少模型误操作的风险。

### 7. `xhs_mock_module/scripts/generate_mock_data.py`

作用：生成小红书仿真 CSV 数据。

它不会连接小红书，也不会抓真实数据。

它生成：

- 商品数据
- 达人数据
- 笔记基础信息
- 笔记每日指标
- 账号每日指标
- 关键词趋势
- 达人合作
- 广告投放日报
- 订单数据

小白理解：

```text
generate_mock_data.py 是造数脚本。
```

## 四、Markdown 文件功能

### 1. `README.md`

项目使用说明。

通常看它可以知道：

- 怎么安装依赖
- 怎么配置 `.env`
- 怎么运行项目
- 项目能做什么

### 2. `PYTHON脚本小白梳理.md`

这是我们刚整理的项目阅读说明。

它适合用来快速理解：

- 每个 Python 文件的职责
- 推荐阅读顺序
- 一次用户提问是怎么跑的
- SQL 为什么要 approve

## 五、推荐阅读顺序

建议按这个顺序看：

```text
README.md
  -> PYTHON脚本小白梳理.md
  -> app.py
  -> data_qa_agent/tools.py
  -> data_qa_agent/connections.py
  -> data_qa_agent/sql_safety.py
  -> data_qa_agent/config.py
  -> data_qa_agent/prompts.py
  -> xhs_mock_module/scripts/generate_mock_data.py
```

## 六、一次问题是怎么运行的

假设你问：

```text
列出 mysql 中前 20 张表
```

运行链路：

```text
app.py 接收你的问题
  -> Deep Agent 读取 SYSTEM_PROMPT
  -> 模型判断需要调用 list_tables
  -> tools.py 的 list_tables 被执行
  -> list_tables 调用 connections.py 的 MySQLClient
  -> MySQLClient 连接 MySQL 读取表名
  -> 工具结果返回给模型
  -> 模型组织中文回答
  -> app.py 打印结果
```

## 七、执行 SQL 为什么要人工确认

因为 SQL 查询可能有风险：

- 可能扫大表
- 可能消耗数仓资源
- 可能查出敏感数据
- 可能因为模型生成错误 SQL 导致异常

所以项目里配置了：

```python
interrupt_on={
    "execute_readonly_sql": {
        "allowed_decisions": ["approve", "edit", "reject"]
    }
}
```

含义：

```text
只要 Agent 想执行 SQL，就先停下来问你。
```

你可以：

| 输入 | 含义 |
|---|---|
| `approve` | 同意执行 |
| `edit` | 修改参数后执行 |
| `reject` | 拒绝执行 |

## 八、最重要的一句话

```text
大模型负责理解问题和规划步骤，
Python 工具负责真实执行动作，
安全模块负责拦截危险操作，
人负责确认高风险动作。
```

