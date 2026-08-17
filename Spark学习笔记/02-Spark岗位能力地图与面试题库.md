---
tags:
  - Spark
  - PySpark
  - 大数据
  - 数据工程
  - 外企面试
  - 面试题
aliases:
  - Spark面试题库
  - Spark岗位能力地图
---

# Spark岗位能力地图与面试题库

> 整理日期：2026-08-13

相关笔记：[[01-Spark版本演进与学习导图]]、[[外企大数据岗位-12周详细学习计划]]

## 一、资料来源与使用原则

### 官方与实战资料

1. [Apache Spark 官方仓库](https://github.com/apache/spark)：确认 Spark 当前组件、API 和源码入口。
2. [Apache Spark 官方文档](https://spark.apache.org/docs/latest/)：概念与配置的最终依据。
3. [Data Engineering Zoomcamp](https://github.com/DataTalksClub/data-engineering-zoomcamp)：Batch 模块覆盖 DataFrame、Spark SQL、GroupBy 和 Join。
4. [Data Engineer Handbook](https://github.com/DataExpert-io/data-engineer-handbook)：包含 Spark Fundamentals、Notebook、作业和 PySpark 单元测试。
5. [Spark Experiments](https://github.com/afaqueahmad7117/spark-experiments)：集中练习 Query Plan、DAG、内存、分区、缓存、数据倾斜、AQE 和动态分区裁剪。
6. [Data Engineering Interview Questions](https://github.com/OBenner/data-engineering-interview-questions/blob/master/content/spark.md)：Spark 问题数量很多，适合查漏补缺。
7. [Cracking the Data Engineering Interview](https://github.com/PacktPublishing/Cracking-Data-Engineering-Interview-Guide)：数据工程综合面试与项目准备。

### 筛选原则

GitHub 题库中有些内容已经过时，例如：

- SchemaRDD
- Mesos 细节
- 只围绕老式 DStream 的问题
- 机械背诵 Spark 比 MapReduce 快多少倍

这些内容只需要知道历史背景。现代数据工程岗位应重点准备：

```text
PySpark DataFrame / Spark SQL
  → 执行模型
  → Shuffle 与 Join
  → 分区与文件布局
  → 数据倾斜
  → 内存与资源
  → AQE 与执行计划
  → 数据质量、测试和生产排错
```

## 二、岗位能力优先级

### P0：必须掌握

| 能力                | 面试必须达到的程度                                     |
| ----------------- | --------------------------------------------- |
| PySpark DataFrame | 能完成读取、清洗、Join、聚合、窗口计算和写出                      |
| Spark SQL         | 能写复杂 SQL，并能与 DataFrame API 相互转换               |
| 执行架构              | 能解释 Driver、Executor、Job、Stage、Task            |
| Lazy Evaluation   | 能解释为什么 Transformation 不立即执行                   |
| Shuffle           | 能判断哪些操作触发 Shuffle，以及如何减少 Shuffle              |
| Partition         | 能区分输入分区、Shuffle 分区和输出文件数量                     |
| Join              | 能解释 Broadcast Hash Join、Sort Merge Join 和选择依据 |
| 数据倾斜              | 能通过 Spark UI 发现，并给出针对性解决办法                    |
| 执行计划              | 会使用 `explain()`，能识别 Exchange、Sort、Broadcast   |
| 存储格式              | 理解 Parquet 的列式存储、压缩和谓词下推                      |
| 生产排错              | 能分析慢任务、OOM、长尾 Task 和小文件问题                     |

### P1：中高级岗位高频

| 能力 | 需要掌握的内容 |
|---|---|
| AQE | 合并 Shuffle 分区、倾斜 Join、动态切换 Join 策略 |
| Structured Streaming | Checkpoint、Watermark、状态、输出模式和 Exactly-once 边界 |
| Kafka 集成 | Offset、消费语义、幂等写入和反压 |
| 数据湖 | Delta Lake、Iceberg 或 Hudi 的至少一种 |
| 云平台 | AWS、Azure 或 GCP 至少一种存储和计算体系 |
| 调度编排 | Airflow、Databricks Workflows 或类似工具 |
| 测试 | PySpark 单元测试、输入输出对账和数据质量检查 |
| 监控 | Spark UI、Event Log、指标、日志和告警 |

### P2：按岗位准备

- RDD 深层 API
- Scala 类型系统和 Dataset
- MLlib
- GraphX
- Spark 源码细节
- Kubernetes 或 YARN 深度运维

对于以 Python、SQL、数据仓库为主的数据工程岗位，P2 不应抢占 P0 的学习时间。

## 三、面试回答通用结构

回答 Spark 问题时使用以下五步：

```text
1. 定义：它是什么
2. 触发：什么时候发生
3. 代价：为什么影响性能或正确性
4. 处理：有哪些解决办法
5. 验证：如何通过 explain、Spark UI 或指标证明
```

例如回答数据倾斜：

> 数据倾斜是少数分区的数据量显著高于其他分区，导致少数 Task 成为长尾。它常发生在 Join 或 GroupBy 的热门 Key 上。我会先在 Spark UI 比较各 Task 的输入量、Shuffle Read 和运行时间，再根据原因选择过滤异常 Key、预聚合、Broadcast Join、加盐或启用 AQE，最后对比优化前后的最大 Task 时长和整体运行时间。

---

## 四、基础原理面试题

### 1. Spark 是什么？适合什么场景？

回答要点：

- 大规模数据处理的统一计算引擎
- 支持批处理、SQL、流处理、机器学习和图计算
- 常用于 ETL、数仓计算、日志分析和流式聚合
- Spark 是计算引擎，不是永久存储系统

英文关键词：`distributed processing`、`unified analytics engine`、`in-memory computation`。

### 2. Driver 和 Executor 分别做什么？

回答要点：

- Driver 创建 SparkSession、生成执行计划、申请资源、调度 Task
- Executor 在 Worker 节点执行 Task，缓存数据并向 Driver 汇报状态
- Driver 失败通常导致应用失败；Executor 失败时任务通常可以重试

### 3. Job、Stage、Task 的关系是什么？

```text
一个 Action 通常触发一个 Job
Job 遇到 Shuffle 边界被拆成多个 Stage
每个 Stage 按 Partition 生成多个 Task
一个 Task 通常处理一个 Partition
```

### 4. Transformation 和 Action 有什么区别？

- Transformation 定义转换，例如 `filter`、`select`、`groupBy`
- Action 触发执行，例如 `count`、`collect`、`write`
- Transformation 通常采用惰性求值

### 5. 为什么 Spark 使用 Lazy Evaluation？

回答要点：

- 先收集完整的逻辑计划
- 给 Catalyst 提供整体优化空间
- 避免不必要的中间结果
- 在 Action 到来时统一生成物理执行计划

### 6. RDD、DataFrame、Dataset 有什么区别？

- RDD：低层分布式对象集合，没有结构化 Schema
- DataFrame：有 Schema 的分布式表，能被 Catalyst 优化
- Dataset：DataFrame 优化能力加编译期类型检查，主要用于 Scala/Java
- PySpark 项目优先使用 DataFrame 和 Spark SQL

### 7. 什么是 RDD Lineage？

- Lineage 记录 RDD 如何由上游转换得到
- 分区丢失时可以根据血缘重新计算
- 血缘过长时可以考虑 Checkpoint 截断

### 8. Spark 为什么比传统 MapReduce 更适合迭代计算？

- 可以缓存中间数据
- 支持 DAG，不必把每一步都落盘
- API 和执行引擎更适合复杂计算图
- 不能机械回答“永远快若干倍”，性能取决于工作负载和配置

---

## 五、DataFrame与Spark SQL面试题

### 9. 为什么 DataFrame 通常比 Python RDD 更快？

- DataFrame 有 Schema 和表达式树
- Catalyst 可以进行列裁剪、谓词下推和 Join 优化
- Tungsten 优化内存与代码生成
- Python RDD 经常需要 JVM 与 Python 进程之间序列化

### 10. Catalyst 优化器做什么？

回答链路：

```text
未解析逻辑计划
  → 解析后的逻辑计划
  → 优化逻辑计划
  → 候选物理计划
  → 选定物理计划
  → 执行
```

典型优化：列裁剪、谓词下推、常量折叠和 Join 策略选择。

### 11. 什么是谓词下推和列裁剪？

- 谓词下推：尽可能让数据源提前执行过滤
- 列裁剪：只读取查询真正需要的列
- 目标都是减少 I/O 和后续计算量

### 12. 普通 Python UDF 为什么慢？

- JVM 与 Python 进程存在序列化和通信开销
- Catalyst 很难理解 UDF 内部逻辑
- 通常无法进行表达式级优化

优先级：

```text
Spark 内置函数 > SQL 表达式 > Pandas UDF > 普通 Python UDF
```

### 13. `collect()` 有什么风险？

- 将所有结果拉到 Driver
- 数据量大时可能导致 Driver OOM
- 生产代码应使用聚合、过滤、`limit()` 或写入外部存储

### 14. 如何处理脏 JSON 或 CSV？

- 明确定义 Schema，避免完全依赖自动推断
- 使用 permissive、dropMalformed 或 failFast 等模式
- 保存 corrupt record 供追踪
- 对字段类型、非空、范围和枚举执行质量检查

### 15. 窗口函数和 `groupBy` 有什么区别？

- `groupBy` 将多行聚合成更少的行
- 窗口函数通常保留原始行数，并在分区内计算排名、累计和或前后值
- 两者都可能引发 Shuffle

---

## 六、Shuffle、分区与Join高频题

### 16. 什么是 Shuffle？

Shuffle 是数据为了满足新的分区规则，在 Executor 之间重新分发的过程。

主要成本：

- 网络传输
- 磁盘读写
- 序列化与反序列化
- 排序
- 内存压力

### 17. 哪些操作通常触发 Shuffle？

- `groupBy`、`groupByKey`
- `reduceByKey`
- 大表 Join
- `distinct`
- `repartition`
- 全局排序
- 某些窗口函数

### 18. 如何减少 Shuffle？

- 尽早过滤和裁剪列
- 使用 Broadcast Join
- 聚合前预处理或局部聚合
- 避免不必要的 `repartition`
- 复用合理分区
- 避免使用 `groupByKey` 处理可以预聚合的场景

### 19. `repartition()` 和 `coalesce()` 有什么区别？

- `repartition()` 通常发生完整 Shuffle，可增加或减少分区，数据更均匀
- `coalesce()` 通常用于减少分区，尽量避免完整 Shuffle
- 分区是否均匀比“是否 Shuffle”更重要，不能只为省 Shuffle 盲用 `coalesce()`

### 20. `spark.sql.shuffle.partitions` 控制什么？

- 控制 SQL/DataFrame Shuffle 后默认分区数
- 太多会产生大量小 Task 和小文件
- 太少会使单个 Task 数据过大，增加长尾和 OOM 风险
- 应结合数据量、Task 时长和 AQE 调整

### 21. Broadcast Join 是什么？

- 将小表复制到各 Executor
- 大表无需按 Join Key 进行完整 Shuffle
- 适合一大一小的 Join
- 小表过大时可能导致 Executor 内存压力或广播超时

### 22. Sort Merge Join 如何工作？

```text
两侧按 Join Key Shuffle
  → 每个分区内部排序
  → 合并两个已排序的数据流
```

适用于两个较大数据集的等值 Join，但 Shuffle 和排序成本较高。

### 23. 如何选择 Join 策略？

回答顺序：

1. 先判断 Join 类型和数据规模
2. 小表能否广播
3. 两侧是否已经合理分区或排序
4. Key 是否倾斜
5. 统计信息是否准确
6. 用 `explain()` 和 Spark UI 验证实际策略

### 24. 为什么 Join 后数据行数突然增加？

- Join Key 在一侧或两侧不唯一
- 多对多 Join 产生笛卡尔式膨胀
- `NULL` 或默认值可能形成热点
- Join 前应检查两侧 Key 的唯一性和分布

---

## 七、性能优化和生产排错面试题

### 25. 什么是数据倾斜？如何发现？

表现：

- 少量 Task 比其他 Task 慢很多
- 某些 Task 的输入量、Shuffle Read 或内存占用异常高
- 大多数 Task 已完成，但 Stage 长时间不能结束

验证工具：Spark UI 的 Stage 和 Task 指标。

### 26. 如何解决数据倾斜？

- 过滤异常或无意义的热点 Key
- 将 `NULL`、空值按业务拆分处理
- Join 前预聚合
- 小表使用 Broadcast Join
- 对热点 Key 加盐，再进行二次聚合
- 单独处理热点 Key 和普通 Key
- 启用并验证 AQE 的倾斜 Join 优化

### 27. Spark任务突然变慢，你怎么排查？

```text
确认输入数据量和代码是否变化
  → 查看 Spark UI 的慢 Stage
  → 比较 Task 分布和长尾
  → 检查 Shuffle Read/Write、Spill、GC、失败重试
  → 查看执行计划和 Join 策略
  → 检查数据倾斜、小文件和资源配置
  → 修改一个因素并对比验证
```

### 28. Executor OOM 的常见原因是什么？

- 单个分区过大
- 数据倾斜
- Broadcast 表过大
- 缓存过多
- 聚合状态过大
- Python UDF 或序列化开销
- Executor 内存与内存开销配置不合理

不能只回答“增加内存”。应先定位是哪类数据或操作造成内存峰值。

### 29. Driver OOM 的常见原因是什么？

- 对大结果执行 `collect()` 或 `toPandas()`
- Driver 维护过多 Task 或文件元数据
- Broadcast 数据在 Driver 端构建过大
- 查询计划或事件日志规模异常

### 30. `cache()` 和 `persist()` 有什么区别？

- `cache()` 使用该数据类型的默认存储级别
- `persist()` 可以显式选择内存、磁盘和序列化策略
- 只有数据被重复使用且重算成本高时才值得缓存
- 缓存后要有 Action 才会真正物化
- 不再使用时调用 `unpersist()`

### 31. 什么是 Spill？

- 内存不足以容纳排序、聚合或 Shuffle 数据时，部分数据写入磁盘
- 少量 Spill 不一定是故障
- 大量 Spill 通常意味着分区过大、倾斜或内存配置不合理

### 32. 如何解决小文件问题？

- 写出前合理控制分区数
- 按高频过滤字段合理分区，但避免高基数字段
- 定期 Compact
- 使用支持文件优化的数据湖表格式
- 同时关注文件数量与单文件大小，不能只追求“一个文件”

### 33. 为什么不能随意 `coalesce(1)`？

- 所有输出集中到一个分区
- 丢失并行度
- 单个 Task 可能变成瓶颈或 OOM
- 只适合很小的结果或本地演示

### 34. 如何使用 `explain()`？

重点识别：

- `Exchange`：通常意味着 Shuffle
- `BroadcastHashJoin`：广播 Join
- `SortMergeJoin`：排序合并 Join
- `Filter`：过滤位置
- `FileScan`：读取列、过滤器和分区过滤
- `AdaptiveSparkPlan`：AQE 是否参与

### 35. AQE 解决什么问题？

- 根据运行时数据合并过小的 Shuffle 分区
- 动态调整部分 Join 策略
- 拆分部分倾斜分区
- AQE 不是万能优化器，仍需正确的 Schema、统计信息和数据布局

---

## 八、存储、可靠性与流处理题

### 36. 为什么大数据分析常用 Parquet？

- 列式存储，只读取需要的列
- 压缩效果好
- 支持谓词下推和统计信息
- 保留 Schema
- 适合分析型读取，不适合高频单行更新

### 37. Partitioning 和 Bucketing 有什么区别？

- Partitioning 通常体现在目录结构中，适合低到中基数且经常过滤的列
- Bucketing 按哈希将数据分桶，可用于改善某些 Join 和采样场景
- 分区列基数过高会制造海量目录和小文件

### 38. Checkpoint 和 Cache 有什么区别？

- Cache/Persist 用于加速复用，仍保留血缘
- Checkpoint 将数据可靠写入存储并截断血缘
- Streaming Checkpoint 还用于保存进度和状态恢复

### 39. Structured Streaming 如何处理迟到数据？

- 使用 Event Time 表达业务事件时间
- 使用 Watermark 限制系统等待迟到数据的时间范围
- 配合窗口与状态清理
- Watermark 是正确性、状态大小和延迟之间的取舍

### 40. Structured Streaming 能否保证 Exactly-once？

回答不能只说“能”。需要说明：

- Spark 可以通过 Checkpoint 和可重放 Source 管理处理进度
- 最终语义还取决于 Source、Sink 和写入方式
- 外部数据库写入需要幂等键、事务或去重机制
- 端到端 Exactly-once 是整条链路共同保证的结果

---

## 九、场景题

### 场景1：10 TB事实表Join 10 MB维度表

推荐思路：

- 过滤并裁剪两侧字段
- 验证维度表 Join Key 是否唯一
- 使用 Broadcast Join
- 通过 `explain()` 确认物理计划
- 对比 Shuffle 数据量和运行时间

### 场景2：99%的Task在2分钟完成，最后1%运行40分钟

优先怀疑：

- 数据倾斜
- 个别坏节点或磁盘问题
- 单个分区包含超大记录
- Task 重试或大量 Spill

先查看 Spark UI，不应直接增加所有 Executor 的内存。

### 场景3：每天产生几十万个Parquet小文件

分析方向：

- 上游微批过小
- 分区字段基数过高
- Shuffle 分区过多
- 每次写入的数据量太小

处理方式：调整批次、控制写出分区、Compact，并重新评估表分区设计。

### 场景4：同一个任务有时使用Broadcast Join，有时使用Sort Merge Join

可能原因：

- 输入规模变化
- 统计信息变化或缺失
- AQE 根据运行时大小调整策略
- 广播阈值或Hint变化
- 过滤条件导致小表大小不同

### 场景5：任务重跑后目标表出现重复数据

回答要点：

- Spark 重试保证计算任务，不自动保证外部业务表幂等
- 明确业务主键和批次日期
- 使用覆盖分区、MERGE、事务或写入临时表后原子切换
- 写入前后执行记录数、唯一性和金额对账

### 场景6：一个Spark SQL结果金额翻倍

排查步骤：

- 检查 Join 前后行数
- 检查两侧 Join Key 唯一性
- 判断是否多对多 Join
- 检查聚合粒度
- 检查重复输入和历史分区是否重复读取

---

## 十、PySpark现场编程题

### 题1：每个客户保留最新一条记录

```python
from pyspark.sql import functions as F
from pyspark.sql.window import Window

window = Window.partitionBy("client_id").orderBy(F.col("update_time").desc())

latest_df = (
    df.withColumn("rn", F.row_number().over(window))
      .filter(F.col("rn") == 1)
      .drop("rn")
)
```

追问：如果 `update_time` 相同，必须增加稳定的第二排序字段。

### 题2：计算每个代理商每月业绩

```python
monthly_df = (
    df.groupBy("sync_year", "sync_month", "agent_id")
      .agg(
          F.sum("performance_cost").alias("performance_cost"),
          F.countDistinct("advertiser_id").alias("advertiser_count"),
          F.countDistinct("project_no").alias("project_count"),
      )
)
```

追问：金额字段为 `NULL` 时 `sum()` 的行为是什么，是否应该先填 0？

### 题3：找出可能倾斜的Key

```python
key_distribution = (
    df.groupBy("agent_id")
      .count()
      .orderBy(F.col("count").desc())
)
```

追问：仅看平均值不够，还应看最大值、分位数和 Task 指标。

### 题4：大表关联小表

```python
result_df = fact_df.join(
    F.broadcast(dim_df),
    on="advertiser_id",
    how="left",
)
```

追问：广播前先检查维度表 Key 是否唯一，否则可能放大事实表行数。

### 题5：编写可测试的转换函数

```python
from pyspark.sql import DataFrame
from pyspark.sql import functions as F


def build_monthly_performance(df: DataFrame) -> DataFrame:
    return (
        df.groupBy("sync_year", "sync_month", "agent_id")
          .agg(F.sum("performance_cost").alias("performance_cost"))
    )
```

测试应覆盖：正常数据、空值、重复记录、边界月份和空输入。

---

## 十一、项目经历追问

面试官通常不会只问定义，还会沿着项目继续追问：

1. 你的日数据量、峰值和增长速度是多少？
2. 为什么选择 Spark，而不是数据库 SQL、Flink 或普通 Python？
3. 任务运行多久，SLA 是多少？
4. 最大的 Shuffle Stage 是哪个？
5. 遇到过什么数据倾斜？如何证明优化有效？
6. Executor 数量、Core 和 Memory 如何确定？
7. 如何处理历史补数？
8. 任务重跑如何保证幂等？
9. 如何验证上下游数据一致？
10. 如何监控任务和设置告警？
11. 发生过什么生产故障？根因是什么？
12. 如果数据量增长 10 倍，架构需要怎样调整？

项目回答必须尽量包含数字：

```text
数据规模 + 运行时间 + 资源配置 + 问题指标 + 优化动作 + 优化结果
```

示例结构：

> The job processed 800 GB per day and originally took 95 minutes. Spark UI showed that two skewed tasks accounted for most of the stage time. I separated the hot key, pre-aggregated the normal data, and enabled AQE skew join handling. The runtime dropped to 38 minutes, while row counts and financial totals were reconciled against the source.

## 十二、英文高频问题

- What is the difference between a Job, a Stage, and a Task?
- What operations trigger a shuffle in Spark?
- How do you diagnose and resolve data skew?
- When would you use a broadcast join?
- What is the difference between `repartition` and `coalesce`?
- How does Spark recover from an Executor failure?
- Why is a DataFrame usually faster than a Python RDD?
- How do you investigate an out-of-memory error?
- What does AQE optimize at runtime?
- How do you make a Spark pipeline idempotent?
- How do you test a PySpark transformation?
- How do you validate data correctness after optimization?

## 十三、四周面试准备顺序

### 第1周：基础和DataFrame

- [ ] Driver、Executor、Job、Stage、Task
- [ ] RDD、DataFrame、Dataset
- [ ] Transformation、Action、Lazy Evaluation
- [ ] DataFrame 清洗、聚合、Join 和窗口函数
- [ ] 完成 5 道 PySpark 编程题

### 第2周：Shuffle、Partition和Join

- [ ] 判断哪些操作触发 Shuffle
- [ ] `repartition()` 与 `coalesce()`
- [ ] Broadcast Hash Join 与 Sort Merge Join
- [ ] Parquet、分区和小文件
- [ ] 使用 `explain()` 阅读 5 个执行计划

### 第3周：性能与生产故障

- [ ] 数据倾斜实验
- [ ] Cache 和 Persist 实验
- [ ] Executor OOM 与 Driver OOM
- [ ] Spark UI 指标
- [ ] AQE 与动态分区裁剪
- [ ] 完成 5 道生产场景题

### 第4周：流处理、测试和项目表达

- [ ] Structured Streaming 和 Watermark
- [ ] Checkpoint 和幂等写入
- [ ] PySpark 单元测试
- [ ] 数据质量和上下游对账
- [ ] 准备中英文项目介绍
- [ ] 完成一次 45 分钟模拟面试

## 十四、掌握程度自测

### 初级

- [ ] 能使用 DataFrame 完成读取、清洗、聚合和写出
- [ ] 能解释 Driver、Executor、Job、Stage、Task
- [ ] 能区分 Transformation 与 Action

### 中级

- [ ] 能判断 Shuffle 和 Join 策略
- [ ] 能使用 `explain()` 和 Spark UI 定位慢 Stage
- [ ] 能处理数据倾斜、小文件和重复写入
- [ ] 能编写 PySpark 单元测试

### 高级

- [ ] 能根据数据规模设计资源和分区
- [ ] 能解释 AQE 的实际收益和局限
- [ ] 能设计可靠的批处理或流处理链路
- [ ] 能用指标证明性能优化和数据正确性

## 十五、当前最应该先学的10题

1. Driver、Executor、Job、Stage、Task 是什么关系？
2. Transformation、Action 和 Lazy Evaluation 是什么？
3. RDD、DataFrame、Dataset 有什么区别？
4. 什么是 Shuffle，哪些操作会触发？
5. Partition 如何影响并行度和性能？
6. `repartition()` 与 `coalesce()` 有什么区别？
7. Broadcast Join 和 Sort Merge Join 如何选择？
8. 什么是数据倾斜，如何发现和处理？
9. 如何阅读 `explain()` 和 Spark UI？
10. Spark任务重跑时如何保证数据不重复？

先把这 10 题做到“能解释、能画图、能写代码、能举项目例子”，再扩大题量。
