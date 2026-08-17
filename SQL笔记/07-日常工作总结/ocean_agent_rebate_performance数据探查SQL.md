---
tags:
  - SQL
  - PostgreSQL
  - 数据探查
  - 数据质量
aliases:
  - ocean_agent_rebate_performance数据探查
---

# ocean_agent_rebate_performance 数据探查 SQL

## 一、探查对象

- 数据库：PostgreSQL
- 表名：`public.ocean_agent_rebate_performance`
- 表类型：代理商返点业绩明细事实表
- 主键：`id`
- 主要时间字段：`sync_year`、`sync_month`、`sync_quarter`、`create_time`
- 主要金额字段：`prepay_cost`、`credit_cost`、`performance_cost`、`auction_basic_rebate`、`brand_basic_rebate`

## 二、探查顺序

> 先看量，再定粒度；再看空和重，最后看分布与金额。

推荐执行顺序：

1. 查看样例数据
2. 检查数据规模和时间范围
3. 检查各同步月份的数据量
4. 检查关键字段空值率
5. 检查业务字段组合重复
6. 检查分类字段分布
7. 检查金额异常
8. 检查 ID 与名称的一致性

---

## 1. 查看样例数据

目的：直观判断每一行代表代理商、客户、广告主、项目、排期还是合同。

```sql
SELECT
    id,
    agent_id,
    sync_year,
    sync_month,
    stat_year,
    stat_quarter,
    stat_month,
    agent_company_name,
    client_company_name,
    advertiser_id,
    project_no,
    contract_no,
    prepay_cost,
    credit_cost,
    performance_cost,
    auction_basic_rebate,
    brand_basic_rebate,
    create_time
FROM public.ocean_agent_rebate_performance
ORDER BY id DESC
LIMIT 100;
```

## 2. 数据规模和时间范围

目的：确认总行数、核心业务对象数量，以及数据进入数据库的时间范围。

```sql
SELECT
    COUNT(*) AS row_count,
    COUNT(DISTINCT agent_id) AS agent_count,
    COUNT(DISTINCT client_id) AS client_count,
    COUNT(DISTINCT advertiser_id) AS advertiser_count,
    COUNT(DISTINCT project_no) AS project_count,
    COUNT(DISTINCT contract_no) AS contract_count,
    MIN(create_time) AS earliest_create_time,
    MAX(create_time) AS latest_create_time
FROM public.ocean_agent_rebate_performance;
```

## 3. 查看同步月份的数据量

目的：检查月份是否连续，以及某个月的数据量或金额是否突然变化。

```sql
SELECT
    sync_year,
    sync_month,
    COUNT(*) AS row_count,
    COUNT(DISTINCT agent_id) AS agent_count,
    COUNT(DISTINCT advertiser_id) AS advertiser_count,
    ROUND(SUM(performance_cost), 2) AS performance_cost
FROM public.ocean_agent_rebate_performance
GROUP BY
    sync_year,
    sync_month
ORDER BY
    sync_year,
    sync_month;
```

## 4. 检查同步年月异常

目的：找出不合理的年份、月份以及月份空值。

```sql
SELECT
    sync_year,
    sync_month,
    COUNT(*) AS row_count
FROM public.ocean_agent_rebate_performance
WHERE sync_year < 2000
   OR sync_year > EXTRACT(YEAR FROM CURRENT_DATE) + 1
   OR sync_month NOT BETWEEN 1 AND 12
   OR sync_month IS NULL
GROUP BY
    sync_year,
    sync_month
ORDER BY
    sync_year,
    sync_month;
```

注意：`sync_month` 在 DDL 中允许为 `NULL`，但仍需确认业务上是否允许。

## 5. 检查主键重复

目的：验证 `id` 是否唯一。由于表上已有主键约束，正常情况下应返回 0 行。

```sql
SELECT
    id,
    COUNT(*) AS duplicate_count
FROM public.ocean_agent_rebate_performance
GROUP BY id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
LIMIT 100;
```

## 6. 探查业务粒度是否重复

目的：检查相同代理商、月份、广告主、项目、排期和合同是否出现多行。

```sql
SELECT
    agent_id,
    sync_year,
    sync_month,
    advertiser_id,
    project_no,
    schedule_id,
    contract_no,
    COUNT(*) AS duplicate_count,
    ROUND(SUM(performance_cost), 2) AS performance_cost
FROM public.ocean_agent_rebate_performance
GROUP BY
    agent_id,
    sync_year,
    sync_month,
    advertiser_id,
    project_no,
    schedule_id,
    contract_no
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
LIMIT 100;
```

这里查出的“重复”不一定是错误。如果业务上允许同一组合对应不同意向、投资项目或产品，还要继续加入以下字段验证粒度：

- `intention_no`
- `investment_project_no`
- `ad_product_name`
- `business_type_name`
- `cost_source_name`

## 7. 检查关键字段空值率

目的：同时查看关键字段的空值数量和空值比例。

```sql
SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (WHERE sync_month IS NULL) AS sync_month_nulls,
    COUNT(*) FILTER (WHERE agent_company_id IS NULL) AS agent_company_id_nulls,
    COUNT(*) FILTER (WHERE client_id IS NULL) AS client_id_nulls,
    COUNT(*) FILTER (WHERE advertiser_id IS NULL) AS advertiser_id_nulls,
    COUNT(*) FILTER (WHERE project_no IS NULL) AS project_no_nulls,
    COUNT(*) FILTER (WHERE contract_no IS NULL) AS contract_no_nulls,
    COUNT(*) FILTER (WHERE performance_cost IS NULL) AS performance_cost_nulls,

    ROUND(
        100.0 * COUNT(*) FILTER (WHERE advertiser_id IS NULL)
        / NULLIF(COUNT(*), 0),
        2
    ) AS advertiser_id_null_pct,

    ROUND(
        100.0 * COUNT(*) FILTER (WHERE performance_cost IS NULL)
        / NULLIF(COUNT(*), 0),
        2
    ) AS performance_cost_null_pct
FROM public.ocean_agent_rebate_performance;
```

`NULLIF(COUNT(*), 0)` 用于避免表中没有数据时发生除以 0 错误。

## 8. 查看分类字段取值分布

目的：观察业务类型的取值、数据量和业绩金额。

```sql
SELECT
    business_type_name,
    COUNT(*) AS row_count,
    ROUND(SUM(performance_cost), 2) AS performance_cost
FROM public.ocean_agent_rebate_performance
GROUP BY business_type_name
ORDER BY row_count DESC
LIMIT 100;
```

可以把 `business_type_name` 替换成以下字段，逐个探查：

```text
ad_type_name
ad_product_name
cost_source_name
is_special_client
is_exclude_rebate
rebate_policy_type
violation_type
operation_tag
industry_l1_name
industry_l2_name
```

重点观察：

- 是否存在空值和空字符串
- 是否存在大小写不同但含义相同的值
- 是否存在首尾空格
- 是否出现无法解释的新枚举值

## 9. 检查空字符串和首尾空格

```sql
SELECT
    business_type_name,
    COUNT(*) AS row_count
FROM public.ocean_agent_rebate_performance
WHERE business_type_name IS NOT NULL
  AND (
      BTRIM(business_type_name) = ''
      OR business_type_name <> BTRIM(business_type_name)
  )
GROUP BY business_type_name
ORDER BY row_count DESC
LIMIT 100;
```

需要区分：

- `business_type_name IS NULL`：没有值
- `business_type_name = ''`：有值，但内容是空字符串

## 10. 检查金额质量

目的：统计负数金额，以及所有成本都为 0 的记录。

```sql
SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (WHERE prepay_cost < 0) AS negative_prepay_count,
    COUNT(*) FILTER (WHERE credit_cost < 0) AS negative_credit_count,
    COUNT(*) FILTER (WHERE performance_cost < 0) AS negative_performance_count,
    COUNT(*) FILTER (WHERE auction_basic_rebate < 0) AS negative_auction_rebate_count,
    COUNT(*) FILTER (WHERE brand_basic_rebate < 0) AS negative_brand_rebate_count,

    COUNT(*) FILTER (
        WHERE COALESCE(prepay_cost, 0) = 0
          AND COALESCE(credit_cost, 0) = 0
          AND COALESCE(performance_cost, 0) = 0
    ) AS all_cost_zero_count
FROM public.ocean_agent_rebate_performance;
```

注意：负数不一定是错误，也可能表示退款、冲销或财务调整，需要结合业务口径判断。

## 11. 查看金额统计特征

目的：通过最小值、平均值、中位数、P95、P99 和最大值判断金额分布及极端值。

```sql
SELECT
    ROUND(MIN(performance_cost), 2) AS min_cost,
    ROUND(AVG(performance_cost), 2) AS avg_cost,
    ROUND(MAX(performance_cost), 2) AS max_cost,
    ROUND(
        PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY performance_cost)::numeric,
        2
    ) AS median_cost,
    ROUND(
        PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY performance_cost)::numeric,
        2
    ) AS p95_cost,
    ROUND(
        PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY performance_cost)::numeric,
        2
    ) AS p99_cost
FROM public.ocean_agent_rebate_performance
WHERE performance_cost IS NOT NULL;
```

如果最大值远高于 P99，应继续查看这些极端金额对应的业务明细。

## 12. 查看业绩金额最高的明细

```sql
SELECT
    id,
    sync_year,
    sync_month,
    agent_company_name,
    client_company_name,
    advertiser_name,
    project_name,
    contract_no,
    prepay_cost,
    credit_cost,
    performance_cost,
    auction_basic_rebate,
    brand_basic_rebate
FROM public.ocean_agent_rebate_performance
WHERE performance_cost IS NOT NULL
ORDER BY performance_cost DESC
LIMIT 100;
```

## 13. 检查同一个 ID 是否对应多个名称

目的：检查代理商公司 ID 与公司名称是否保持一对一。

```sql
SELECT
    agent_company_id,
    COUNT(DISTINCT agent_company_name) AS name_count,
    STRING_AGG(
        DISTINCT agent_company_name,
        ' | ' ORDER BY agent_company_name
    ) AS company_names
FROM public.ocean_agent_rebate_performance
WHERE agent_company_id IS NOT NULL
GROUP BY agent_company_id
HAVING COUNT(DISTINCT agent_company_name) > 1
ORDER BY name_count DESC
LIMIT 100;
```

出现一个 ID 对应多个名称时，可能的原因包括：

- 公司曾经改名
- 同一公司同时存在全称和简称
- 名称包含首尾空格
- 历史数据没有统一
- ID 与名称映射错误

## 14. 检查排除返点记录是否仍产生返点金额

```sql
SELECT
    is_exclude_rebate,
    exclude_rebate_reason,
    COUNT(*) AS row_count,
    ROUND(SUM(auction_basic_rebate), 2) AS auction_rebate,
    ROUND(SUM(brand_basic_rebate), 2) AS brand_rebate
FROM public.ocean_agent_rebate_performance
GROUP BY
    is_exclude_rebate,
    exclude_rebate_reason
ORDER BY row_count DESC
LIMIT 100;
```

需要向业务确认的问题：

> 被标记为排除返点的数据，其竞价基础返点和品牌基础返点是否应该为 0？

## 15. 代理商月度汇总

目的：从代理商月度粒度检查明细量、广告主数、项目数及金额汇总。

```sql
SELECT
    sync_year,
    sync_month,
    agent_id,
    agent_company_name,
    COUNT(*) AS detail_count,
    COUNT(DISTINCT advertiser_id) AS advertiser_count,
    COUNT(DISTINCT project_no) AS project_count,
    ROUND(SUM(prepay_cost), 2) AS prepay_cost,
    ROUND(SUM(credit_cost), 2) AS credit_cost,
    ROUND(SUM(performance_cost), 2) AS performance_cost,
    ROUND(SUM(auction_basic_rebate), 2) AS auction_basic_rebate,
    ROUND(SUM(brand_basic_rebate), 2) AS brand_basic_rebate
FROM public.ocean_agent_rebate_performance
GROUP BY
    sync_year,
    sync_month,
    agent_id,
    agent_company_name
ORDER BY
    sync_year,
    sync_month,
    performance_cost DESC
LIMIT 100;
```

---

## 三、探查结果记录模板

执行 SQL 后，可以在这里记录结论：

### 1. 数据粒度

- 初步粒度：
- 最终确认粒度：
- 能否唯一标识一行业务数据的字段组合：

### 2. 数据范围

- 总行数：
- 最早同步月份：
- 最晚同步月份：
- 是否存在月份断档：

### 3. 数据质量问题

- 关键字段空值：
- 业务字段组合重复：
- 非法年月：
- 枚举脏值：
- 金额异常：
- ID 与名称不一致：

### 4. 待业务确认

- 负数金额表示什么：
- 排除返点记录是否允许存在返点金额：
- 同一业务字段组合出现多行的原因：
- `sync_*` 和 `stat_*` 两套时间字段的口径区别：

## 四、核心记忆

数据探查不能只检查主键是否重复，还要确定业务粒度：

```text
主键唯一 != 业务数据不重复
```

金额出现负数或业务键出现多行，也不能立即判断为错误：

```text
先发现异常，再结合业务口径判断异常是否合理
```
