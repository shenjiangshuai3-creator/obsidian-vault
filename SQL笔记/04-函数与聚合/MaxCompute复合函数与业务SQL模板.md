# MaxCompute 复合函数与业务 SQL 模板手册

> 说明：这里的“复合函数”不是 MaxCompute 官方单个函数名，而是多个函数、窗口语法、聚合语法组合成的业务 SQL 模板。它更适合数仓开发场景，比如取最新、去重、宽表聚合、字段清洗、差异核对、JSON 解析等。

> 阅读方式：每一节都按照“原始数据 → SQL 处理 → 处理结果”展开。表格中的数据是为了说明函数效果而设计的最小示例，不代表生产表中的真实数据。

## 1. 每个业务主键取最新一条

**适用场景**

ODS 表有多个分区或多条历史快照，需要按业务主键保留最新记录。例如销售达人表按 `id` 取最新一条。

**组合点**

`ROW_NUMBER + OVER + PARTITION BY + ORDER BY + NVL`

**SQL 示例**

```sql
WITH main_latest AS (
    SELECT *
    FROM (
        SELECT
            t.*,
            ROW_NUMBER() OVER (
                PARTITION BY id
                ORDER BY ds DESC, update_time DESC, create_time DESC
            ) AS rn
        FROM ods_sales_sales_influencer_new t
        WHERE ds <= '${bizdate}'
          AND id IS NOT NULL
          AND NVL(del_flag, 0) = 0
    ) a
    WHERE rn = 1
)
SELECT *
FROM main_latest;
```

**处理前：同一个达人存在多条历史记录**

| id | nickname | fans_count | ds | update_time |
|---:|---|---:|---|---|
| 1001 | 小王探店 | 8000 | 20260718 | 2026-07-18 10:00:00 |
| 1001 | 小王吃喝 | 8500 | 20260719 | 2026-07-19 09:00:00 |
| 1002 | 阿林美食 | 6000 | 20260719 | 2026-07-19 08:00:00 |

**处理后：每个 `id` 只保留排序第一的最新记录**

| id | nickname | fans_count | ds | rn |
|---:|---|---:|---|---:|
| 1001 | 小王吃喝 | 8500 | 20260719 | 1 |
| 1002 | 阿林美食 | 6000 | 20260719 | 1 |

`id=1001` 的旧记录被过滤，行数从 3 行变成 2 行。

**怎么理解**

- `PARTITION BY id`：每个达人 ID 单独分组。
- `ORDER BY ds DESC, update_time DESC`：每组内按最新分区、最新更新时间排序。
- `rn = 1`：每个 ID 只保留最新一条。

**注意**

如果后续关联字段是 `m.id = influencer_id`，主表就应该按 `id` 去重，不要按 `account` 去重。

## 2. 关系表按组合键去重

**适用场景**

关系表不是一行一个实体，而是一行一种关系。例如达人标签关系表，唯一粒度是“达人 + 标签”。

**组合点**

`ROW_NUMBER + PARTITION BY 多字段 + ORDER BY`

**SQL 示例**

```sql
WITH influencer_tag_dedup AS (
    SELECT *
    FROM (
        SELECT
            t.*,
            ROW_NUMBER() OVER (
                PARTITION BY influencer_id, tag_id
                ORDER BY ds DESC, update_time DESC, create_time DESC, id DESC
            ) AS rn
        FROM ods_sales_sales_influencer_tag t
        WHERE ds <= '${bizdate}'
          AND influencer_id IS NOT NULL
          AND tag_id IS NOT NULL
          AND NVL(del_flag, 0) = 0
    ) a
    WHERE rn = 1
)
SELECT *
FROM influencer_tag_dedup;
```

**处理前：同一达人和标签存在重复关系快照**

| id | influencer_id | tag_id | ds | update_time |
|---:|---:|---:|---|---|
| 501 | 1001 | 11 | 20260718 | 2026-07-18 10:00:00 |
| 508 | 1001 | 11 | 20260719 | 2026-07-19 10:00:00 |
| 509 | 1001 | 12 | 20260719 | 2026-07-19 11:00:00 |

**处理后：每个 `influencer_id + tag_id` 保留一条**

| id | influencer_id | tag_id | ds | rn |
|---:|---:|---:|---|---:|
| 508 | 1001 | 11 | 20260719 | 1 |
| 509 | 1001 | 12 | 20260719 | 1 |

标签 11 的旧关系被删除，但标签 11 和标签 12 都会保留。

**怎么理解**

- `influencer_id, tag_id` 表示一个达人绑定一个标签。
- 如果只按 `influencer_id` 去重，会导致一个达人只剩一个标签。
- 如果只按关系表 `id` 去重，可能保留重复标签关系。

## 3. 多个标签合并到一个字段

**适用场景**

宽表要求一行一个达人，但标签是一对多关系，需要把多个标签合并到一个字段里。

**组合点**

`GROUP BY + WM_CONCAT + CAST + NVL + COUNT`

**SQL 示例**

```sql
WITH influencer_tag_agg AS (
    SELECT
        it.influencer_id,
        COUNT(t.id) AS tag_count,
        WM_CONCAT(',', CAST(t.id AS STRING)) AS tag_ids,
        WM_CONCAT(',', t.name) AS tag_names,
        WM_CONCAT(',', NVL(t.description, '')) AS tag_descriptions
    FROM influencer_tag_dedup it
    LEFT JOIN tag_latest t
        ON it.tag_id = t.id
    GROUP BY it.influencer_id
)
SELECT *
FROM influencer_tag_agg;
```

**处理前：一位达人对应多行标签**

| influencer_id | tag_id | tag_name | description |
|---:|---:|---|---|
| 1001 | 11 | 美食 | 美食内容 |
| 1001 | 12 | 探店 | 到店体验 |
| 1001 | 13 | 本地生活 | NULL |
| 1002 | 11 | 美食 | 美食内容 |

**处理后：`GROUP BY` 将一位达人压缩为一行**

| influencer_id | tag_count | tag_names |
|---|---:|---|
| 1001 | 3 | 美食,探店,本地生活 |
| 1002 | 1 | 美食 |

行数从 4 行变成 2 行，`WM_CONCAT` 将同组内的多个标签名称拼成一个字符串。

**注意**

`WM_CONCAT` 是多行聚合拼接，`CONCAT` 是同一行内拼接。两者不是一类用法。

## 4. 指标汇总到达人粒度

**适用场景**

一个达人有多个视频，需要汇总成达人总表现，例如总 GMV、总播放、平均点赞。

**组合点**

`GROUP BY + SUM + COUNT DISTINCT + NVL + CASE WHEN + ROUND + CAST`

**SQL 示例**

```sql
WITH influencer_video_agg AS (
    SELECT
        r.influencer_id,
        COUNT(DISTINCT r.douyin_video_id) AS total_relation_video_cnt,
        COUNT(DISTINCT s.item_id) AS total_matched_syj_video_cnt,
        SUM(NVL(s.item_pay_gmv_all, 0)) AS total_item_pay_gmv_all,
        SUM(NVL(s.item_play_cnt, 0)) AS total_item_play_cnt,
        SUM(NVL(s.item_like_cnt, 0)) AS total_item_like_cnt,
        CASE
            WHEN COUNT(DISTINCT s.item_id) > 0
            THEN CAST(
                ROUND(
                    CAST(SUM(NVL(s.item_like_cnt, 0)) AS DECIMAL(38,18))
                    / COUNT(DISTINCT s.item_id),
                    0
                ) AS BIGINT
            )
            ELSE CAST(0 AS BIGINT)
        END AS avg_item_like_cnt
    FROM video_relation_dedup r
    LEFT JOIN syj_item_agg s
        ON r.douyin_video_id = s.item_id
    GROUP BY r.influencer_id
)
SELECT *
FROM influencer_video_agg;
```

**处理前：视频指标是一位达人多行**

| influencer_id | douyin_video_id | item_id | item_pay_gmv_all | item_play_cnt | item_like_cnt |
|---:|---|---|---:|---:|---:|
| 1001 | V001 | V001 | 1200 | 10000 | 500 |
| 1001 | V002 | V002 | 800 | 6000 | 300 |
| 1001 | V003 | NULL | NULL | NULL | NULL |
| 1002 | V004 | V004 | 500 | 4000 | 200 |

**处理后：汇总为一位达人一行**

| influencer_id | total_relation_video_cnt | total_matched_syj_video_cnt | total_item_pay_gmv_all | total_item_play_cnt | total_item_like_cnt | avg_item_like_cnt |
|---:|---:|---:|---:|---:|---:|---:|
| 1001 | 3 | 2 | 2000 | 16000 | 800 | 400 |
| 1002 | 1 | 1 | 500 | 4000 | 200 | 200 |

`1001` 关联了 3 个视频，但只有 2 个视频匹配到指标，所以平均点赞按 2 个已匹配视频计算：`800 / 2 = 400`。

**怎么理解**

- `SUM(NVL(x,0))`：空值按 0 汇总。
- `COUNT(DISTINCT s.item_id)`：实际匹配到指标的视频数。
- `CASE WHEN count > 0 THEN ... ELSE 0`：避免除以 0。
- `ROUND + CAST`：控制平均值小数位和目标字段类型。

## 5. TopN 排名筛选

**适用场景**

按 GMV、播放量、点赞数等指标筛选前 10 个达人。

**组合点**

`ROW_NUMBER/RANK/DENSE_RANK + OVER + ORDER BY`

**SQL 示例：全局 Top10**

```sql
WITH ranked AS (
    SELECT
        t.*,
        ROW_NUMBER() OVER (
            ORDER BY total_item_pay_gmv_all DESC
        ) AS rn
    FROM dws_sales_influencer_video_wide t
    WHERE ds = '${bizdate}'
)
SELECT *
FROM ranked
WHERE rn <= 10;
```

**处理前：达人尚未排名**

| id | platform | total_item_pay_gmv_all |
|---:|---|---:|
| 1001 | 抖音 | 2000 |
| 1002 | 抖音 | 3500 |
| 1003 | 抖音 | 3500 |
| 1004 | 小红书 | 1800 |

**处理后：以全局 Top3 为例**

| id | platform | total_item_pay_gmv_all | rn |
|---:|---|---:|---:|
| 1002 | 抖音 | 3500 | 1 |
| 1003 | 抖音 | 3500 | 2 |
| 1001 | 抖音 | 2000 | 3 |

`ROW_NUMBER` 即使遇到相同 GMV 也会分配不同序号。若排序条件完全相同，1002 和 1003 谁在前并不稳定，生产 SQL 应追加 `id` 作为排序兜底：`ORDER BY total_item_pay_gmv_all DESC, id ASC`。

**SQL 示例：每个平台 Top10**

```sql
WITH ranked AS (
    SELECT
        t.*,
        ROW_NUMBER() OVER (
            PARTITION BY platform
            ORDER BY total_item_pay_gmv_all DESC
        ) AS rn
    FROM dws_sales_influencer_video_wide t
    WHERE ds = '${bizdate}'
)
SELECT *
FROM ranked
WHERE rn <= 10;
```

**选择建议**

- `ROW_NUMBER`：强制每行一个排名，适合严格取前 N。
- `RANK`：相同分数同名次，但会跳号。
- `DENSE_RANK`：相同分数同名次，不跳号。

## 6. 字段标准化：编码转中文

**适用场景**

源表里 `status`、`gender`、`type`、`location` 是数字或编码，宽表需要展示中文含义。

**组合点**

`CASE WHEN + TRIM + CAST + NVL`

**SQL 示例**

```sql
SELECT
    id,
    CASE TRIM(CAST(gender AS STRING))
        WHEN '1' THEN '男'
        WHEN '2' THEN '女'
        WHEN '0' THEN '未知'
        ELSE '未知'
    END AS gender_name,
    CASE TRIM(CAST(type AS STRING))
        WHEN '1' THEN '普通达人'
        WHEN '2' THEN '车垂达人'
        ELSE '未知'
    END AS type_name,
    CASE TRIM(CAST(status AS STRING))
        WHEN 'active' THEN '活跃'
        WHEN 'inactive' THEN '非活跃'
        WHEN 'incomplete' THEN '信息不完整'
        WHEN 'parsing' THEN '解析中'
        WHEN 'invalided' THEN '失效'
        ELSE '未知'
    END AS status_name
FROM ods_sales_sales_influencer_new
WHERE ds <= '${bizdate}';
```

**处理前：源字段存储编码**

| id | gender | type | status |
|---:|---:|---:|---|
| 1001 | 1 | 1 | active |
| 1002 | 2 | 2 | inactive |
| 1003 | 9 | NULL | other |

**处理后：编码转换为业务可读中文**

| id | gender_name | type_name | status_name |
|---:|---|---|---|
| 1001 | 男 | 普通达人 | 活跃 |
| 1002 | 女 | 车垂达人 | 非活跃 |
| 1003 | 未知 | 未知 | 未知 |

已配置的编码按 `WHEN` 映射；无法识别的值由 `ELSE '未知'` 统一兜底。

**注意**

如果目标表字段还是 `BIGINT`，就不能把中文写回原字段。应该新建 `gender_name`、`type_name`、`status_name`，或者修改 DDL 字段类型为 `STRING`。

## 7. 字符串清洗与空值归一

**适用场景**

账号、昵称、URL 等字段有空格、空字符串、`null` 字符串，需要统一处理。

**组合点**

`TRIM + NULLIF + NVL + REGEXP_REPLACE`

**SQL 示例**

```sql
SELECT
    id,
    NVL(NULLIF(TRIM(account), ''), 'unknown') AS account_clean,
    NVL(NULLIF(TRIM(nickname), ''), '未知达人') AS nickname_clean,
    REGEXP_REPLACE(TRIM(personal_page_url), '\\s+', '') AS personal_page_url_clean
FROM ods_sales_sales_influencer_new
WHERE ds <= '${bizdate}';
```

**处理前：字符串中混有空格、空串和异常空白**

| id | account | nickname | personal_page_url |
|---:|---|---|---|
| 1001 | `  dy1001  ` | ` 小王探店 ` | `https://douyin.com/ user/1001` |
| 1002 | `<空字符串>` | `<空字符串>` | `https://douyin.com/user/1002` |
| 1003 | NULL | NULL | NULL |

**处理后：清洗并统一空值**

| id | account_clean | nickname_clean | personal_page_url_clean |
|---:|---|---|---|
| 1001 | dy1001 | 小王探店 | https://douyin.com/user/1001 |
| 1002 | unknown | 未知达人 | https://douyin.com/user/1002 |
| 1003 | unknown | 未知达人 | NULL |

`TRIM` 负责首尾空格，`NULLIF` 把空串转为 `NULL`，`NVL` 再写入默认值，正则负责删除 URL 内部空白。

**怎么理解**

- `TRIM(account)`：去掉前后空格。
- `NULLIF(x, '')`：空字符串转成 `NULL`。
- `NVL(x, 'unknown')`：`NULL` 兜底。
- `REGEXP_REPLACE`：用正则清洗异常字符。

## 8. 日期分区处理

**适用场景**

取昨天、上月、格式化业务日期、控制分区写入。

**组合点**

`TO_DATE + DATEADD + DATE_FORMAT + MAX_PT`

**SQL 示例：业务日期前一天**

```sql
SELECT DATE_FORMAT(
    DATEADD(TO_DATE('${bizdate}', 'yyyymmdd'), -1, 'dd'),
    'yyyymmdd'
) AS yesterday;
```

**SQL 示例：读取最新分区**

```sql
SELECT *
FROM ods_sales_sales_influencer_new
WHERE ds = MAX_PT('ods_sales_sales_influencer_new');
```

**SQL 示例：读取截至业务日期的历史分区**

```sql
SELECT *
FROM ods_sales_sales_influencer_new
WHERE ds <= '${bizdate}';
```

**处理前：调度参数和表分区**

| 对象 | 原始值 |
|---|---|
| `${bizdate}` | 20260720 |
| 表已有分区 | 20260718、20260719、20260720 |

**处理后：不同日期函数或条件的结果**

| 表达式或条件 | 结果 |
|---|---|
| `DATEADD(..., -1, 'dd')` 后格式化 | 20260719 |
| `MAX_PT('表名')` | 20260720 |
| `ds = MAX_PT('表名')` | 只读取 20260720 分区 |
| `ds <= '${bizdate}'` | 读取 20260718 至 20260720 的所有已有分区 |

日期函数改变的是日期值，分区条件决定的是扫描范围，两者用途不同。

**注意**

如果 ODS 表是增量分区，不要只用 `ds = MAX_PT(...)`，否则只能拿到最新一天增量。应使用 `ds <= '${bizdate}'` 后按主键取最新。

## 9. JSON 字段解析

**适用场景**

接口数据、飞书 API 返回、画像字段、标签字段常常是 JSON 字符串，需要提取字段落表。

**组合点**

`GET_JSON_OBJECT + JSON_TUPLE + CAST + NVL`

**SQL 示例：提取单个字段**

```sql
SELECT
    id,
    GET_JSON_OBJECT(json_col, '$.fields.project_name') AS project_name,
    CAST(GET_JSON_OBJECT(json_col, '$.fields.amount') AS DECIMAL(38,18)) AS amount
FROM raw_json_table
WHERE ds = '${bizdate}';
```

**SQL 示例：一次提取多个字段**

```sql
SELECT
    id,
    project_name,
    owner_name
FROM raw_json_table
LATERAL VIEW JSON_TUPLE(json_col, 'project_name', 'owner_name') jt
    AS project_name, owner_name
WHERE ds = '${bizdate}';
```

**处理前：业务字段封装在 JSON 字符串中**

| id | json_col |
|---:|---|
| 1 | `{"fields":{"project_name":"夏日探店","amount":"1280.50"}}` |
| 2 | `{"fields":{"project_name":"新品推广","amount":null}}` |

**处理后：JSON 路径被解析成普通列**

| id | project_name | amount |
|---:|---|---:|
| 1 | 夏日探店 | 1280.50 |
| 2 | 新品推广 | NULL |

`GET_JSON_OBJECT` 先得到字符串，再用 `CAST` 将金额转为 `DECIMAL(38,18)`，之后才能进行数值计算。

**注意**

JSON 路径返回的通常是字符串，写入数值字段前要显式 `CAST`。

## 10. 数组或字符串拆行

**适用场景**

一个字段里存多个标签、多个 ID，例如 `tag_names='美食,探店,本地生活'`，需要拆成多行。

**组合点**

`SPLIT + EXPLODE + LATERAL VIEW`

**SQL 示例**

```sql
SELECT
    influencer_id,
    tag_name
FROM dws_sales_influencer_video_wide
LATERAL VIEW EXPLODE(SPLIT(tag_names, ',')) e AS tag_name
WHERE ds = '${bizdate}';
```

**处理前：多个标签存放在同一个字段**

| influencer_id | tag_names |
|---:|---|
| 1001 | 美食,探店,本地生活 |
| 1002 | 汽车,测评 |

**处理后：数组中的每个元素展开为一行**

| influencer_id | tag_name |
|---|---|
| 1001 | 美食 |
| 1001 | 探店 |
| 1001 | 本地生活 |
| 1002 | 汽车 |
| 1002 | 测评 |

原来的 2 行被展开为 5 行。`SPLIT` 负责把字符串变成数组，`EXPLODE` 负责把数组元素变成多行。

## 11. 表数据差异核对

**适用场景**

核对 MaxCompute 表和 MySQL/PG 同步表是否一致，或者核对新旧宽表结果是否一致。

**组合点**

`FULL OUTER JOIN + COALESCE + NVL + CAST + CASE WHEN`

**SQL 示例：主键缺失核对**

```sql
WITH mc AS (
    SELECT *
    FROM (
        SELECT
            t.*,
            ROW_NUMBER() OVER (
                PARTITION BY id
                ORDER BY ds DESC, update_time DESC, create_time DESC
            ) AS rn
        FROM ods_sales_sales_influencer_new t
        WHERE ds <= '${bizdate}'
          AND id IS NOT NULL
    ) a
    WHERE rn = 1
),
mysql AS (
    SELECT *
    FROM tmp_mysql_sales_influencer
    WHERE id IS NOT NULL
)
SELECT
    CASE
        WHEN mc.id IS NULL THEN 'only_in_mysql'
        WHEN mysql.id IS NULL THEN 'only_in_maxcompute'
    END AS diff_type,
    COALESCE(CAST(mc.id AS STRING), CAST(mysql.id AS STRING)) AS id,
    mc.nickname AS mc_nickname,
    mysql.nickname AS mysql_nickname
FROM mc
FULL OUTER JOIN mysql
    ON mc.id = mysql.id
WHERE mc.id IS NULL
   OR mysql.id IS NULL;
```

**SQL 示例：字段值差异核对**

```sql
WITH mc AS (
    SELECT *
    FROM (
        SELECT
            t.*,
            ROW_NUMBER() OVER (
                PARTITION BY id
                ORDER BY ds DESC, update_time DESC, create_time DESC
            ) AS rn
        FROM ods_sales_sales_influencer_new t
        WHERE ds <= '${bizdate}'
          AND id IS NOT NULL
    ) a
    WHERE rn = 1
),
mysql AS (
    SELECT *
    FROM tmp_mysql_sales_influencer
    WHERE id IS NOT NULL
)
SELECT
    mc.id,
    CASE
        WHEN NVL(CAST(mc.nickname AS STRING), '') <> NVL(CAST(mysql.nickname AS STRING), '')
        THEN 'nickname'
    END AS diff_nickname,
    CASE
        WHEN NVL(CAST(mc.account AS STRING), '') <> NVL(CAST(mysql.account AS STRING), '')
        THEN 'account'
    END AS diff_account,
    CASE
        WHEN NVL(CAST(mc.fans_count AS STRING), '') <> NVL(CAST(mysql.fans_count AS STRING), '')
        THEN 'fans_count'
    END AS diff_fans_count
FROM mc
JOIN mysql
    ON mc.id = mysql.id
WHERE NVL(CAST(mc.nickname AS STRING), '') <> NVL(CAST(mysql.nickname AS STRING), '')
   OR NVL(CAST(mc.account AS STRING), '') <> NVL(CAST(mysql.account AS STRING), '')
   OR NVL(CAST(mc.fans_count AS STRING), '') <> NVL(CAST(mysql.fans_count AS STRING), '');
```

**处理前：两个系统各有三条数据**

MaxCompute：

| id | nickname | fans_count |
|---:|---|---:|
| 1001 | 小王探店 | 8500 |
| 1002 | 阿林美食 | 6000 |
| 1003 | 小赵汽车 | 9000 |

MySQL：

| id | nickname | fans_count |
|---:|---|---:|
| 1001 | 小王探店 | 8500 |
| 1002 | 阿林美食 | 6200 |
| 1004 | 小周旅行 | 7000 |

**处理后：只输出缺失或字段值不一致的数据**

| id | diff_type / diff_field | MaxCompute 值 | MySQL 值 |
|---:|---|---|---|
| 1002 | fans_count | 6000 | 6200 |
| 1003 | only_in_maxcompute | 存在 | 不存在 |
| 1004 | only_in_mysql | 不存在 | 存在 |

`id=1001` 两边完全一致，因此不会出现在差异结果中。

**注意**

比较不同系统字段时，建议先统一转成 `STRING`，避免类型差异导致语义错误。

## 12. 重复数据探查

**适用场景**

确认某个字段是否能作为主键，或者检查一个账号是否对应多个达人 ID。

**组合点**

`GROUP BY + COUNT DISTINCT + HAVING`

**SQL 示例：一个 account 对应多个 id**

```sql
SELECT
    account,
    COUNT(DISTINCT id) AS id_cnt,
    WM_CONCAT(',', CAST(id AS STRING)) AS id_list
FROM ods_sales_sales_influencer_new
WHERE ds <= '${bizdate}'
  AND account IS NOT NULL
  AND TRIM(account) <> ''
  AND NVL(del_flag, 0) = 0
GROUP BY account
HAVING COUNT(DISTINCT id) > 1
ORDER BY id_cnt DESC;
```

**处理前：账号明细中可能出现一对多**

| id | account |
|---:|---|
| 1001 | dy888 |
| 1002 | dy888 |
| 1003 | dy999 |
| 1003 | dy999 |

**处理后：只保留“一个账号对应多个不同 ID”的账号**

| account | id_cnt | id_list |
|---|---:|---|
| dy888 | 2 | 1001,1002 |

`dy999` 虽有重复行，但始终对应同一个 `id=1003`，所以 `COUNT(DISTINCT id)=1`，不会通过 `HAVING > 1`。

**怎么理解**

如果这个 SQL 有结果，说明 `account` 不能直接替代 `id` 作为销售达人主键。

## 13. 宽表建设：主表 + 关系表 + 指标表

**适用场景**

一行一个达人，主表来自销售达人，标签来自关系表，视频指标来自视频事实表。

**组合点**

`CTE + ROW_NUMBER 去重 + GROUP BY 聚合 + LEFT JOIN + INSERT OVERWRITE`

**SQL 示例**

```sql
INSERT OVERWRITE TABLE dws_sales_influencer_video_wide PARTITION (ds='${bizdate}')
WITH main_latest AS (
    SELECT *
    FROM (
        SELECT
            t.*,
            ROW_NUMBER() OVER (
                PARTITION BY id
                ORDER BY ds DESC, update_time DESC, create_time DESC
            ) AS rn
        FROM ods_sales_sales_influencer_new t
        WHERE ds <= '${bizdate}'
          AND id IS NOT NULL
          AND NVL(del_flag, 0) = 0
    ) a
    WHERE rn = 1
),
tag_agg AS (
    SELECT
        influencer_id,
        COUNT(tag_id) AS tag_count,
        WM_CONCAT(',', CAST(tag_id AS STRING)) AS tag_ids,
        WM_CONCAT(',', tag_name) AS tag_names
    FROM influencer_tag_detail
    GROUP BY influencer_id
),
video_agg AS (
    SELECT
        influencer_id,
        COUNT(DISTINCT douyin_video_id) AS total_video_cnt,
        SUM(NVL(item_pay_gmv_all, 0)) AS total_item_pay_gmv_all,
        SUM(NVL(item_play_cnt, 0)) AS total_item_play_cnt
    FROM influencer_video_detail
    GROUP BY influencer_id
)
SELECT
    m.id,
    m.nickname,
    m.account,
    m.fans_count,
    t.tag_count,
    t.tag_ids,
    t.tag_names,
    v.total_video_cnt,
    v.total_item_pay_gmv_all,
    v.total_item_play_cnt
FROM main_latest m
LEFT JOIN tag_agg t
    ON m.id = t.influencer_id
LEFT JOIN video_agg v
    ON m.id = v.influencer_id;
```

**处理前：三类数据的粒度不同**

销售达人主表 `main_latest`：

| id | nickname | account | fans_count |
|---:|---|---|---:|
| 1001 | 小王探店 | dy1001 | 8500 |
| 1002 | 阿林美食 | dy1002 | 6000 |

标签聚合表 `tag_agg`：

| influencer_id | tag_count | tag_names |
|---:|---:|---|
| 1001 | 2 | 美食,探店 |

视频聚合表 `video_agg`：

| influencer_id | total_video_cnt | total_item_pay_gmv_all | total_item_play_cnt |
|---:|---:|---:|---:|
| 1001 | 2 | 2000 | 16000 |
| 1003 | 1 | 500 | 4000 |

**处理后：以销售达人为主形成一人一行宽表**

| id | nickname | account | fans_count | tag_count | tag_names | total_video_cnt | total_item_pay_gmv_all | total_item_play_cnt |
|---:|---|---|---:|---:|---|---:|---:|---:|
| 1001 | 小王探店 | dy1001 | 8500 | 2 | 美食,探店 | 2 | 2000 | 16000 |
| 1002 | 阿林美食 | dy1002 | 6000 | NULL | NULL | NULL | NULL | NULL |

`1002` 没有标签和视频也会保留；`1003` 不在销售主表中，因此不会进入结果。这正是从 `main_latest` 出发使用 `LEFT JOIN` 的含义。

**怎么理解**

- `main_latest` 控制宽表主粒度：一行一个销售达人。
- `tag_agg` 把多标签聚合到达人粒度。
- `video_agg` 把多视频指标聚合到达人粒度。
- 最终用 `LEFT JOIN`，保证销售主表达人不丢。

## 14. 数据质量探查

**适用场景**

快速查看表的空值、重复、枚举分布、数值范围。

**组合点**

`COUNT + SUM(CASE WHEN) + COUNT DISTINCT + MIN + MAX`

**SQL 示例**

```sql
SELECT
    COUNT(1) AS row_cnt,
    COUNT(DISTINCT id) AS distinct_id_cnt,
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS null_id_cnt,
    SUM(CASE WHEN account IS NULL OR TRIM(account) = '' THEN 1 ELSE 0 END) AS empty_account_cnt,
    MIN(fans_count) AS min_fans_count,
    MAX(fans_count) AS max_fans_count,
    SUM(CASE WHEN NVL(del_flag, 0) = 0 THEN 1 ELSE 0 END) AS valid_cnt,
    SUM(CASE WHEN NVL(del_flag, 0) <> 0 THEN 1 ELSE 0 END) AS deleted_cnt
FROM ods_sales_sales_influencer_new
WHERE ds <= '${bizdate}';
```

**枚举分布**

```sql
SELECT
    status,
    COUNT(1) AS cnt
FROM ods_sales_sales_influencer_new
WHERE ds <= '${bizdate}'
GROUP BY status
ORDER BY cnt DESC;
```

**处理前：用 4 行样例数据做质量检查**

| id | account | fans_count | del_flag |
|---:|---|---:|---:|
| 1001 | dy1001 | 8000 | 0 |
| 1001 | dy1001 | 8500 | 0 |
| 1002 | `<空字符串>` | NULL | 0 |
| NULL | dy1003 | -10 | 1 |

**处理后：整张表被汇总成质量指标**

| row_cnt | distinct_id_cnt | null_id_cnt | empty_account_cnt | min_fans_count | max_fans_count | valid_cnt | deleted_cnt |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 4 | 2 | 1 | 1 | -10 | 8500 | 3 | 1 |

从结果可以快速发现：`id` 有重复和空值、账号有空串、粉丝数出现负数，后续应分别制定唯一性、完整性和范围规则。

## 15. 防止重复汇总：先按事实唯一键去重再聚合

**适用场景**

视频指标表里同一个视频可能有多个时间窗口或多个分区快照，如果直接汇总会重复计算。

**组合点**

`ROW_NUMBER + 事实唯一键 + GROUP BY 二次聚合`

**SQL 示例**

```sql
WITH syj_window_dedup AS (
    SELECT *
    FROM (
        SELECT
            t.*,
            ROW_NUMBER() OVER (
                PARTITION BY item_id, time_type, start_time, end_time
                ORDER BY ds DESC, update_time DESC, create_time DESC, id DESC
            ) AS rn
        FROM ods_xd_manage_data_syj_talent_video t
        WHERE ds <= '${bizdate}'
          AND item_id IS NOT NULL
          AND TRIM(item_id) <> ''
    ) a
    WHERE rn = 1
),
syj_item_agg AS (
    SELECT
        item_id,
        SUM(item_pay_gmv_all) AS item_pay_gmv_all,
        SUM(item_play_cnt) AS item_play_cnt,
        SUM(item_like_cnt) AS item_like_cnt
    FROM syj_window_dedup
    GROUP BY item_id
)
SELECT *
FROM syj_item_agg;
```

**处理前：同一统计窗口存在两个分区快照**

| item_id | time_type | start_time | end_time | ds | item_play_cnt | item_like_cnt | item_pay_gmv_all |
|---|---|---|---|---|---:|---:|---:|
| V001 | day | 2026-07-18 | 2026-07-18 | 20260718 | 100 | 10 | 50 |
| V001 | day | 2026-07-18 | 2026-07-18 | 20260719 | 120 | 12 | 60 |
| V001 | day | 2026-07-19 | 2026-07-19 | 20260719 | 80 | 8 | 40 |

如果直接 `GROUP BY item_id`，播放量会被错误汇总成 `100 + 120 + 80 = 300`。

**第一步处理后：同一窗口只保留最新快照**

| item_id | start_time | ds | item_play_cnt | item_like_cnt | item_pay_gmv_all |
|---|---|---|---:|---:|---:|
| V001 | 2026-07-18 | 20260719 | 120 | 12 | 60 |
| V001 | 2026-07-19 | 20260719 | 80 | 8 | 40 |

**第二步处理后：多个有效窗口汇总到视频粒度**

| item_id | item_play_cnt | item_like_cnt | item_pay_gmv_all |
|---|---:|---:|---:|
| V001 | 200 | 20 | 100 |

最终播放量是 `120 + 80 = 200`，旧快照中的 100 没有被重复累计。

**怎么理解**

第一层：同一个 `item_id + time_type + start_time + end_time` 只保留最新快照。  
第二层：再把同一个 `item_id` 的多个窗口汇总到视频粒度。

## 16. CASE WHEN 做条件聚合

**适用场景**

统计不同类型的数量，例如挂载 POI 锚点视频数、商品锚点视频数。

**组合点**

`SUM + CASE WHEN`

**SQL 示例**

```sql
SELECT
    influencer_id,
    SUM(CASE WHEN video_anchor = 1 THEN 1 ELSE 0 END) AS total_poi_anchor_video_cnt,
    SUM(CASE WHEN video_anchor = 2 THEN 1 ELSE 0 END) AS total_product_anchor_video_cnt,
    SUM(CASE WHEN item_pay_gmv_all > 0 THEN 1 ELSE 0 END) AS paid_video_cnt
FROM influencer_video_detail
GROUP BY influencer_id;
```

**处理前：每个视频有锚点类型和支付指标**

| influencer_id | video_id | video_anchor | item_pay_gmv_all |
|---:|---|---:|---:|
| 1001 | V001 | 1 | 100 |
| 1001 | V002 | 2 | 0 |
| 1001 | V003 | 1 | 50 |
| 1002 | V004 | 2 | 200 |

**处理后：条件先转换为 1/0，再按达人求和**

| influencer_id | total_poi_anchor_video_cnt | total_product_anchor_video_cnt | paid_video_cnt |
|---:|---:|---:|---:|
| 1001 | 2 | 1 | 2 |
| 1002 | 0 | 1 | 1 |

以 `1001` 为例，三个视频在“POI 锚点”条件下得到 `1、0、1`，求和后就是 2。

**怎么理解**

`CASE WHEN 条件 THEN 1 ELSE 0 END` 把条件是否满足转成 1/0，再用 `SUM` 计数。

## 17. 字段优先级合并

**适用场景**

多个来源都有同一字段，例如昵称、粉丝数、抖音号，需要按优先级选择非空值。

**组合点**

`COALESCE + NULLIF + TRIM + CAST`

**SQL 示例**

```sql
SELECT
    sales_influencer_id,
    COALESCE(
        NULLIF(TRIM(sales_nickname), ''),
        NULLIF(TRIM(xt_nickname), ''),
        NULLIF(TRIM(linke_nickname), ''),
        '未知达人'
    ) AS nickname,
    COALESCE(
        CAST(sales_fans_count AS BIGINT),
        CAST(xt_fans_count AS BIGINT),
        CAST(linke_fans_count AS BIGINT),
        0
    ) AS fans_count
FROM influencer_source_joined;
```

**处理前：三个来源的字段完整程度不同**

| sales_influencer_id | sales_nickname | xt_nickname | linke_nickname | sales_fans_count | xt_fans_count | linke_fans_count |
|---:|---|---|---|---:|---:|---:|
| 1001 | 小王探店 | 小王 | 王哥探店 | 8500 | 8400 | 8300 |
| 1002 | `<空字符串>` | 阿林美食 | 林哥 | NULL | 6000 | 5900 |
| 1003 | NULL | NULL | NULL | NULL | NULL | NULL |

**处理后：按销售 → 星图 → 林客 → 默认值的顺序取值**

| sales_influencer_id | nickname | fans_count | 命中的来源 |
|---:|---|---:|---|
| 1001 | 小王探店 | 8500 | 销售系统 |
| 1002 | 阿林美食 | 6000 | 星图系统 |
| 1003 | 未知达人 | 0 | 默认值 |

`COALESCE` 不会合并多个值，而是从左到右返回第一个非 `NULL` 值。

**注意**

`COALESCE` 会返回第一个非 `NULL` 的值。空字符串不是 `NULL`，所以最好先用 `NULLIF(TRIM(x), '')`。

## 18. 推荐学习顺序

1. 先掌握 `NVL`、`COALESCE`、`CAST`、`CASE WHEN`。
2. 再掌握 `ROW_NUMBER + PARTITION BY + ORDER BY`，这是 ODS 取最新最常用模板。
3. 然后掌握 `GROUP BY + SUM/COUNT/WM_CONCAT`，这是宽表聚合基础。
4. 接着掌握 `FULL OUTER JOIN + NVL + CAST`，用于数据核对。
5. 最后学 `JSON`、`EXPLODE`、`ARRAY/MAP/STRUCT`，处理飞书 API、画像、标签等复杂结构。
