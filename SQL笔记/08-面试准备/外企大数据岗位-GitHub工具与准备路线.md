---
tags:
  - 大数据
  - 数据工程
  - 外企面试
  - GitHub
  - 学习路线
aliases:
  - 外企大数据岗位GitHub工具
---

# 外企大数据岗位：GitHub 工具与准备路线

## 一、面试核心能力

外企大数据或数据工程岗位通常重点考查：

```text
SQL + Python + Spark + 数据建模 + 数据管道 + 系统设计 + 英文表达
```

使用 GitHub 项目时，不要只收藏仓库。目标是做到：

1. 能运行项目
2. 能解释项目解决的问题
3. 能说明关键架构和技术选型
4. 能处理数据质量、性能和故障问题
5. 能用英文介绍项目

---

## 二、完整学习路线

### 1. Data Engineering Zoomcamp

- GitHub：[DataTalksClub/data-engineering-zoomcamp](https://github.com/DataTalksClub/data-engineering-zoomcamp)
- 定位：端到端数据工程课程
- 推荐级别：最高优先级

主要覆盖：

- Docker
- Terraform
- 数据仓库
- dbt
- Spark
- Kafka
- 批处理和流处理
- 完整数据工程项目

学习要求：跟随课程实际完成项目，不要只看视频。

### 2. Data Engineer Handbook

- GitHub：[DataExpert-io/data-engineer-handbook](https://github.com/DataExpert-io/data-engineer-handbook)
- 定位：数据工程学习资料库

主要覆盖：

- 数据工程学习路线
- SQL 与数据建模
- Spark
- 数据质量
- 数据工程面试资料
- 项目案例

建议作为 Zoomcamp 的补充资料，而不是同时展开两条主线。

---

## 三、大数据核心工具

不需要一开始通读这些项目的源码，但必须理解每个工具的定位、核心原理和适用场景。

### 1. Apache Spark

- GitHub：[apache/spark](https://github.com/apache/spark)
- 用途：分布式批处理、Spark SQL、机器学习、流处理

面试重点：

- Driver、Executor、Job、Stage、Task
- Transformation 和 Action
- 宽依赖与窄依赖
- Shuffle 为什么昂贵
- 分区数量如何设置
- Broadcast Join 的适用场景
- 数据倾斜如何发现和解决
- 缓存什么时候有用

### 2. Apache Flink

- GitHub：[apache/flink](https://github.com/apache/flink)
- 用途：有状态实时流处理

面试重点：

- Event Time 和 Processing Time
- Watermark
- Window
- State
- Checkpoint
- Exactly-once
- 迟到数据处理

### 3. Apache Kafka

- GitHub：[apache/kafka](https://github.com/apache/kafka)
- 用途：消息队列和分布式事件流平台

面试重点：

- Topic、Partition、Broker、Replica
- Producer 和 Consumer
- Consumer Group
- Offset
- 消息有序性
- At-most-once、At-least-once、Exactly-once
- 重复消费和数据丢失如何处理
- 如何保证消费端幂等

### 4. Apache Airflow

- GitHub：[apache/airflow](https://github.com/apache/airflow)
- 用途：数据任务调度和工作流编排

面试重点：

- DAG 和 Task
- 依赖关系
- 重试和失败告警
- 补数与回溯
- 幂等性
- 调度时间和业务时间的区别

### 5. Apache Iceberg

- GitHub：[apache/iceberg](https://github.com/apache/iceberg)
- 用途：数据湖表格式

面试重点：

- Schema Evolution
- Partition Evolution
- Snapshot
- Time Travel
- ACID
- 小文件问题
- Iceberg、Hudi、Delta Lake 的区别

### 6. Trino

- GitHub：[trinodb/trino](https://github.com/trinodb/trino)
- 用途：跨数据源的分布式 SQL 查询引擎

面试重点：

- MPP 架构
- Coordinator 和 Worker
- 数据下推
- 跨源查询
- Trino 和 Spark SQL 的差异

### 7. dbt Core

- GitHub：[dbt-labs/dbt-core](https://github.com/dbt-labs/dbt-core)
- 用途：基于 SQL 的数据转换、数据建模和依赖管理

面试重点：

- Model、Source、Test、Snapshot
- `ref()` 依赖关系
- 增量模型
- 数据血缘
- dbt 如何进入数据仓库开发流程

---

## 四、SQL 与本地分析工具

### 1. SQLFluff

- GitHub：[sqlfluff/sqlfluff](https://github.com/sqlfluff/sqlfluff)
- 用途：检查和自动格式化 SQL

价值：

- 统一团队 SQL 风格
- 在提交代码前发现部分语法和规范问题
- 可以接入 GitHub Actions
- 让个人项目更接近真实工程项目

### 2. DuckDB

- GitHub：[duckdb/duckdb](https://github.com/duckdb/duckdb)
- 用途：本地分析 CSV、JSON、Parquet 等文件

示例：

```sql
SELECT
    *
FROM read_parquet('data/*.parquet')
LIMIT 10;
```

适合练习：

- 数据探查
- 复杂 SQL
- 窗口函数
- Parquet 文件分析
- 无需搭建服务器的本地分析

---

## 五、数据质量工具

### Great Expectations

- GitHub：[great-expectations/great_expectations](https://github.com/great-expectations/great_expectations)
- 用途：定义并执行数据质量规则

典型规则：

```text
主键不能为空
业务主键不能重复
订单金额不能小于 0
月份必须在 1 到 12 之间
枚举值必须位于允许范围内
每日数据量不能异常下降
上下游记录数应基本一致
```

面试问题：

> 如何保证数据管道产生的数据是可靠的？

回答结构：

1. 在数据接入、转换和产出层分别设置检查
2. 检查完整性、唯一性、有效性、一致性和及时性
3. 失败时阻断任务或触发告警
4. 保存质量检查结果，观察长期趋势
5. 对关键指标设置上下游对账

---

## 六、系统设计资料

### 推荐仓库

- [donnemartin/system-design-primer](https://github.com/donnemartin/system-design-primer)
- [ByteByteGoHq/system-design-101](https://github.com/ByteByteGoHq/system-design-101)
- [binhnguyennus/awesome-scalability](https://github.com/binhnguyennus/awesome-scalability)

### 必须掌握的主题

- 分区与分片
- 一致性与可用性
- 消息队列
- 缓存
- 幂等性
- At-least-once 和 Exactly-once
- 批处理与流处理
- 数据延迟
- 补数与数据回溯
- 数据倾斜
- 容错、重试和降级
- 水平扩展与垂直扩展

系统设计回答顺序：

```text
澄清需求
  → 估算数据规模和 SLA
  → 画出整体数据链路
  → 选择存储与计算工具
  → 说明数据模型
  → 处理可靠性和数据质量
  → 分析性能瓶颈
  → 说明监控、告警和成本
```

---

## 七、面试问题资料库

### Data Engineering Cookbook

- GitHub：[andkret/Cookbook](https://github.com/andkret/Cookbook)
- 用途：数据工程知识点、问题清单和学习资源

注意：部分内容可能较早。可以使用它发现问题，但具体答案应回到最新版官方文档核实。

### Awesome Big Data

- GitHub：[0xnr/awesome-bigdata](https://github.com/0xnr/awesome-bigdata)
- 用途：按领域查找大数据工具

它适合用来建立技术地图，不适合从头到尾全部学习。

---

## 八、作品集项目建议

建议在 GitHub 创建一个带英文 README 的端到端数据工程项目。

### 参考架构

```text
数据源或 API
    ↓
Python 数据采集
    ↓
Kafka 消息传输
    ↓
Spark 或 Flink 数据处理
    ↓
PostgreSQL 或 Iceberg 数据存储
    ↓
dbt 数据建模
    ↓
Great Expectations 数据质量检查
    ↓
Airflow 调度
    ↓
Metabase 或 Grafana 数据展示
```

### 项目至少包含

- [ ] 英文 README
- [ ] 系统架构图
- [ ] Docker Compose
- [ ] 原始数据说明
- [ ] 建表 DDL
- [ ] 数据探查 SQL
- [ ] ODS、DWD、DWS 分层设计
- [ ] 全量和增量处理方案
- [ ] 去重及幂等方案
- [ ] 数据质量规则
- [ ] 自动化测试
- [ ] 任务失败与重试方案
- [ ] 性能问题及优化记录
- [ ] 启动和运行命令
- [ ] 示例结果或截图

### README 应回答的问题

1. What problem does this project solve?
2. What is the system architecture?
3. Why were these technologies selected?
4. How is incremental data processed?
5. How are duplicates and late-arriving data handled?
6. How is data quality validated?
7. What performance problems occurred?
8. What would be improved for production use?

---

## 九、推荐学习顺序

### 阶段 1：SQL 和数据探查

- [ ] 使用 PostgreSQL 练习复杂 SQL
- [ ] 使用 DuckDB 分析 CSV 和 Parquet
- [ ] 掌握 Join、聚合、CTE 和窗口函数
- [ ] 掌握空值、重复、枚举和异常金额探查
- [ ] 使用 SQLFluff 规范 SQL

### 阶段 2：Spark

- [ ] 理解执行模型
- [ ] 掌握 DataFrame 和 Spark SQL
- [ ] 理解分区与 Shuffle
- [ ] 掌握 Join 优化
- [ ] 能分析数据倾斜

### 阶段 3：Kafka 和实时处理

- [ ] 理解 Topic、Partition 和 Consumer Group
- [ ] 理解 Offset 和消费语义
- [ ] 实现幂等消费
- [ ] 使用 Flink 或 Spark Structured Streaming 处理事件

### 阶段 4：建模和数据质量

- [ ] 使用 dbt 建立分层模型
- [ ] 编写增量模型
- [ ] 编写唯一性、非空和引用完整性测试
- [ ] 使用 Great Expectations 设置质量规则

### 阶段 5：系统设计

- [ ] 每周完成一个系统设计题
- [ ] 使用英文画图和说明数据流
- [ ] 讨论可靠性、延迟、扩展性和成本
- [ ] 能比较两个候选工具的取舍

### 阶段 6：英文项目表达

- [ ] 准备 2 分钟项目介绍
- [ ] 准备 5 分钟详细项目介绍
- [ ] 使用 STAR 结构准备故障与优化案例
- [ ] 能解释架构图中的每个组件
- [ ] 能说明项目的限制和改进方向

---

## 十、工具选型问题模板

学习任何工具时，都用下面的问题检查自己：

```text
1. 它解决什么问题？
2. 它位于数据链路的哪个位置？
3. 核心工作原理是什么？
4. 为什么选择它，而不是另一个工具？
5. 它的性能瓶颈在哪里？
6. 失败后如何恢复？
7. 如何监控它？
8. 数据正确性如何保证？
9. 它适合什么场景？
10. 它不适合什么场景？
```

## 十一、最终目标

不要把 GitHub 仓库数量作为学习成果。真正的目标是能对一个项目用英文清楚说明：

> What was the problem, why was the architecture designed this way, what failures occurred, how was data correctness validated, and what was the final impact?

中文理解：

> 问题是什么、架构为什么这样设计、遇到了什么故障、如何验证数据正确、最终产生了什么结果。
