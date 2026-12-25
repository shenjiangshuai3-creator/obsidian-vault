---
tags: [Text2SQL, DataAgent, 学习计划, NL2DSL]
created: 2026-12-21
start_date: 2026-12-22
---

# Text2SQL 四周实践计划（NL2DSL2SQL）

> 从 2026-12-22（周二）开始，每天 90 分钟学习块 + 20 分钟输出块。
> 理论依据见：[[Text2SQL为什么要经过DSL层-NL2DSL2SQL]]

## 总览

| 周 | 任务 | 产出 |
|---|---|---|
| 第1周 | 本地跑通 Vanna + Spider 的 SQLite 子库，故意制造三类事故（改口径问法/越权问法/编表名） | "开放路线失效案例集" |
| 第2周 | 读 WrenAI 的 MDL 设计 + Cube 文档，给 demo 的 3 张表写语义层定义 | 第一个 OSI/MDL 文件 |
| 第3周 | 实现 NL→DSL→SQL mini 版：LLM 结构化输出只产 DSL JSON，Pydantic 校验 + 时间翻译，Cube/自写编译器出 SQL | 面试可讲的完整 demo |
| 第4周 | BIRD 子集执行准确率评测 + 读语义层中介论文（arxiv 2606.31041），对照文章做差距分析 | 评测报告 + 读后感（发博客） |

## 第1周（12/22 - 12/28）：跑通 Vanna，制造失效案例

- [ ] 克隆 vanna-ai/vanna，本地装环境，接一个免费 LLM API
- [ ] 下载 Spider 数据集（yale-lily.github.io/spider），取 3-5 个 SQLite 子库
- [ ] 跑通"提问 → 生成 SQL → 执行 → 返回结果"全流程
- [ ] 事故①口径漂移：换 3 种问法问同一指标，对比生成的 SQL 差异
- [ ] 事故②权限裸奔：构造敏感字段问题，确认无任何权限拦截
- [ ] 事故③表名幻觉：问 schema 外的字段/表，记录报错与"碰巧跑通"的情况
- [ ] 输出：`case-study/开放路线失效案例集.md`

## 第2周（12/29 - 1/4）：读语义层设计，写第一个 MDL

- [ ] 读 WrenAI 的 MDL（Modeling Definition Language）设计文档
- [ ] 读 Cube 官方文档的 data model 与 row-level security 章节
- [ ] 对照文章 OSI 概念，列出字段映射表（MDL字段 ↔ 文章九字段）
- [ ] 给自己 demo 的 3 张表写语义层定义文件（指标表达式、维度、主键）
- [ ] 输出：`semantic-layer/我的第一个MDL.md` + 映射表

## 第3周（1/5 - 1/11）：实现 NL→DSL→SQL mini 版

- [ ] 用 Pydantic 定义 DSL 的 9 字段 schema（严格校验）
- [ ] LLM 结构化输出：prompt 只允许产 DSL JSON，禁止任何 SQL 关键字
- [ ] 网关三步：metrics[0] 查表定位 schema → 时间翻译（含相对日期/月末日历算）→ 校验补全
- [ ] 编译器：DSL + 语义层定义 → SQL（先自写简单版，再看能否接 Cube）
- [ ] 权限谓词注入：网关按用户无条件拼接 WHERE
- [ ] 输出：完整可运行的 demo 仓库（Git 推个人仓库）

## 第4周（1/12 - 1/18）：评测 + 论文对照

- [ ] 下载 BIRD 子集，对 mini 版跑执行准确率
- [ ] 读论文《A Semantic-Layer-Mediated Agent for NL2SQL》（arxiv 2606.31041）
- [ ] 对照文章/论文/自己的实现，列差距分析（缺什么：自修复循环？澄清多轮？）
- [ ] 拓展点实现（可选）：2001 错误回灌 LLM 的 self-repair 循环
- [ ] 输出：评测报告 + 读后感博客发布

## 每日节奏

- 60 分钟深度学习/编码 + 20 分钟输出记录 + 10 分钟离座活动
- 当日收尾：复习当日知识点（NotebookLM 闪卡）
- 周五为项目整合日，周六周日用 BIRD/Spider 数据继续或休整

## 仓库与资源

- Vanna：https://github.com/vanna-ai/vanna
- Spider：https://yale-lily.github.io/spider
- WrenAI：https://github.com/Canner/WrenAI
- Cube 文档：https://cube.dev/docs
- 论文：https://arxiv.org/html/2606.31041
- Survey：https://arxiv.org/pdf/2406.08426v8

## 资源探查结论（2026-12-21）

> ⚠️ **重要**：vanna-ai/vanna 已于 2026-03-29 归档（read-only），最终版本 v2.0.2（2026-02-02），23.8K⭐。
> **对第 1 周无影响**：代码冻结但可正常运行，教学用途（制造失效案例）反而合适——官方不再修复正好说明"开放路线"的现实状态。不能指望它有上游更新，遇到 bug 查社区 fork。

| 仓库 | 状态 | 对计划的作用 |
|---|---|---|
| [vanna-ai/vanna](https://github.com/vanna-ai/vanna)（23.8K⭐） | 已归档 | 第1周主战场：跑通 RAG 路线 demo，故意制造三类事故；Vanna 2.0 的 user-aware 权限/审计日志概念可对照第3周实现 |
| [Canner/WrenAI](https://github.com/Canner/WrenAI)（14.4K⭐，活跃，Apache-2.0） | 活跃 | 第2周主战场：MDL 语义层设计的活教材，仓库内含 wren-engine（MDL 定义+编译），GenBI for AI agents 定位与 OSI 思想同源 |
| [cube-js/cube](https://github.com/cube-js/cube)（~18K⭐） | 活跃 | 第2周对照读物：语义层+row-level security 文档章节，与 OSI 九字段做映射表 |
| [csunny/db-gpt](https://github.com/eosphoros-ai/DB-GPT)（19K⭐，MIT） | 活跃 | 选读：完整 Text2SQL 平台（含微调路线），看它的 pipeline 结构，不深跑 |
| [dataease/sqlbot](https://github.com/dataease/sqlbot)（6.3K⭐） | 活跃 | 选读：中文友好的轻量 NL2SQL 聊天，参考工程组织方式 |
| [yale-lily/spider](https://github.com/jklancer/spider) / BIRD | 数据集 | 第1周 Spider 子库；第4周 BIRD 子集评测 |
| [mnemiq](https://agentindex.app/en/tool/agenticfabriq-mnemiq/)（84⭐，活跃） | 小众 | 第4周灵感源：SQL 生成与执行分离 + 拒答给理由（确定性校验思想，与 DSL 网关同路） |

调整结论：计划主体不变——Vanna 归档不改变"跑通它并制造失效案例"的教学价值；第2周语义层学习以 WrenAI（MDL）+ Cube（语义层/RLS）为双主资料。

关联：[[Text2SQL为什么要经过DSL层-NL2DSL2SQL]]、[[ai智能体学习]]、[[数据智能体闪卡]]
