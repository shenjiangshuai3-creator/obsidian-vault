---
tags:
  - Spark
  - Apache Spark
  - PySpark
  - 分布式计算
  - 面试准备
aliases:
  - Apache Spark核心概念
  - Spark RDD DataFrame DAG Shuffle
---

# Apache Spark 核心概念精讲

> 面向对象：刚入门的大数据开发者
>
> 学习目标：理解 RDD、DataFrame、DAG、Shuffle、宽依赖和窄依赖，而不是只记住定义。

## 一、先建立整体地图

在学习具体概念前，先记住 Spark 的基本运行链路：

```text
编写 PySpark 代码
    ↓
Driver 接收程序并分析代码
    ↓
根据转换关系生成 DAG
    ↓
遇到 Shuffle 边界，DAG 被切分成多个 Stage
    ↓
每个 Stage 根据数据分区生成多个 Task
    ↓
Executor 在工作节点上执行 Task
    ↓
Action 触发真正计算
    ↓
结果写入文件、表或返回 Driver
```

### 先认识两个辅助角色

#### Driver（驱动程序）

生活类比：像工厂的总调度室，负责接收订单、安排生产步骤、分配任务和查看进度。

技术含义：Driver 运行主程序，创建 `SparkSession`，生成执行计划，并协调各个 Executor。

#### Executor（执行器）

生活类比：像工厂中的多个生产车间，真正加工原材料，并暂存中间产品。

技术含义：Executor 运行在工作节点上，执行具体 Task，处理数据分区，也可以缓存数据。

避坑：

- Driver 不是处理全部数据的地方
- Executor 不是一个永久运行的数据库
- `collect()` 会把结果拉回 Driver，数据过大时可能导致 Driver 内存溢出

---

## 二、RDD：Spark最基础的数据抽象

### 1. 生活类比

场景：一家快递公司要处理 100 万个包裹。

如果只有一个人处理，速度很慢。公司把包裹分成很多车，每辆车负责一部分包裹。某辆车出故障时，不需要重新整理所有包裹，只要根据记录重新处理这辆车负责的部分。

对应关系：

```text
全部包裹       → 一个RDD
不同快递车     → RDD的不同Partition
处理步骤记录   → RDD Lineage
车坏后重新派送 → 根据Lineage重新计算
```

### 2. 核心定义

RDD（**Resilient Distributed Dataset，弹性分布式数据集**）是 Spark 对分布式数据的基础抽象。

拆开理解：

- **Resilient（弹性）**：部分数据丢失时可以重新计算
- **Distributed（分布式）**：数据分散在多个节点上
- **Dataset（数据集）**：一组可以并行处理的数据

RDD 的关键特征：

1. 数据被划分为多个 Partition
2. Partition 可以分布在多个 Executor 上
3. RDD 通过 Transformation 产生新的 RDD
4. RDD 记录血缘关系（Lineage）
5. Action 执行时才真正计算

### 3. 代码示意（PySpark）

```python
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder
    .appName("rdd-learning")
    .master("local[*]")
    .getOrCreate()
)

sc = spark.sparkContext

# parallelize 将本地集合创建为 RDD
numbers = sc.parallelize([1, 2, 3, 4, 5, 6])

# map 和 filter 都是 Transformation，不会立刻执行
processed = (
    numbers
    .map(lambda x: x * 2)
    .filter(lambda x: x > 5)
)

# collect 是 Action，这一行才触发真正计算
result = processed.collect()
print(result)

spark.stop()
```

数据流动过程：

```text
[1, 2, 3, 4, 5, 6]
    ↓ map(x * 2)
[2, 4, 6, 8, 10, 12]
    ↓ filter(x > 5)
[6, 8, 10, 12]
    ↓ collect()
Driver拿到结果
```

### 4. 面试考点

#### RDD为什么具有容错能力？

RDD 不一定通过复制每一份数据来容错，而是通过 Lineage 记录计算过程。某个 Partition 丢失后，Spark 可以重新计算该 Partition。

#### RDD和普通Python列表有什么区别？

| 普通列表 | RDD |
|---|---|
| 存在单个Python进程内 | 分布在多个节点上 |
| 通常不能自动并行 | 可以分区并行处理 |
| 内存或本地资源有限 | 可以利用集群资源 |
| 没有分布式容错机制 | 依赖Lineage恢复 |

#### 初学者避坑

- RDD 不是数据库表
- RDD 不会自动把所有数据放进内存
- RDD 的 `map()` 不会立即执行
- 不要使用 `collect()` 拉取超大数据
- 生产数据处理通常优先使用 DataFrame 或 Spark SQL

---

## 三、DataFrame：带结构的分布式表

### 1. 生活类比

场景：仓库里有两种货物记录。

第一种只有一堆没有标签的纸条：你不知道哪一列是商品、哪一列是价格。第二种每箱都有清晰标签：商品编号、商品名称、价格、日期。

对应关系：

```text
没有字段含义的对象集合 → RDD
有列名和数据类型的表   → DataFrame
```

### 2. 核心定义

DataFrame（**分布式数据表，结构化数据抽象**）是带有 Schema 的分布式数据集合。

Schema 通常包含：

- 列名（Column Name）
- 数据类型（Data Type）
- 是否允许为空（Nullable）

例如：

```text
agent_id           LongType
agent_name         StringType
performance_cost   DecimalType
sync_month         IntegerType
```

因为 Spark 知道字段结构，所以可以进行更多自动优化：

- 谓词下推（Predicate Pushdown）
- 列裁剪（Column Pruning）
- Join 策略选择
- 表达式优化
- 代码生成

### 3. 代码示意（PySpark）

```python
from pyspark.sql import SparkSession
from pyspark.sql import functions as F

spark = (
    SparkSession.builder
    .appName("dataframe-learning")
    .master("local[*]")
    .getOrCreate()
)

data = [
    (1001, "代理商A", 1000.0),
    (1001, "代理商A", 2000.0),
    (1002, "代理商B", 1500.0),
]

df = spark.createDataFrame(
    data,
    ["agent_id", "agent_name", "performance_cost"],
)

# 查看Schema
df.printSchema()

# 查看数据
df.show()

# 结构化转换
result_df = (
    df.filter(F.col("performance_cost") > 1000)
      .groupBy("agent_id", "agent_name")
      .agg(
          F.count("*").alias("row_count"),
          F.sum("performance_cost").alias("total_cost"),
      )
      .orderBy(F.col("total_cost").desc())
)

result_df.show()
```

数据流动过程：

```text
原始DataFrame
    ↓ filter：保留金额 > 1000
过滤后的DataFrame
    ↓ groupBy：按代理商分组
分组数据
    ↓ agg：计算行数和金额
汇总DataFrame
    ↓ orderBy：按金额排序
最终结果
```

### 4. 面试考点

#### DataFrame为什么通常比Python RDD快？

因为 DataFrame 有 Schema 和表达式信息，Spark 可以通过 Catalyst 优化器分析整个计算计划。Python RDD 中的任意 Python 函数不容易被 Spark 理解和优化。

#### DataFrame和数据库表一样吗？

不完全一样：

- DataFrame 是一次计算过程中的分布式数据抽象
- 它可以没有永久存储
- 调用 `write` 后才会写入文件或表
- DataFrame 的转换默认是惰性的

#### 初学者避坑

- DataFrame 不是 Pandas DataFrame
- `show()` 适合查看少量结果，不等于把所有数据拉到 Driver
- 不要随意使用 `toPandas()`，它会把数据收集到 Driver
- DataFrame 不代表数据已经被缓存
- DataFrame API 中的 `groupBy` 仍然可能触发 Shuffle

---

## 四、DAG：Spark如何规划计算过程

### 1. 生活类比

场景：制作一道外卖套餐。

```text
准备食材 → 清洗食材 → 切配 → 烹饪 → 打包 → 送餐
```

其中“清洗食材”必须先于“切配”，“烹饪”必须先于“打包”。这些步骤有先后关系，但不能形成无限循环。

这就是一个有向无环图：每条箭头都有方向，流程最终能够结束。

### 2. 核心定义

DAG（**Directed Acyclic Graph，有向无环图**）是 Spark 用来表示计算依赖关系的图。

- **Directed（有向）**：数据从上游流向下游
- **Acyclic（无环）**：不能出现循环依赖
- **Graph（图）**：节点和连接节点的边组成的结构

在 Spark 中：

- 节点可以表示 RDD 或 DataFrame 的转换
- 边表示数据依赖关系
- Action 触发 Driver 分析 DAG
- Spark 根据 Shuffle 边界将 DAG 切分为 Stage

### 3. 代码示意（PySpark）

```python
from pyspark.sql import SparkSession
from pyspark.sql import functions as F

spark = (
    SparkSession.builder
    .appName("dag-learning")
    .master("local[*]")
    .getOrCreate()
)

df = spark.createDataFrame(
    [("A", 100), ("A", 200), ("B", 300)],
    ["category", "amount"],
)

result = (
    df.filter(F.col("amount") > 100)
      .withColumn("tax", F.col("amount") * F.lit(0.1))
      .groupBy("category")
      .agg(F.sum("tax").alias("total_tax"))
)

# explain查看逻辑和物理执行计划
result.explain(mode="formatted")

# Action触发DAG真正执行
result.show()

spark.stop()
```

执行逻辑可以描述为：

```text
读取数据
    ↓
Filter(amount > 100)
    ↓
WithColumn(tax)
    ↓
Exchange（Shuffle边界）
    ↓
HashAggregate
    ↓
Show（Action）
```

### 4. 面试考点

#### DAG和Stage是什么关系？

```text
DAG：完整的计算依赖图
Stage：DAG根据Shuffle边界切分出来的执行阶段
Task：Stage在每个Partition上的具体执行单元
```

典型链路：

```text
Action
  → Job
  → 多个Stage
  → 每个Stage包含多个Task
  → Executor执行Task
```

#### 为什么Spark不是简单按代码行执行？

因为 Spark 会先收集转换关系，形成完整计划，再进行优化和调度。这样可以减少不必要的数据读取和中间计算。

#### 初学者避坑

- DAG 不是可视化图片本身，而是计算依赖关系
- 一个代码文件不一定对应一个 Job
- 一个 Job 也不一定只有一个 Stage
- 一个 Stage 也不等于一个 Task
- 一个 Action 通常会触发 Job，但一个程序可以有多个 Action，从而触发多个 Job

---

## 五、依赖：上游数据如何影响下游数据

### 1. 生活类比

场景：工厂流水线有两种连接方式。

#### 窄依赖

每个上游工位只把产品交给固定的一个下游工位，不需要全厂重新分配。

```text
上游1 → 下游1
上游2 → 下游2
上游3 → 下游3
```

#### 宽依赖

产品要按照颜色重新分拣，所有上游工位的产品都可能被送往所有下游工位。

```text
上游1 ─┬→ 下游1
上游2 ─┼→ 下游2
上游3 ─┴→ 下游3
```

### 2. 核心定义

依赖（**Dependency，数据依赖关系**）描述子分区如何依赖父分区。

#### 窄依赖（Narrow Dependency）

一个子 Partition 只依赖一个父 Partition，或父 Partition 的数据只流向少数固定子 Partition。

特点：

- 不需要全局重新分配数据
- 通常可以在同一 Stage 内流水线执行
- 计算失败时，重算范围较小
- 通常性能较好

常见操作：

- `map`
- `filter`
- `mapValues`
- `union`（通常不需要按Key重新分区）

#### 宽依赖（Wide Dependency）

一个子 Partition 依赖多个父 Partition，通常需要重新分区和网络传输。

特点：

- 通常触发 Shuffle
- 是 Stage 切分的重要边界
- 需要网络、磁盘和排序成本
- 容易受到数据倾斜影响

常见操作：

- `groupByKey`
- `reduceByKey`
- `groupBy`
- `join`
- `distinct`
- `repartition`
- `sortByKey`

### 3. 代码示意（PySpark）

```python
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder
    .appName("dependency-learning")
    .master("local[*]")
    .getOrCreate()
)

sc = spark.sparkContext

numbers = sc.parallelize([1, 2, 3, 4, 5, 6], 3)

# 窄依赖：每条记录独立转换和过滤
narrow_result = (
    numbers
    .map(lambda x: x * 10)
    .filter(lambda x: x > 20)
)

# 宽依赖：相同Key的数据需要重新分配到一起
pairs = sc.parallelize(
    [("A", 1), ("B", 2), ("A", 3), ("B", 4)],
    2,
)

wide_result = pairs.reduceByKey(lambda x, y: x + y)

print(narrow_result.collect())
print(wide_result.collect())

spark.stop()
```

数据流动过程：

```text
窄依赖：
Partition 1 → map/filter → Partition 1
Partition 2 → map/filter → Partition 2
Partition 3 → map/filter → Partition 3

宽依赖：
所有Partition中的Key
    ↓ 按Key重新分区
相同Key进入同一个目标Partition
    ↓
reduceByKey聚合
```

### 4. 面试考点

#### 为什么宽依赖会导致Stage切分？

因为 Shuffle 前后的数据分区方式不同。上一个Stage需要先把数据写出并准备好，下一个Stage才能读取重新分区后的数据。

#### 窄依赖为什么更容易流水线执行？

同一个 Task 可以连续完成多个窄依赖操作，不需要把中间结果写到网络或磁盘。

#### 初学者避坑

- 宽依赖不等于一定“坏”，聚合和Join经常是业务必需的
- 窄依赖不代表绝对没有任何I/O
- `groupByKey`和`reduceByKey`都可能Shuffle，但`reduceByKey`可以先进行Map端局部聚合，通常更节省网络传输
- 是否触发Shuffle要结合具体API、分区器和执行计划判断

---

## 六、Shuffle：数据重新分配的过程

### 1. 生活类比

场景：公司收到全国订单，原来按“收件地区”分散在各个业务员手中。现在要按省份汇总，所有业务员都必须把订单送到对应省份的分拣中心。

```text
各业务员手上的订单
    ↓ 按省份重新分类
各省份分拣中心
    ↓
省份汇总结果
```

这个“重新分类、传输、排序、汇总”的过程，就是 Shuffle 的直观类比。

### 2. 核心定义

Shuffle（**Shuffle，数据混洗/重新分区**）是数据按照新的分区规则，在不同 Partition、Executor 或节点之间重新分配的过程。

Shuffle 通常包括：

1. Map 端读取本地数据
2. 按分区规则计算目标 Partition
3. 对数据进行缓冲、序列化和排序
4. 写出 Shuffle 文件
5. Reduce 端从多个上游节点拉取数据
6. 合并、排序或聚合
7. 生成新的下游 Partition

数据流动过程：

```text
Stage 1：Map端
Partition 1 ─┐
Partition 2 ─┼→ 按Key计算目标分区 → Shuffle文件
Partition 3 ─┘
                         ↓ 网络读取
Stage 2：Reduce端
目标Partition 1 → 聚合
目标Partition 2 → 聚合
目标Partition 3 → 聚合
```

Shuffle 的主要成本：

- 网络传输
- 磁盘读写
- 序列化和反序列化
- 排序
- 内存占用
- 垃圾回收
- 数据倾斜导致的长尾 Task

### 3. 代码示意（PySpark）

```python
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder
    .appName("shuffle-learning")
    .master("local[*]")
    .getOrCreate()
)

sc = spark.sparkContext

orders = sc.parallelize(
    [
        ("A", 100),
        ("B", 200),
        ("A", 300),
        ("C", 400),
        ("B", 500),
    ],
    2,
)

# reduceByKey需要把相同Key的数据重新分配到同一分区
summary = orders.reduceByKey(lambda left, right: left + right)

print(summary.collect())

spark.stop()
```

执行过程：

```text
原始数据：
Partition 1：A=100，B=200，A=300
Partition 2：C=400，B=500

Map端局部聚合：
Partition 1：A=400，B=200
Partition 2：C=400，B=500

Shuffle：
A的数据 → A所在目标分区
B的数据 → B所在目标分区
C的数据 → C所在目标分区

Reduce端：
A=400，B=700，C=400
```

### 4. 面试考点

#### 哪些操作容易触发Shuffle？

- `groupBy`
- `reduceByKey`
- `groupByKey`
- `join`
- `distinct`
- `orderBy`
- `repartition`
- 某些窗口函数

#### 如何减少Shuffle？

```text
提前过滤
    ↓
只保留必要列
    ↓
小表使用Broadcast Join
    ↓
聚合前尽可能局部预聚合
    ↓
避免重复repartition
    ↓
合理设置Shuffle分区数
```

#### 初学者避坑

- Shuffle 不是“把所有数据都放进内存”
- Shuffle 不只发生在不同机器之间，同一节点的分区重新分配也可能涉及Shuffle过程
- 不能简单认为所有 Shuffle 都应该消除，GroupBy 和 Join 往往是业务必需的
- 不能只通过增加 Executor 数量解决 Shuffle 慢问题
- 排查时要看 Spark UI 的 Shuffle Read、Shuffle Write、Spill 和 Task 分布

---

## 七、五个核心概念串起来

用一个“代理商月度业绩汇总”例子串起来：

```text
1. 读取明细数据
   得到DataFrame

2. filter过滤无效记录
   通常属于窄依赖

3. select选择需要的列
   属于列裁剪思路

4. groupBy代理商和月份
   需要把相同分组键的数据重新分配

5. 发生Shuffle
   形成Stage边界

6. Shuffle之后进行聚合
   下一个Stage继续执行

7. Action触发Job
   Driver生成DAG并切分Stage

8. Executor执行Task
   每个Task处理一个或多个Partition
```

最终关系：

```text
RDD/DataFrame
    ↓ 通过Transformation形成计算关系
DAG
    ↓ 按Shuffle边界切分
Stage
    ↓ 按Partition拆分
Task
    ↓ 由Executor执行
结果
```

## 八、初学者最容易混淆的概念

| 容易混淆 | 正确理解 |
|---|---|
| DataFrame就是Pandas | DataFrame是分布式数据表，Pandas通常在单机内存中运行 |
| RDD会自动保存到内存 | RDD默认不缓存，只有调用Cache/Persist才会缓存 |
| `map()`马上执行 | Transformation通常是惰性的，Action才触发执行 |
| 一个Stage就是一个Task | Stage包含多个Task，通常每个Partition对应一个Task |
| Shuffle就是数据丢失 | Shuffle是重新分配数据的过程，不等于数据丢失 |
| 宽依赖一定是错误 | 宽依赖通常是必要的聚合、Join或排序过程 |
| Executor就是数据库 | Executor只是执行计算任务并管理中间数据的进程 |
| `collect()`只是查看结果 | `collect()`会把全部结果拉到Driver，可能造成Driver OOM |
| `coalesce(1)`可以生成好文件 | 它会降低并行度，只适合非常小的输出 |

## 九、学习实验清单

### 实验1：观察Lazy Evaluation

- [ ] 写 `map` 和 `filter`，暂时不调用 Action
- [ ] 增加 `count()` 或 `show()`
- [ ] 观察什么时候任务真正启动

### 实验2：比较RDD和DataFrame

- [ ] 用RDD完成分组求和
- [ ] 用DataFrame完成相同任务
- [ ] 比较代码可读性和 `explain()` 信息

### 实验3：观察DAG和Stage

- [ ] 执行一个只有 `filter` 的任务
- [ ] 执行一个包含 `groupBy` 的任务
- [ ] 对比Spark UI中的Stage数量

### 实验4：观察Shuffle

- [ ] 使用 `reduceByKey`
- [ ] 查看 `Exchange` 或Shuffle相关信息
- [ ] 观察Shuffle Read和Shuffle Write

### 实验5：比较窄依赖和宽依赖

- [ ] 使用 `map` 和 `filter`
- [ ] 使用 `groupByKey` 或 `reduceByKey`
- [ ] 画出两种依赖的分区流动图

### 实验6：制造数据倾斜

- [ ] 构造一个出现次数极多的Hot Key
- [ ] 使用Spark UI观察长尾Task
- [ ] 尝试预聚合、加盐或Broadcast Join

## 十、面试前必须能说清楚

- [ ] RDD是什么，为什么能容错
- [ ] DataFrame为什么通常比Python RDD快
- [ ] DAG、Job、Stage、Task之间的关系
- [ ] 窄依赖和宽依赖的区别
- [ ] 哪些操作触发Shuffle
- [ ] Shuffle为什么昂贵
- [ ] 如何减少Shuffle
- [ ] 如何通过Spark UI定位慢Task
- [ ] Executor和Driver分别负责什么
- [ ] 为什么不能随意使用`collect()`和`coalesce(1)`

## 十一、最后的记忆口诀

```text
RDD：分布式的数据集合
DataFrame：有Schema的分布式表
DAG：记录计算步骤和依赖关系
窄依赖：一个上游分区主要对应一个下游分区
宽依赖：多个上游分区需要重新汇聚到下游
Shuffle：数据为了重新分区而进行的传输、排序和汇聚
Stage：DAG按Shuffle边界切成的执行阶段
Task：Stage在一个Partition上的具体工作
Executor：真正执行Task的工作进程
```

## 十二、下一步学习顺序

```text
核心概念
  → Spark运行架构
  → PySpark DataFrame API
  → Spark SQL和Join
  → Partition与Shuffle
  → Spark UI和explain()
  → 数据倾斜与AQE
  → Structured Streaming
  → 端到端数据工程项目
```
