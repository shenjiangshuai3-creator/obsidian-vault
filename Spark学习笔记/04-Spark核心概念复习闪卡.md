---
tags:
  - Spark
  - 闪卡
  - 间隔重复
  - 面试题
  - flashcards/Spark核心概念
---

# Spark核心概念复习闪卡

#flashcards/Spark核心概念

> 使用方式：先遮住答案，只看问题回答。`问题::答案` 格式可被支持间隔重复的插件识别；没有插件时也可以直接阅读。

## 运行链路

Spark程序提交后，第一步发生什么？::Driver接收程序并创建SparkSession，负责分析和调度。
<!--SR:!2026-08-20,3,250-->

什么操作会触发Spark真正执行？::Action会触发Job真正执行；Transformation通常只是构建计算关系。
<!--SR:!2026-08-21,4,270-->

Spark运行链路是什么？::写代码 → Driver接收 → Action触发Job → 生成DAG → Shuffle切Stage → Partition拆Task → Executor执行 → 输出结果。

一个Job、Stage、Task之间是什么关系？::一个Action通常触发一个Job；Job按Shuffle边界切成多个Stage；每个Stage根据Partition生成多个Task。

Driver负责什么？::Driver运行主程序，创建SparkSession，生成执行计划，申请资源并调度Task。
<!--SR:!2026-08-20,3,250-->

Executor负责什么？::Executor运行在工作节点上，执行Task、处理数据分区、缓存数据并向Driver汇报状态。
<!--SR:!2026-08-22,4,270-->

## RDD

RDD的英文全称是什么？::Resilient Distributed Dataset，弹性分布式数据集。

RDD如何实现容错？::RDD通过Lineage记录计算过程，Partition丢失后可以根据血缘重新计算。
<!--SR:!2026-08-21,3,250-->

RDD和普通Python列表有什么区别？::列表通常位于单机进程；RDD可以分区并行处理，并具备分布式容错能力。

RDD中的Partition是什么？::Partition是RDD数据的一个分片，是Spark并行处理数据的基本单位。
<!--SR:!2026-08-20,3,250-->

为什么生产项目通常优先使用DataFrame而不是RDD？::DataFrame有Schema和表达式信息，Catalyst可以进行优化；Python RDD通常有更高的序列化和解释执行开销。
<!--SR:!2026-08-21,3,250-->

## DataFrame

DataFrame是什么？::DataFrame是带有Schema的分布式数据表。

DataFrame为什么通常比Python RDD快？::Spark可以理解DataFrame的字段和表达式，使用Catalyst、Tungsten和代码生成进行优化。
<!--SR:!2026-08-20,3,250-->

DataFrame和Pandas DataFrame有什么区别？::Pandas DataFrame主要在单机内存中运行；Spark DataFrame是分布式数据抽象，可以利用集群计算。
<!--SR:!2026-08-20,3,250-->

调用show()会不会把全部数据拉到Driver？::show()只展示有限行；collect()和toPandas()会把大量或全部结果拉到Driver，可能造成OOM。
<!--SR:!2026-08-20,3,250-->

Schema包含哪些信息？::通常包括列名、数据类型和是否允许为空。
<!--SR:!2026-08-20,2,210-->

## DAG和依赖

DAG的英文全称是什么？::Directed Acyclic Graph，有向无环图。
<!--SR:!2026-08-20,3,250-->

DAG在Spark中表示什么？::表示RDD或DataFrame转换操作之间的依赖关系和计算流程。

为什么DAG必须无环？::Spark的计算依赖需要从上游流向下游并最终结束，不能形成循环等待。
<!--SR:!2026-08-20,3,250-->

窄依赖的英文是什么？::Narrow Dependency，窄依赖。
<!--SR:!2026-08-21,4,270-->

宽依赖的英文是什么？::Wide Dependency，宽依赖。
<!--SR:!2026-08-20,3,250-->

窄依赖是什么？::一个下游Partition主要依赖一个上游Partition，数据通常可以直接向下游流动。
<!--SR:!2026-08-20,3,250-->

宽依赖是什么？::一个下游Partition依赖多个上游Partition，通常需要按Key重新分配数据。
<!--SR:!2026-08-21,3,250-->

常见窄依赖操作有哪些？::map、filter、mapValues等。
<!--SR:!2026-08-20,3,250-->

常见宽依赖操作有哪些？::groupBy、reduceByKey、join、distinct、repartition、orderBy等。

## Shuffle

Shuffle是什么？::Shuffle是数据按照新的分区规则重新分配的过程，通常伴随网络传输、磁盘读写、序列化和排序。
<!--SR:!2026-08-20,3,250-->

为什么Shuffle昂贵？::它可能涉及网络传输、磁盘I/O、排序、序列化、内存压力和GC。
<!--SR:!2026-08-20,3,250-->

为什么Shuffle会切分Stage？::Shuffle前后的数据分区方式不同，下游Stage必须等待上游Shuffle数据准备完成。

哪些操作可能触发Shuffle？::groupBy、reduceByKey、groupByKey、join、distinct、orderBy、repartition和部分窗口函数。

如何减少Shuffle？::提前过滤和裁剪列，使用Broadcast Join，局部预聚合，避免不必要的repartition，并合理设置Shuffle分区数。
<!--SR:!2026-08-20,3,250-->

reduceByKey为什么通常优于groupByKey？::reduceByKey可以先在Map端进行局部聚合，减少需要通过网络传输的数据量。
<!--SR:!2026-08-21,4,270-->

## 性能和排错

什么是数据倾斜？::少数Key或Partition的数据量远高于其他分区，导致少数Task运行很久形成长尾。

如何通过Spark UI判断数据倾斜？::比较各Task的输入数据量、Shuffle Read、运行时间和Spill，观察是否少数Task明显异常。
<!--SR:!2026-08-20,3,250-->

Broadcast Join适合什么场景？::一侧表较小且能够安全广播到各Executor时，可以减少大表Shuffle。
<!--SR:!2026-08-20,3,250-->

为什么不能随意使用collect()？::它会把结果拉到Driver，结果过大时可能造成Driver OOM。
<!--SR:!2026-08-20,3,250-->

为什么不能随意coalesce(1)？::它会把输出集中到一个Partition，降低并行度，可能造成单Task瓶颈或OOM。
<!--SR:!2026-08-21,3,250-->

AQE是什么？::Adaptive Query Execution，自适应查询执行，可以根据运行时数据调整Shuffle分区、Join策略并处理部分倾斜Join。

explain()中看到Exchange通常意味着什么？::通常表示发生了数据重新分区，往往对应Shuffle或Shuffle相关过程。
<!--SR:!2026-08-20,3,250-->

## 场景题

任务最后只剩少数Task运行很久，先检查什么？::先看Spark UI中各Task的数据量、Shuffle Read、Spill和运行时间，优先判断数据倾斜，也排查坏节点和超大分区。
<!--SR:!2026-08-20,3,250-->

Join后金额翻倍，优先检查什么？::检查Join前后行数、两侧Join Key是否唯一、是否发生多对多Join，以及聚合粒度和重复输入。

任务重跑后目标表重复，如何处理？::定义业务主键和批次日期，使用覆盖分区、MERGE、事务或临时表原子切换，并通过唯一性和金额对账验证。
<!--SR:!2026-08-21,3,250-->

## 英文口述卡

用英文解释Shuffle。::Shuffle is the process of redistributing data across partitions according to a partitioning rule. It can be expensive because it involves network transfer, disk I/O, serialization, and sorting.
<!--SR:!2026-08-19,1,210-->

用英文解释数据倾斜。::Data skew happens when a small number of keys receive a disproportionate amount of data, causing a few long-running tasks and stage stragglers.
<!--SR:!2026-08-20,3,250-->

用英文解释DataFrame。::A DataFrame is a distributed table with a schema. Spark can optimize its expressions and execution plan using Catalyst and other engine optimizations.
<!--SR:!2026-08-22,4,270-->
