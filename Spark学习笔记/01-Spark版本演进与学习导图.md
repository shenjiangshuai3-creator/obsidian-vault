---
tags:
  - Spark
  - 大数据
  - 数据工程
  - RDD
  - DataFrame
  - AQE
aliases:
  - Spark 1.x 2.x 3.x区别
  - Spark版本演进
---

# Spark版本演进与学习导图

## 一句话理解

> Spark 1.x 以 RDD 为核心，Spark 2.x 以 DataFrame/Dataset 为核心，Spark 3.x 在结构化计算基础上加强自动优化、SQL 兼容和云原生能力。

## 一、版本对比

| 对比项 | Spark 1.x | Spark 2.x | Spark 3.x |
|---|---|---|---|
| 核心定位 | 分布式计算框架 | 统一结构化数据处理 | 智能优化的数据计算平台 |
| 主要 API | RDD | DataFrame、Dataset | DataFrame、Dataset、SQL |
| SQL 能力 | 基础，逐步发展 | 比较成熟 | 更强，更符合 SQL 标准 |
| 流处理 | Spark Streaming（DStream） | 引入 Structured Streaming | Structured Streaming 持续增强 |
| 查询优化 | Catalyst 初步发展 | Catalyst 和 Tungsten 成熟 | 增加 AQE 等运行时优化 |
| Python 支持 | 相对有限 | 明显改善 | PySpark 和 Pandas 生态更好 |
| 云原生 | 主要运行在 YARN | 开始支持 Kubernetes | Kubernetes 支持更加成熟 |
| 当前意义 | 主要用于理解历史和 RDD | 部分旧系统仍在使用 | 当前学习和企业应用重点 |

## 二、Spark 1.x：RDD 时代

### 1. RDD 是什么

RDD 全称是 Resilient Distributed Dataset，即弹性分布式数据集。

可以先把它理解成：

```text
被分成多个分区、分布在集群不同机器上的数据集合
```

RDD 具有以下特点：

- 数据被划分成多个分区
- 分区可以分布在多台机器上并行计算
- 通过血缘关系记录数据如何计算得到
- 某个分区丢失后，可以根据血缘重新计算
- RDD 本身不理解字段名称和字段含义

### 2. RDD 示例

```python
rdd = spark.sparkContext.textFile("orders.txt")

result = (
    rdd.map(lambda line: line.split(","))
       .filter(lambda row: float(row[2]) > 100)
       .map(lambda row: (row[0], float(row[2])))
       .reduceByKey(lambda x, y: x + y)
)
```

RDD 只知道数据是 Python、Java 或 Scala 对象，不知道：

```text
第 1 列是 customer_id
第 2 列是 order_date
第 3 列是 amount
```

因此，Spark 能够进行的自动优化比较有限，开发者需要承担更多优化工作。

### 3. 对 Spark 1.x 的理解

> Spark 1.x 解决了分布式计算问题，但很多性能优化仍然依赖开发者。

## 三、Spark 2.x：DataFrame 和 Dataset 时代

### 1. DataFrame 是什么

DataFrame 是带有 Schema 的分布式表格数据。

```text
RDD：Spark 只看到一组对象
DataFrame：Spark 能看到列名、数据类型和表达式
```

示例：

```python
from pyspark.sql import functions as F

result = (
    df.filter(F.col("amount") > 100)
      .groupBy("customer_id")
      .agg(F.sum("amount").alias("total_amount"))
)
```

因为 Spark 知道 `customer_id` 和 `amount` 的数据类型及用途，所以可以优化执行计划。

### 2. Dataset 是什么

Dataset 可以理解为：

```text
DataFrame 的结构化优化能力
  + 编译期类型检查
```

注意：

- Dataset 主要用于 Scala 和 Java
- PySpark 没有强类型 Dataset API
- Python 学习者应重点掌握 DataFrame 和 Spark SQL

### 3. SparkSession 统一入口

Spark 2.x 引入 `SparkSession`，统一 SQL、DataFrame 和 Hive 等功能的入口。

```python
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder
    .appName("OrderAnalysis")
    .getOrCreate()
)
```

### 4. Structured Streaming

Spark 1.x 的 DStream 可以理解为“一批一批的 RDD”。

Spark 2.x 引入 Structured Streaming，把实时数据流看成一张持续新增数据的表：

```text
批处理：处理一张已经存在的表
流处理：处理一张不断追加新行的表
```

批处理和流处理因此可以使用相似的 DataFrame API。

### 5. Catalyst 和 Tungsten

#### Catalyst

Catalyst 是 Spark SQL 的查询优化器，主要负责：

- 列裁剪
- 谓词下推
- 常量折叠
- 表达式优化
- Join 策略选择
- 生成物理执行计划

#### Tungsten

Tungsten 主要优化底层执行效率：

- 减少 Java 对象开销
- 改善内存使用
- 提高 CPU 执行效率
- Whole-Stage Code Generation

### 6. 对 Spark 2.x 的理解

> Spark 2.x 从开发者手动操作 RDD，转向 Spark 根据结构化信息自动优化 DataFrame 和 SQL。

## 四、Spark 3.x：自适应优化时代

Spark 3.x 仍然以 DataFrame、Dataset 和 SQL 为核心，但进一步增强了自动优化能力。

### 1. AQE 自适应查询执行

AQE 全称是 Adaptive Query Execution。

普通执行计划主要根据任务开始前的统计信息生成，而 AQE 可以根据任务运行过程中的真实数据调整计划。

AQE 的三个重要能力：

#### 合并 Shuffle 分区

如果 Shuffle 后产生大量很小的分区，AQE 可以将其合并，减少小 Task 数量。

#### 动态调整 Join 策略

如果一张表经过过滤后变得很小，AQE 可以将原来的 Sort Merge Join 调整为 Broadcast Join。

#### 优化倾斜 Join

如果某些 Key 对应的数据特别多，AQE 可以拆分倾斜分区，缓解个别 Task 执行时间过长的问题。

注意：AQE 可以缓解部分数据倾斜，但不能代替合理的数据模型和业务分析。

### 2. Dynamic Partition Pruning

动态分区裁剪可以根据维度表的过滤结果，减少事实表需要扫描的分区。

```text
少读取分区
  → 少扫描文件
  → 少处理数据
  → 提高 Join 性能
```

### 3. SQL 能力增强

Spark 3.x 进一步增强：

- ANSI SQL 兼容性
- 日期和时间处理
- 高阶函数
- 子查询优化
- Join 优化
- 动态分区裁剪
- 执行计划信息

ANSI 模式可以让部分非法类型转换、数值溢出等问题直接报错，而不是静默产生错误结果。

### 4. Python 生态增强

Spark 3.x 加强了：

- PySpark 错误信息
- Pandas UDF
- Apache Arrow
- Pandas API on Spark
- Python 类型提示和测试能力

函数选择优先级：

```text
Spark 内置函数
  > SQL 表达式
  > Pandas UDF
  > 普通 Python UDF
```

内置函数和 SQL 表达式更容易被 Catalyst 优化。

### 5. 云原生能力

Spark 3.x 对以下场景的支持更加成熟：

- Kubernetes 调度
- 容器镜像部署
- 动态资源分配
- 云对象存储
- 日志和监控集成

### 6. 对 Spark 3.x 的理解

> Spark 3.x 在结构化计算基础上，能够利用运行时真实数据自动调整执行计划。

## 五、三个版本的思维变化

### Spark 1.x

```text
数据是一组分布式对象
  → 开发者描述每一步怎样计算
  → Spark 按步骤执行
```

### Spark 2.x 和 3.x

```text
数据是一张有 Schema 的分布式表
  → 开发者描述想得到什么结果
  → Spark 优化并决定怎样执行
```

这与 SQL 的声明式思维相似：

```sql
SELECT
    customer_id,
    SUM(amount) AS total_amount
FROM orders
WHERE amount > 100
GROUP BY customer_id;
```

## 六、实际学习重点

当前应重点学习 Spark 3.x 的 PySpark DataFrame 和 Spark SQL，同时保留对 RDD 的原理理解。

### 为什么还要理解 RDD

虽然实际项目优先使用 DataFrame 和 SQL，但以下概念仍然来自 RDD 和分布式计算基础：

- Partition
- Transformation 和 Action
- Lazy Evaluation
- Dependency
- Shuffle
- Lineage
- Cache
- Fault Tolerance

### 为什么不优先使用 RDD

- RDD 缺少 Schema 信息
- Catalyst 很难优化任意 Python 函数
- Python 对象序列化开销较大
- DataFrame 和 Spark SQL 通常性能更好
- 企业数据处理主要采用结构化 API

## 七、面试回答

面试官问：“Spark 1.x、2.x、3.x 有什么区别？”

可以回答：

> Spark 1.x 主要以 RDD 为核心，开发者需要进行较多底层转换和性能控制，Spark 对数据结构了解有限。Spark 2.x 将 DataFrame、Dataset 和 Spark SQL 作为主流 API，通过 SparkSession 统一入口，同时引入 Structured Streaming，使批处理和流处理 API 更加统一。Spark 3.x 在此基础上重点增强 AQE、动态分区裁剪、SQL 标准兼容、Python 生态和 Kubernetes 支持，可以根据运行时统计动态调整 Join 策略和 Shuffle 分区。

## 八、记忆口诀

```text
Spark 1：RDD，能算
Spark 2：DataFrame，结构化地算
Spark 3：AQE，根据运行数据自动优化
```

## 九、Spark 学习顺序

### 第一阶段：基础概念

- [ ] Spark 解决什么问题
- [ ] 分布式计算和集群角色
- [ ] Driver 和 Executor
- [ ] Job、Stage 和 Task
- [ ] RDD、DataFrame 和 Dataset 的区别
- [ ] Transformation 和 Action
- [ ] Lazy Evaluation

### 第二阶段：PySpark DataFrame

- [ ] 创建 `SparkSession`
- [ ] 读取 CSV、JSON 和 Parquet
- [ ] 理解 Schema
- [ ] `select`、`filter`、`withColumn`
- [ ] `groupBy` 和 `agg`
- [ ] Join
- [ ] 窗口函数
- [ ] 空值和重复值处理

### 第三阶段：Spark SQL

- [ ] 创建临时视图
- [ ] 使用 SQL 完成清洗和汇总
- [ ] DataFrame API 与 SQL 相互转换
- [ ] 查看逻辑计划和物理计划

### 第四阶段：执行原理与优化

- [ ] Partition
- [ ] 宽依赖和窄依赖
- [ ] Shuffle
- [ ] Broadcast Join
- [ ] Sort Merge Join
- [ ] Cache 和 Persist
- [ ] 数据倾斜
- [ ] 小文件问题
- [ ] AQE
- [ ] 使用 `explain()` 分析执行计划

### 第五阶段：项目实践

- [ ] 使用 PySpark 清洗真实业务数据
- [ ] 生成代理商月度业绩汇总
- [ ] 输出 Parquet 分区文件
- [ ] 记录优化前后的执行时间
- [ ] 整理一份英文项目说明

## 十、下一篇学习内容

下一步建议学习：

```text
Spark 是什么
  → Spark 运行架构
  → Driver 与 Executor
  → Job、Stage 与 Task
  → 第一个 PySpark 程序
```

关联计划：[[外企大数据岗位-12周详细学习计划]]
