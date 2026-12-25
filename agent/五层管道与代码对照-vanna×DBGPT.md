# Text2SQL 五层管道归纳与代码对照（vanna × DB-GPT）

> 来源：2026-12-25 源码精读。五层管道是 vanna、DB-GPT、WrenAI、SqlBot 等所有开放路线产品的共同骨架；本文每层附真实代码摘录（含行号）。
> 核心结论：**骨架人人相同，差异在治理层的有无**。

---

## 一、五层管道总图

```text
① 连接层   数据库连接器（支持什么库）
② 知识层   DDL/文档/问答对的存储与召回材料（语义层的有无是分水岭）
③ 检索层   问题→嵌入→向量库 Top-K（决定 Prompt 里塞什么）
④ 生成层   Prompt 模板 + LLM → SQL（方言声明/输出约束在这里，权限/口径不在这里）
⑤ 执行层   SQL 执行器 → 结果格式化
```

---

## 二、逐层归纳与代码实证

### ① 连接层

**作用**：让框架连上任意数据库——连接器数量决定适用面。
**vanna**：`integrations\{sqlite,mysql,duckdb,...}` 30+ 种；你实验用 `connect_to_sqlite`。
**DB-GPT**：`packages/dbgpt-ext/src/dbgpt_ext/datasource/rdbms/conn_*.py`——**16 种库含 conn_maxcompute.py**（与你数仓同款，面试可提）。

### ② 知识层

**作用**：存训练语料（DDL/文档/问答对），语义层（MDL）在或不在这一层，是产品分水岭。
**vanna**：`core\storage` + `integrations\chromadb`（你用的旧版在 `legacy\chromadb`）。
**DB-GPT**：表结构从连接器动态读取，无独立向量知识库（轻量路线）。
**代码要点**：vanna 的 ChromaDB 持久化目录 `chroma_db`，训练一次反复使用。

### ③ 检索层 → ④ 生成层（vanna 的骨架级代码）

**vanna `legacy/base/base.py` L120-137** —— `generate_sql` 五步调用链，就是整个框架的脊柱：

```python
question_sql_list = self.get_similar_question_sql(question)   # ③ 召回相似问答对
ddl_list = self.get_related_ddl(question)                     # ③ 召回相关 DDL
doc_list = self.get_related_documentation(question)           # ③ 召回相关文档
prompt = self.get_sql_prompt(                                 # ④ 拼装
    initial_prompt, question, question_sql_list, ddl_list, doc_list)
llm_response = self.submit_prompt(prompt)                     # ④ 提交 LLM
```

**白话**：所谓 generate_sql，就是「查三本小抄 → 拼一张大抄 → 交大脑」。你在实验输出里看到的「检索 10 张 DDL、顺序每次不同」就发生在这五行。

### ④ 生成层（DB-GPT 的 Prompt 实证）⭐ 最有信息量

**DB-GPT `chat_dashboard/prompt.py` L18-46** 的模板三要素：

```python
Give the correct {dialect} analysis SQL              # ✅ 有方言声明（比 vanna 进步）
1.All queried values must have aliases...
please ... only return the json string               # ✅ 有 JSON 输出约束（结构化输出）
According to the following table structure definition:
{table_info}                                          # ← 只有表结构
```

**关键发现（修正认知）**：DB-GPT 的治理比 vanna 好一点——**有方言、有输出格式**；但通篇**没有**：
- 权限规则（谁能查什么）→ PII 裸奔在 DB-GPT 上同样成立
- 指标口径（「销售额」的定义）→ 口径漂移同样成立
- 校验与自修复循环 → 幻觉依然要到执行层才炸

**结论精确化**：开放框架的治理缺失不是「全都没有」，而是**缺最贵的两样：权限与口径**——因为它们是业务语义，框架做不了主。这就是语义层必须是独立层、且必须由数据开发维护的原因（你的 M1-M2 要补的就是这两样）。

### ⑤ 执行层

**作用**：执行 SQL、转格式、（有的）渲染图表。
**vanna**：`core\tool`（run_sql 工具化）+ `servers\flask`（Web API）。
**DB-GPT**：`chat_dashboard/data_loader.py` 执行取数 + Web 图表渲染。

### 彩蛋：vanna 2.0 的 `core\` 目录（归档前在补治理）

`evaluation`（评测）/ `audit`（审计）/ `recovery`（自恢复）/ `filter` / `observability`——已归档的框架死前都在补治理层。**行业共识：五层管道不够用，治理层必须有。**

---

## 三、对照总表

| 层 | vanna 代码锚点 | DB-GPT 代码锚点 | 治理现状 |
|---|---|---|---|
| ① 连接 | integrations\（30+） | dbgpt-ext datasource（16 种） | — |
| ② 知识 | core\storage + chromadb | 连接器动态读 | ❌ 无口径 |
| ③ 检索 | legacy\base get_related_* | 轻量（无向量召回） | 顺序不稳定 |
| ④ 生成 | core\system_prompt + llm | chat_dashboard\prompt.py | ⚠️ 有方言/格式，无权限/口径 |
| ⑤ 执行 | core\tool + servers\flask | data_loader.py | ❌ 无校验自修复 |
| **治理** | 归档前补 evaluation/audit/recovery | Agent 框架里部分具备 | **= 你要建的层** |

---

## 四、与你方案的映射（面试话术）

> 「五层管道所有产品都一样，我实测过 vanna、读过 DB-GPT 源码：它们的 Prompt 有方言声明、有输出约束，但**权限和口径这两个最贵的治理件谁都没做**——因为那是业务语义，框架做不了主。我的方案就是在 ④⑤ 之间加受控层：语义层锁口径（M1）、网关注入权限（M2）、2001 自修复循环（M2）。」

---

*实验证据链：失效案例集（docs/01-学习笔记/）× 本文代码实证 × NotebookLM 复习源卡 22-31/40-43*
