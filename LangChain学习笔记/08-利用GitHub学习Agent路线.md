---
created: 2026-08-05
tags:
  - Agent
  - GitHub
  - 学习路线
  - Python
  - 数仓
status: active
---

# 利用 GitHub 学习 Agent 路线

> 核心目标：利用已有的 SQL、MaxCompute 和 MySQL 经验，逐步做出一个可查询真实数仓、可校验 SQL、可解释结果的数仓分析 Agent。

## 一、最终要做出的项目

项目名称建议：`warehouse-analysis-agent`

完整执行流程：

```text
用户用自然语言提问
  -> Agent 获取相关表结构和分区
  -> 生成 SQL
  -> 校验 SQL 安全性
  -> 人工确认或自动放行只读查询
  -> 查询 MaxCompute / MySQL
  -> 解释结果并保留执行记录
```

这个项目与当前工作直接相关，比从通用聊天机器人开始更容易形成真正可用的能力。

## 二、技术学习主线

第一阶段先保持技术栈简单：

```text
Python
+ Agent 框架
+ PyODPS / PyMySQL / SQLAlchemy
+ SQLGlot
+ MCP
```

推荐关注的 GitHub 项目：

- [OpenAI Agents SDK for Python](https://github.com/openai/openai-agents-python)：理解 Agent、Tool、Guardrail 和运行过程。
- [Model Context Protocol Python SDK](https://github.com/modelcontextprotocol/python-sdk)：理解如何把数据库、文件等能力提供给 Agent。
- [LangGraph](https://github.com/langchain-ai/langgraph)：需要状态、分支、循环和人工审批时再深入。
- [SQLGlot](https://github.com/tobymao/sqlglot)：解析和校验 SQL，限制危险语句。
- [SQLAlchemy](https://github.com/sqlalchemy/sqlalchemy)：统一管理常见数据库连接。

不要同时深入多个 Agent 框架。先选一个框架完成项目，再比较其他框架。

## 三、GitHub 的正确使用方式

学习一个仓库时，按“看、跑、改、做、分享”推进：

1. **看**：阅读 README、examples、tests、issues 和 release notes。
2. **跑**：Clone 到本地，先跑通官方最小示例。
3. **改**：修改一个输入、工具或业务功能，观察调用过程。
4. **做**：把示例替换成自己的 MaxCompute/MySQL 场景。
5. **分享**：完善 README，记录架构、运行方式、问题和解决方案。

只 Star 或阅读源码通常很难形成能力。每个仓库至少要留下一个能运行的本地改造版本。

## 四、如何判断 GitHub 项目是否值得学习

- [ ] 最近半年仍有维护记录。
- [ ] README 能让新用户在半小时左右运行最小示例。
- [ ] 有 `examples/` 或清晰的快速入门代码。
- [ ] 有 `tests/`，核心行为可以验证。
- [ ] Issues 中能看到维护者处理真实问题。
- [ ] 有版本发布和变更说明。
- [ ] API Key 和数据库密码通过环境变量管理。
- [ ] 数据库工具支持只读、超时、返回行数限制。

Star 数量只能作为参考，不能代替以上检查。

## 五、GitHub 搜索方法

不要只搜索 `AI Agent`，优先搜索具体能力和代码结构：

```text
"create_engine" "tool" agent language:Python
"ODPS" agent language:Python
"read only" sql agent language:Python
"sqlglot" agent language:Python
path:examples database agent
path:tests tool calling
```

进入仓库后，重点搜索这些关键词：

```text
tool
function_call
run
execute
state
memory
guardrail
approval
trace
eval
```

它们通常对应 Agent 的工具调用、状态、安全、观测和评测逻辑。

## 六、数仓分析 Agent 的迭代路线

### 第 1 版：元数据查询

- [ ] 输入表名，返回字段、类型和注释。
- [ ] 查询 MaxCompute 分区及最新有数据分区。
- [ ] 查询 MySQL 数据库、表和字段信息。
- [ ] 密码只保存在 `.env`，仓库只提交 `.env.example`。

阶段成果：Agent 可以回答“这张表有哪些字段、粒度是什么、最新数据是哪天”。

### 第 2 版：SQL 生成

- [ ] 根据自然语言问题选择相关表。
- [ ] 根据真实字段生成 SQL。
- [ ] 生成 SQL 后先展示，不直接执行。
- [ ] 说明使用了哪些表、关联键和统计口径。

阶段成果：Agent 可以生成可读、可检查的 MaxCompute/MySQL SQL。

### 第 3 版：SQL 安全校验

- [ ] 只允许 `SELECT`、`WITH`、`EXPLAIN`。
- [ ] 拒绝 `DROP`、`DELETE`、`UPDATE`、`INSERT`、`ALTER`。
- [ ] 自动添加或限制 `LIMIT`。
- [ ] 增加查询超时和最大返回行数。
- [ ] 对全表扫描、笛卡尔积和无分区查询发出提示。

阶段成果：Agent 可以在受控范围内执行只读查询。

### 第 4 版：真实数据查询

- [ ] 接入 MaxCompute 项目 `taidou_local_life`。
- [ ] 接入 MySQL 数据库 `xd_manage`。
- [ ] 支持查询前人工 `approve / edit / reject`。
- [ ] 对数据库错误给出可理解的原因和修复建议。

阶段成果：完成“问题 -> SQL -> 审核 -> 执行 -> 结果”的闭环。

### 第 5 版：结果解释和数据探查

- [ ] 自动解释 `COUNT(*)` 与 `COUNT(DISTINCT key)` 的差异。
- [ ] 检查关联键空值、重复值和匹配率。
- [ ] 判断一对一、一对多和多对多关系。
- [ ] 对异常结果生成下一步探查 SQL。
- [ ] 输出统计口径、结论和风险，不只展示数据表格。

阶段成果：Agent 能辅助完成日常数仓数据探查。

### 第 6 版：评测和工程化

- [ ] 建立至少 20 个真实业务问题作为评测集。
- [ ] 检查表选择、字段选择、SQL 正确性和结果解释。
- [ ] 保存提示词、工具调用、SQL、耗时和错误信息。
- [ ] 统计任务成功率、人工修改率和平均执行步骤数。
- [ ] 为连接、安全校验和核心工具补充自动化测试。

阶段成果：项目从“能演示”提升到“可验证、可维护”。

## 七、推荐项目目录

```text
warehouse-analysis-agent/
├─ app.py
├─ agents/
│  └─ warehouse_agent.py
├─ tools/
│  ├─ maxcompute_tool.py
│  ├─ mysql_tool.py
│  └─ sql_validator.py
├─ prompts/
├─ evals/
├─ tests/
├─ .env.example
├─ .gitignore
└─ README.md
```

## 八、每周执行节奏

每周围绕一个可运行成果学习：

| 周次 | 学习重点 | GitHub 产出 |
|---|---|---|
| 第 1 周 | Python 工具函数、环境变量、数据库连接 | 元数据查询脚本 |
| 第 2 周 | Tool Calling 和 Agent 基础 | 可调用元数据工具的 Agent |
| 第 3 周 | SQL 生成、Prompt 和结构化输出 | SQL 生成器与示例问题 |
| 第 4 周 | SQLGlot、安全规则、人工审批 | SQL 安全校验模块 |
| 第 5 周 | MaxCompute/MySQL 真实查询与结果解释 | 数仓分析 Agent 第一版 |
| 第 6 周 | 测试、评测、日志和 README | 可展示的完整 GitHub 项目 |

每天可以保持一个简单循环：

```text
阅读 30 分钟
-> 运行 30 分钟
-> 修改 30 分钟
-> 记录 15 分钟
```

## 九、GitHub 项目 README 必须回答的问题

- 这个项目解决什么业务问题？
- Agent 能调用哪些工具？
- MaxCompute/MySQL 如何配置？
- SQL 执行前有哪些安全限制？
- 如何安装和运行？
- 有哪些示例问题和输出？
- 如何运行测试和评测？
- 当前有哪些已知问题？

## 十、安全原则

- 真实 `.env`、AccessKey、数据库密码永远不提交到 GitHub。
- 数据库账号优先使用只读权限和最小可访问范围。
- SQL 执行工具必须设置超时、LIMIT 和结果行数上限。
- 写入、删除、建表等操作默认禁止，确有需要时必须人工确认。
- 日志中不要记录密码、AccessKey 或完整连接字符串。

## 十一、相关笔记

- [[09-OpenAI Agents SDK for Python小白入门]]
- [[01-学习路线与核心内容]]
- [[03-Deep Agents人员数据质量项目实操]]
- [[05-LangChain LangGraph Deep Agents小白入门]]
- [[07-本地Deep Agent项目文件功能梳理]]
- [[AI解决方案工程师能力图谱与学习路线]]
- [[Agent使用指南-提示词优化总结]]

## 十二、当前第一步

- [ ] 在 GitHub 创建 `warehouse-analysis-agent` 仓库。
- [ ] 提交项目骨架、`.gitignore` 和 `.env.example`。
- [ ] 将现有 MaxCompute/MySQL 只读连接封装成两个工具。
- [ ] 实现“输入表名，返回字段和最新分区”的第一个可运行功能。
