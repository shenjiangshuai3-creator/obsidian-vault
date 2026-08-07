---
title: 达人舱智能体宽表 SQL 解析
aliases:
  - 达人舱智能体
  - 达人舱宽表
  - dws_sales_influencer_video_wide
created: 2026-08-04
updated: 2026-08-04
tags:
  - SQL
  - MaxCompute
  - DWS
  - 达人舱
  - 智能体
  - 达人
status: 已解析
target_table: dws_sales_influencer_video_wide
grain: 一行一个达人
---

# 达人舱智能体宽表 SQL 解析

> [!summary]
> 该脚本为达人舱智能体构建统一的达人画像宽表。它以达人主数据为骨架，补充标签、合作视频关系和生意经视频经营指标，最终形成“一行一个达人”的检索、筛选、排序和问答底表。

相关资料：

- [完整 SQL 源码](达人舱智能体-dws_sales_influencer_video_wide.sql)
- [[MaxCompute复合函数与业务SQL模板]]
- [[达人项目合作ER图完整版]]

## 1. 核心信息

| 项目     | 内容                                                         |
| ------ | ---------------------------------------------------------- |
| 目标表    | `dws_sales_influencer_video_wide`                          |
| 当前写入分区 | `ds = '20260717'`                                          |
| 数据粒度   | 一行一个达人，主键语义为 `id`                                          |
| 主体用途   | 达人舱智能体的达人召回、条件筛选、排序推荐、经营分析和结果解释                            |
| 主表     | `ods_sales_sales_influencer_final`                         |
| 标签来源   | `ods_sales_sales_influencer_tag` + `ods_sales_tag_final`   |
| 视频关系来源 | `ods_sales_sales_influencer_coop_project_influencer_video` |
| 视频指标来源 | `ods_xd_manage_data_syj_talent_video`                      |
| 数据读取范围 | 各源表基本使用 `ds > '20260501'`                                  |
| 写入方式   | `INSERT OVERWRITE` 覆盖目标分区                                  |

## 2. 数据血缘

```mermaid
flowchart LR
    A["ods_sales_sales_influencer_final<br/>达人主数据"] --> M["主表最新有效记录<br/>一行一个达人"]

    B["ods_sales_sales_influencer_tag<br/>达人-标签关系"] --> T["关系去重"]
    C["ods_sales_tag_final<br/>标签定义"] --> T
    T --> TC["标签标准化、同名去重<br/>短标签包含判断、标签聚合"]

    D["ods_sales_sales_influencer_coop_project_influencer_video<br/>达人-项目-视频关系"] --> V["视频关系去重"]
    E["ods_xd_manage_data_syj_talent_video<br/>生意经视频指标"] --> S["时间窗口去重<br/>按 item_id 聚合"]
    V --> VA["按达人聚合视频指标"]
    S --> VA

    M --> J["LEFT JOIN"]
    TC --> J
    VA --> J
    J --> O["dws_sales_influencer_video_wide<br/>一行一个达人"]
```

## 3. 源表职责

| 源表                                                         | 业务角色      | 关联键                               | 主要处理                  |
| ---------------------------------------------------------- | --------- | --------------------------------- | --------------------- |
| `ods_sales_sales_influencer_final`                         | 达人基础画像主表  | `id`                              | 按达人取最新记录，过滤无账号和删除数据   |
| `ods_sales_sales_influencer_tag`                           | 达人与标签关系表  | `influencer_id + tag_id`          | 按关系业务键去重              |
| `ods_sales_tag_final`                                      | 标签定义表     | `id = tag_id`                     | 获取标签名称、描述、状态和审计字段     |
| `ods_sales_sales_influencer_coop_project_influencer_video` | 达人与合作视频关系 | `influencer_id + douyin_video_id` | 去重后计算视频数、项目数、素材数和锚点类型 |
| `ods_xd_manage_data_syj_talent_video`                      | 生意经视频经营指标 | `item_id = douyin_video_id`       | 窗口级去重后按视频汇总，再按达人汇总    |

## 4. 主表处理逻辑

### 4.1 达人最新记录

去重键：

```sql
PARTITION BY t.id
ORDER BY t.ds DESC, t.update_time DESC, t.create_time DESC
```

保留条件：

- `id IS NOT NULL`
- `account IS NOT NULL`
- `TRIM(account) <> ''`
- `NVL(del_flag, 0) = 0`
- 个人主页 URL 非空字符串，或者为 `NULL`

最终以主表 `m` 为驱动表，标签和视频数据都使用 `LEFT JOIN`，因此没有标签或视频指标的达人仍然保留。

### 4.2 枚举值中文化

| 字段 | 原值 | 输出值 |
|---|---|---|
| `status` | `active` / `0` | 活跃 |
| `status` | `inactive` / `1` | 非活跃 |
| `status` | `incomplete` / `2` | 信息不完整 |
| `status` | `parsing` / `3` | 解析中 |
| `status` | `invalided` / `4` | 失效 |
| `gender` | `1` | 男 |
| `gender` | `2` | 女 |
| `gender` | `0` | 未知 |
| `type` | `1` | 普通达人 |
| `type` | `2` | 车垂达人 |

### 4.3 地区转换

`location` 将 31 个省级行政区编码转换为中文名称。

兜底规则：

- `NULL`、空字符串或未匹配的纯数字编码输出“未知”。
- 非数字文本原样保留。

### 4.4 合作次数清洗

以下值统一转换为 `NULL`：

- `NULL`
- 空字符串
- `\\N`
- `nan`，忽略大小写

其他值转换为 `BIGINT`。

## 5. 标签处理逻辑

### 5.1 关系和标签版本去重

达人标签关系按以下规则取最新记录：

```sql
PARTITION BY influencer_id, tag_id
ORDER BY ds DESC, update_time DESC, create_time DESC, id DESC
```

标签定义按以下规则取最新记录：

```sql
PARTITION BY id
ORDER BY ds DESC, update_time DESC, create_time DESC
```

### 5.2 标签名称标准化

当前包含两项标准化规则：

```text
vlgo -> vlog
Vlog -> vlog
```

实现逻辑：

```sql
REPLACE(
    REPLACE(TRIM(tag_name), 'vlgo', 'vlog'),
    'Vlog',
    'vlog'
)
```

### 5.3 同名标签去重

标准化后，同一达人下相同 `tag_name` 只保留一条：

```sql
PARTITION BY influencer_id, tag_name
ORDER BY tag_id ASC, relation_id ASC
```

因此不同标签 ID 只要名称一致，也会被视为同一个标签。

### 5.4 短标签包含判断

同一达人下，如果短标签是长标签的子串，只保留更长的标签。

示例：

```text
二次元,二次元真人 -> 二次元真人
汽车,汽车测评     -> 汽车测评
美食,旅行         -> 两者都保留
```

核心判断：

```sql
LENGTH(short_tag.tag_name) < LENGTH(longer_tag.tag_name)
AND INSTR(longer_tag.tag_name, short_tag.tag_name) > 0
```

### 5.5 “其他”标签规则

只要保留后的任意标签名称包含“其他”，聚合字段 `tag_names` 输出空字符串：

```sql
CASE
    WHEN MAX(
        CASE
            WHEN INSTR(tag_name, '其他') > 0 THEN 1
            ELSE 0
        END
    ) = 1
    THEN ''
    ELSE WM_CONCAT(',', tag_name)
END
```

> [!warning]
> 该规则只清空 `tag_names`。当前脚本仍会保留 `tag_count`、`tag_ids`、标签审计字段以及 `tag_name_1` 到 `tag_name_10`。智能体使用标签时需要明确优先读取哪个字段。

### 5.6 标签拆列

清洗后的标签按以下顺序编号：

```sql
ORDER BY tag_id ASC, relation_id ASC
```

输出：

- `tag_name_1`
- `tag_name_2`
- ...
- `tag_name_10`

超过 10 个的标签不会进入拆列字段，但完整集合仍可通过 `tag_names` 获取，前提是没有触发“其他”置空规则。

## 6. 视频指标处理逻辑

### 6.1 达人视频关系去重

去重键：

```sql
PARTITION BY influencer_id, douyin_video_id
ORDER BY ds DESC, update_time DESC, create_time DESC, id DESC
```

过滤条件：

- 达人 ID 非空
- 抖音视频 ID 非空
- `del_flag = 0`

### 6.2 生意经窗口数据去重

去重键：

```sql
PARTITION BY item_id, time_type, start_time, end_time
ORDER BY ds DESC, update_time DESC, create_time DESC, id DESC
```

去重后先按 `item_id` 汇总不同时间窗口，再通过：

```sql
douyin_video_id = item_id
```

关联达人视频关系。

### 6.3 达人级计数指标

| 字段 | 口径 |
|---|---|
| `total_relation_video_cnt` | 达人关联的去重视频数 |
| `total_matched_syj_video_cnt` | 能匹配到生意经指标的视频数 |
| `total_project_cnt` | 去重合作项目数 |
| `total_material_cnt` | 去重素材数 |
| `total_poi_anchor_video_cnt` | `video_anchor = 1` 的关系记录数 |
| `total_product_anchor_video_cnt` | `video_anchor = 2` 的关系记录数 |

### 6.4 达人级经营汇总指标

主要包括：

- GMV：直接成交、间接成交、总成交、核销、退款
- 流量：播放量、有效播放量、播放时长
- 互动：评论、点赞、有效点赞、收藏、有效收藏、分享、有效分享
- 转化：成交券数、核销券数、退款券数
- 佣金：预估佣金
- 其他：千次播放成交金额、视频时长、Top1 商品价格

### 6.5 平均指标公式

平均评论数：

```text
ROUND(评论数汇总 / 匹配到生意经的视频数, 0)
```

平均点赞数：

```text
ROUND(点赞数汇总 / 匹配到生意经的视频数, 0)
```

平均收藏数：

```text
ROUND(收藏数汇总 / 匹配到生意经的视频数, 0)
```

平均播放时长：

```text
ROUND(播放时长汇总 / 匹配到生意经的视频数, 0)
```

分母为 `COUNT(DISTINCT syj_agg.item_id)`，没有匹配视频时输出 0。

## 7. 输出字段分组

### 7.1 达人身份

- `id`
- `nickname`
- `account`
- `uid`
- `platform`
- `personal_page_url`
- `avatar`

### 7.2 达人画像

- 地区、性别、状态、达人类型
- 粉丝数、获赞数、简介
- 达人等级、所属机构
- 账号类目、合作类目偏好、可分发平台
- 内容特色、合作品牌、合作客户、合作次数

### 7.3 商务价格

- `star_map_price`
- `star_map_twenty_price`
- `star_map_sixty_price`
- `discount_price`
- `base_price`
- `rebate_rate`

### 7.4 标签体系

- 标签数量和聚合名称
- 标签 ID、描述、状态和审计字段
- 标签关系审计字段
- `tag_name_1` 到 `tag_name_10`

### 7.5 视频经营指标

- 视频、项目、素材和锚点计数
- GMV、播放、互动、核销、退款、佣金指标
- 评论、点赞、收藏和播放时长平均值

## 8. 达人舱智能体使用方式

### 8.1 典型问题和字段映射

| 用户问题 | 主要字段 |
|---|---|
| 找山东的汽车类达人 | `location`、`tag_names`、`tag_name_1..10` |
| 找粉丝数超过 10 万的达人 | `fans_count` |
| 找视频成交表现最好的达人 | `total_item_pay_gmv_all` |
| 找互动表现高的达人 | `avg_item_like_cnt`、`avg_item_comment_cnt`、`avg_item_favourite_cnt` |
| 找有探店或美食标签的达人 | 标签字段 |
| 找合作次数较多的达人 | `cooperation_count` |
| 找星图价格在预算内的达人 | 星图价格和优惠价字段 |
| 判断达人视频数据是否完整 | `total_relation_video_cnt` 与 `total_matched_syj_video_cnt` |
| 比较达人的核销和退款表现 | 核销、退款金额及券数字段 |

### 8.2 推荐排序思路

达人召回后可以按业务目标组合排序：

```text
内容影响力：粉丝数 + 获赞数 + 播放量
互动质量：平均点赞 + 平均评论 + 平均收藏
交易能力：总成交 GMV + 核销 GMV - 退款 GMV
合作适配：标签匹配 + 类目偏好 + 历史合作次数
成本约束：星图价格 + 优惠价 + 底价
```

智能体不应只用单一指标判断达人质量，应同时展示指标值和口径。

## 9. 当前脚本的重要风险

### 9.1 历史分区可能使用未来数据

目标写入分区固定为：

```text
20260717
```

但源表条件是：

```sql
ds > '20260501'
```

没有设置上界。后续重跑历史分区时，可能读取 2026-07-17 之后的数据，导致历史结果发生变化。

建议改为：

```sql
ds <= '${bizdate}'
```

或者：

```sql
ds > '20260501'
AND ds <= '20260717'
```

### 9.2 软删除记录的处理顺序

当前逻辑先过滤：

```sql
NVL(del_flag, 0) = 0
```

再执行 `ROW_NUMBER()`。如果某业务记录的最新版本已删除，旧的未删除版本仍可能被选中。

如果需要体现最新真实状态，应先对全部版本排名，再在 `rn = 1` 后过滤 `del_flag = 0`。

### 9.3 标签并行聚合顺序

`tag_ids`、`tag_names`、标签描述和审计字段分别使用 `WM_CONCAT`，没有显式排序保证。

不要默认认为这些逗号分隔字段的第 N 项一定互相对应。若智能体需要标签级审计信息，优先读取关系明细表，或改为结构化数组。

### 9.4 “其他”规则存在字段不一致

触发“其他”规则时，仅 `tag_names` 为空，但拆列标签和标签数量仍有值。

智能体建议：

1. 若以 `tag_names` 为唯一标签入口，则空值代表不参与标签召回。
2. 若使用 `tag_name_1..10`，需要同步明确是否也应屏蔽“其他”标签。
3. 不要同时使用两套互相矛盾的判断。

### 9.5 指标重复累计风险

生意经数据先按 `item_id` 聚合多个时间窗口。如果窗口之间存在重叠，直接求和可能重复累计。

需要确认 `time_type + start_time + end_time` 是否为互斥窗口，还是同一视频的不同统计周期。

## 10. 数据质量验证 SQL

### 10.1 检查一行一个达人

```sql
SELECT
    id,
    COUNT(*) AS row_cnt
FROM dws_sales_influencer_video_wide
WHERE ds = '20260717'
GROUP BY id
HAVING COUNT(*) > 1;
```

预期无结果。

### 10.2 检查主键和账号

```sql
SELECT
    COUNT(*) AS total_cnt,
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS null_id_cnt,
    SUM(CASE WHEN account IS NULL OR TRIM(account) = '' THEN 1 ELSE 0 END)
        AS empty_account_cnt
FROM dws_sales_influencer_video_wide
WHERE ds = '20260717';
```

### 10.3 检查标签标准化

```sql
SELECT
    id,
    tag_names
FROM dws_sales_influencer_video_wide
WHERE ds = '20260717'
  AND (
      INSTR(tag_names, 'vlgo') > 0
      OR INSTR(tag_names, 'Vlog') > 0
  );
```

预期无结果。

### 10.4 检查“其他”规则

```sql
SELECT
    id,
    tag_names,
    tag_name_1,
    tag_name_2,
    tag_name_3
FROM dws_sales_influencer_video_wide
WHERE ds = '20260717'
  AND INSTR(tag_names, '其他') > 0;
```

预期无结果。

### 10.5 检查视频匹配率

```sql
SELECT
    SUM(total_relation_video_cnt) AS relation_video_cnt,
    SUM(total_matched_syj_video_cnt) AS matched_video_cnt,
    CASE
        WHEN SUM(total_relation_video_cnt) = 0 THEN 0
        ELSE ROUND(
            SUM(total_matched_syj_video_cnt)
            / SUM(total_relation_video_cnt),
            4
        )
    END AS matched_rate
FROM dws_sales_influencer_video_wide
WHERE ds = '20260717';
```

### 10.6 检查负数指标

```sql
SELECT *
FROM dws_sales_influencer_video_wide
WHERE ds = '20260717'
  AND (
      total_item_play_cnt < 0
      OR total_item_pay_gmv_all < 0
      OR total_item_like_cnt < 0
      OR total_item_comment_cnt < 0
  )
LIMIT 100;
```

## 11. 维护清单

每次修改脚本时检查：

- [ ] 目标分区是否改成调度参数
- [ ] 源表分区是否设置上界
- [ ] 主表是否仍保持一行一个达人
- [ ] 标签标准化规则是否同步到长短标签比较两侧
- [ ] “其他”标签规则是否符合智能体召回需求
- [ ] 标签拆列数量是否足够
- [ ] 视频时间窗口是否会重复累计
- [ ] 新增指标是否同步到智能体字段说明
- [ ] 目标表字段顺序是否与 DDL 一致
- [ ] 上线前是否执行数据质量检查

## 12. 一句话口径

> `dws_sales_influencer_video_wide` 是达人舱智能体的一人一行画像宽表，将达人基础属性、商务信息、清洗标签、合作视频关系和视频经营指标合并到统一数据模型中。

