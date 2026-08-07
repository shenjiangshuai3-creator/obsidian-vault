# MaxCompute 内建函数学习手册

来源：阿里云 MaxCompute 官方文档“内建函数概述”及其函数分类页面。

官方入口：https://help.aliyun.com/zh/maxcompute/user-guide/overview

说明：本文档按学习用途整理。每个函数分类先使用一组源数据展示处理前后变化，再保留该分类的完整函数与典型 SQL 清单。复杂类型、JSON、HLL、加密、网络等函数可能受项目版本、数据类型开关或权限影响，生产使用前建议结合官方页面和 DataWorks 实际执行结果确认。

## 使用前注意

- 如果用到 `ARRAY`、`MAP`、`STRUCT`、`JSON`、`TIMESTAMP`、`VARCHAR`、`BINARY` 等 2.0 类型，建议先确认项目是否开启 `odps.sql.type.system.odps2=true`。
- `CONCAT` 是同一行拼接，`WM_CONCAT` 是多行聚合拼接。
- `ROW_NUMBER() OVER(PARTITION BY ... ORDER BY ...)` 里的 `PARTITION BY` 是窗口分组，不是表分区。
- 示例里的 `table_name`、字段名如 `amount`、`score`、`user_id` 需要替换成你的真实表字段。
- 每个函数的输出结果都基于该行展示的输入数据；随机、当前时间、网络、近似统计和加密结果会明确标记为动态或近似值。

## 日期与时间函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/date-functions/

处理日期加减、格式化、时间戳转换、日期字段提取。

### 输入输出对照

**源数据**

| raw_date | raw_datetime |
|---|---|
| 2026-07-20 | 2026-07-20 13:45:59 |

```sql
SELECT
    DATE_ADD(TO_DATE(raw_date, 'yyyy-mm-dd'), 7) AS date_add_7d,
    DATE_SUB(TO_DATE(raw_date, 'yyyy-mm-dd'), 7) AS date_sub_7d,
    DATE_FORMAT(TO_DATE(raw_date, 'yyyy-mm-dd'), 'yyyyMMdd') AS date_key,
    YEAR(TO_DATE(raw_date, 'yyyy-mm-dd')) AS year_num,
    MONTH(TO_DATE(raw_date, 'yyyy-mm-dd')) AS month_num,
    HOUR(TO_DATE(raw_datetime, 'yyyy-mm-dd hh:mi:ss')) AS hour_num
FROM date_demo;
```

**处理结果**

| date_add_7d | date_sub_7d | date_key | year_num | month_num | hour_num |
|---|---|---|---:|---:|---:|
| 2026-07-27 | 2026-07-13 | 20260720 | 2026 | 7 | 13 |

日期加减返回新日期，格式化返回字符串，`YEAR/MONTH/HOUR` 返回日期部件。`CURRENT_TIMESTAMP`、`NOW` 等函数没有源字段，结果取决于实际执行时刻。

### 逐函数输入输出对照（共 36 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `ADD_MONTHS` | 日期 2026-07-20，增加 1 个月 | `SELECT ADD_MONTHS(TO_DATE('2026-07-20','yyyy-mm-dd'), 1);` | 2026-08-20 | 在日期上增加或减少指定月数。 |
| `CURRENT_TIMESTAMP` | 无参数，读取执行时刻 | `SELECT CURRENT_TIMESTAMP();` | 执行时的 TIMESTAMP，例如 2026-07-20 18:00:00.123 | 返回当前时间戳，结果动态变化。 |
| `CURRENT_TIMEZONE` | 无参数，读取项目时区 | `SELECT CURRENT_TIMEZONE();` | Asia/Shanghai | 返回当前系统或项目配置的时区。 |
| `DATE_ADD` | 日期 2026-07-20，增加 7 天 | `SELECT DATE_ADD(TO_DATE('2026-07-20','yyyy-mm-dd'), 7);` | 2026-07-27 | 按天增加日期；负数表示减少。 |
| `DATEADD` | 日期 2026-07-20，增加 1 天，单位 dd | `SELECT DATEADD(TO_DATE('2026-07-20','yyyy-mm-dd'), 1, 'dd');` | 2026-07-21 | 按年、月、日、时、分或秒修改日期。 |
| `DATE_FORMAT` | 日期 2026-07-20，格式 yyyyMMdd | `SELECT DATE_FORMAT(TO_DATE('2026-07-20','yyyy-mm-dd'), 'yyyyMMdd');` | 20260720 | 把日期转换成指定格式的字符串。 |
| `DATE_SUB` | 日期 2026-07-20，减少 7 天 | `SELECT DATE_SUB(TO_DATE('2026-07-20','yyyy-mm-dd'), 7);` | 2026-07-13 | 按天减少日期；与 DATE_ADD 方向相反。 |
| `DATEDIFF` | 2026-07-20 减去 2026-07-01 | `SELECT DATEDIFF(TO_DATE('2026-07-20','yyyy-mm-dd'), TO_DATE('2026-07-01','yyyy-mm-dd'));` | 19 | 计算两个日期之间的差值。 |
| `DATEPART` | 日期 2026-07-20，提取 yyyy | `SELECT DATEPART(TO_DATE('2026-07-20','yyyy-mm-dd'), 'yyyy');` | 2026 | 提取指定日期部件。 |
| `DATETRUNC` | 日期 2026-07-20，截断到月份 mm | `SELECT DATETRUNC(TO_DATE('2026-07-20','yyyy-mm-dd'), 'mm');` | 2026-07-01 00:00:00 | 把低于指定单位的日期部分归零。 |
| `DAY` | 日期 2026-07-20 | `SELECT DAY(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 20 | 返回一个月中的第几天。 |
| `DAYOFMONTH` | 日期 2026-07-20 | `SELECT DAYOFMONTH(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 20 | 返回日部分，效果与本例中的 DAY 相同。 |
| `DAYOFWEEK` | 日期 2026-07-20（周一） | `SELECT DAYOFWEEK(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 2 | 返回 1~7；周日=1、周一=2、周六=7。 |
| `DAYOFYEAR` | 日期 2026-07-20 | `SELECT DAYOFYEAR(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 201 | 返回该日期是当年的第几天。 |
| `EXTRACT` | 日期 2026-07-20，提取 YEAR | `SELECT EXTRACT(YEAR FROM TO_DATE('2026-07-20','yyyy-mm-dd'));` | 2026 | 从 DATE、DATETIME 或 TIMESTAMP 提取指定部分。 |
| `FROM_UNIXTIME` | UNIX 秒 1784563200 | `SELECT FROM_UNIXTIME(1784563200);` | 2026-07-21 00:00:00（Asia/Shanghai） | 把 UNIX 秒转换成日期时间，显示值受项目时区影响。 |
| `FROM_UTC_TIMESTAMP` | UTC 时间 2026-07-20 00:00:00，目标时区 Asia/Shanghai | `SELECT FROM_UTC_TIMESTAMP('2026-07-20 00:00:00', 'Asia/Shanghai');` | 2026-07-20 08:00:00 | 把 UTC 时间转换为目标时区；项目时区配置还可能影响显示。 |
| `GETDATE` | 无参数，读取执行时刻 | `SELECT GETDATE();` | 执行时的系统日期时间 | 返回当前系统时间，结果动态变化。 |
| `HOUR` | 日期时间 2026-07-20 13:45:00 | `SELECT HOUR(TO_DATE('2026-07-20 13:45:00','yyyy-mm-dd hh:mi:ss'));` | 13 | 返回小时部分。 |
| `ISDATE` | 字符串 2026-07-20，格式 yyyy-mm-dd | `SELECT ISDATE('2026-07-20', 'yyyy-mm-dd');` | true | 判断字符串能否按指定格式转换为日期。 |
| `LAST_DAY` | 日期 2026-07-20 | `SELECT LAST_DAY(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 2026-07-31 | 返回所在月份的最后一天。 |
| `LASTDAY` | 日期 2026-07-20 | `SELECT LASTDAY(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 2026-07-31 | 返回所在月份的最后一天。 |
| `MINUTE` | 日期时间 2026-07-20 13:45:00 | `SELECT MINUTE(TO_DATE('2026-07-20 13:45:00','yyyy-mm-dd hh:mi:ss'));` | 45 | 返回分钟部分。 |
| `MONTH` | 日期 2026-07-20 | `SELECT MONTH(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 7 | 返回月份。 |
| `MONTHS_BETWEEN` | 2026-07-20 与 2026-01-20 | `SELECT MONTHS_BETWEEN(TO_DATE('2026-07-20','yyyy-mm-dd'), TO_DATE('2026-01-20','yyyy-mm-dd'));` | 6 | 返回两个日期之间的月数。 |
| `NEXT_DAY` | 日期 2026-07-20（周一），寻找下一个 MON | `SELECT NEXT_DAY(TO_DATE('2026-07-20','yyyy-mm-dd'), 'MON');` | 2026-07-27 | 返回严格晚于输入日期的下一个指定星期。 |
| `NOW` | 无参数，读取执行时刻 | `SELECT NOW();` | 执行时的系统日期时间 | 返回当前日期与时间，结果动态变化。 |
| `QUARTER` | 日期 2026-07-20 | `SELECT QUARTER(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 3 | 返回日期所在季度。 |
| `SECOND` | 日期时间 2026-07-20 13:45:59 | `SELECT SECOND(TO_DATE('2026-07-20 13:45:59','yyyy-mm-dd hh:mi:ss'));` | 59 | 返回秒部分。 |
| `TO_CHAR` | 日期 2026-07-20，格式 yyyyMMdd | `SELECT TO_CHAR(TO_DATE('2026-07-20','yyyy-mm-dd'), 'yyyyMMdd');` | 20260720 | 按指定格式把日期转换为字符串。 |
| `TO_DATE` | 字符串 2026-07-20，格式 yyyy-mm-dd | `SELECT TO_DATE('2026-07-20','yyyy-mm-dd');` | 2026-07-20 00:00:00 | 把字符串转换为日期类型。 |
| `TO_MILLIS` | Asia/Shanghai 日期时间 2026-07-20 00:00:00 | `SELECT TO_MILLIS(TO_DATE('2026-07-20 00:00:00','yyyy-mm-dd hh:mi:ss'));` | 1784476800000 | 把日期时间转换为 UNIX 毫秒，结果受时区影响。 |
| `UNIX_TIMESTAMP` | Asia/Shanghai 日期时间 2026-07-20 00:00:00 | `SELECT UNIX_TIMESTAMP('2026-07-20 00:00:00', 'yyyy-mm-dd hh:mi:ss');` | 1784476800 | 把日期时间转换为 UNIX 秒，结果受时区影响。 |
| `WEEKDAY` | 日期 2026-07-20（周一） | `SELECT WEEKDAY(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 0 | 返回 0~6；周一=0，周日=6。 |
| `WEEKOFYEAR` | 日期 2026-07-20 | `SELECT WEEKOFYEAR(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 30 | 按周一为每周第一天，返回当年的第几周。 |
| `YEAR` | 日期 2026-07-20 | `SELECT YEAR(TO_DATE('2026-07-20','yyyy-mm-dd'));` | 2026 | 返回年份。 |

## 数学函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/mathematical-functions/

处理数值计算、取整、三角函数、随机数、进制转换。

### 输入输出对照

**源数据**

| amount | score |
|---:|---:|
| -123.456 | 81 |

```sql
SELECT
    ABS(amount) AS abs_amount,
    CEIL(amount) AS ceil_amount,
    FLOOR(amount) AS floor_amount,
    ROUND(amount, 2) AS round_amount,
    SQRT(score) AS sqrt_score,
    POW(3, 2) AS pow_value,
    SIGN(amount) AS sign_value
FROM number_demo;
```

**处理结果**

| abs_amount | ceil_amount | floor_amount | round_amount | sqrt_score | pow_value | sign_value |
|---:|---:|---:|---:|---:|---:|---:|
| 123.456 | -123 | -124 | -123.46 | 9 | 9 | -1 |

注意负数取整：`CEIL` 向正无穷取整得到 -123，`FLOOR` 向负无穷取整得到 -124。`RAND` 的结果是动态随机值。

### 逐函数输入输出对照（共 45 个）

| 函数                   | 输入数据                | 示例 SQL                                                                                          | 输出结果           | 作用                |
| -------------------- | ------------------- | ----------------------------------------------------------------------------------------------- | -------------- | ----------------- |
| `ABS`                | -12.5               | `SELECT ABS(-12.5);`                                                                            | 12.5           | 返回绝对值。            |
| `ACOS`               | 1                   | `SELECT ACOS(1);`                                                                               | 0              | 返回反余弦值，单位为弧度。     |
| `ATAN2`              | y=1，x=1             | `SELECT ATAN2(1, 1);`                                                                           | 约 0.785398     | 根据 x、y 返回反正切角度。   |
| `ASIN`               | 1                   | `SELECT ASIN(1);`                                                                               | 约 1.570796     | 返回反正弦值，单位为弧度。     |
| `ATAN`               | 1                   | `SELECT ATAN(1);`                                                                               | 约 0.785398     | 返回反正切值，单位为弧度。     |
| `BIN`                | 十进制 10              | `SELECT BIN(10);`                                                                               | 1010           | 转换为二进制字符串。        |
| `CBRT`               | 27                  | `SELECT CBRT(27);`                                                                              | 3              | 计算立方根。            |
| `CEIL`               | 1.2                 | `SELECT CEIL(1.2);`                                                                             | 2              | 向正无穷取整。           |
| `CONV`               | 字符串 10，从十进制转二进制     | `SELECT CONV('10', 10, 2);`                                                                     | 1010           | 在不同进制之间转换。        |
| `CORR`               | (1,2)、(2,4)、(3,6)   | `SELECT CORR(x, y) FROM (SELECT 1 AS x, 2 AS y UNION ALL SELECT 2, 4 UNION ALL SELECT 3, 6) t;` | 1              | 计算两列的相关系数。        |
| `COS`                | 0 弧度                | `SELECT COS(0);`                                                                                | 1              | 计算余弦值。            |
| `COSH`               | 0                   | `SELECT COSH(0);`                                                                               | 1              | 计算双曲余弦值。          |
| `COT`                | PI()/4              | `SELECT COT(PI() / 4);`                                                                         | 约 1            | 计算余切值。            |
| `DEGREES`            | PI() 弧度             | `SELECT DEGREES(PI());`                                                                         | 180            | 把弧度转换为角度。         |
| `E`                  | 无参数                 | `SELECT E();`                                                                                   | 约 2.718282     | 返回自然常数 e。         |
| `EXP`                | 1                   | `SELECT EXP(1);`                                                                                | 约 2.718282     | 计算 e 的指定次幂。       |
| `FACTORIAL`          | 5                   | `SELECT FACTORIAL(5);`                                                                          | 120            | 计算非负整数阶乘。         |
| `FILTER`             | 数组 [1,2,3,4]，条件 x>2 | `SELECT FILTER(ARRAY(1,2,3,4), x -> x > 2);`                                                    | [3,4]          | 保留满足条件的数组元素。      |
| `FLOOR`              | 1.8                 | `SELECT FLOOR(1.8);`                                                                            | 1              | 向负无穷取整。           |
| `FORMAT_NUMBER`      | 12345.678，保留 2 位    | `SELECT FORMAT_NUMBER(12345.678, 2);`                                                           | 12,345.68      | 格式化数字并添加千分位。      |
| `HEX`                | 十进制 255             | `SELECT HEX(255);`                                                                              | FF             | 转换为十六进制字符串。       |
| `ISNAN`              | DOUBLE 类型 NaN       | `SELECT ISNAN(CAST('NaN' AS DOUBLE));`                                                          | true           | 判断数值是否为 NaN。      |
| `LN`                 | E()                 | `SELECT LN(E());`                                                                               | 1              | 计算自然对数。           |
| `LOG`                | 底数 10，数值 1000       | `SELECT LOG(10, 1000);`                                                                         | 3              | 按指定底数计算对数。        |
| `LOG10`              | 1000                | `SELECT LOG10(1000);`                                                                           | 3              | 计算以 10 为底的对数。     |
| `LOG2`               | 8                   | `SELECT LOG2(8);`                                                                               | 3              | 计算以 2 为底的对数。      |
| `NEGATIVE`           | 5                   | `SELECT NEGATIVE(5);`                                                                           | -5             | 返回输入值的相反数。        |
| `PI`                 | 无参数                 | `SELECT PI();`                                                                                  | 约 3.141593     | 返回圆周率。            |
| `POSITIVE`           | -5                  | `SELECT POSITIVE(-5);`                                                                          | -5             | 返回输入值本身，相当于一元正号。  |
| `POW`                | 2 的 3 次方            | `SELECT POW(2, 3);`                                                                             | 8              | 计算幂。              |
| `RADIANS`            | 180 度               | `SELECT RADIANS(180);`                                                                          | 约 3.141593     | 把角度转换为弧度。         |
| `RAND`               | 随机种子 1              | `SELECT RAND(1);`                                                                               | 0 到 1 之间的动态小数  | 生成伪随机数；不要依赖固定展示值。 |
| `ROUND`              | 12.345，保留 2 位       | `SELECT ROUND(12.345, 2);`                                                                      | 12.35          | 四舍五入。             |
| `SHIFTLEFT`          | 3 左移 2 位            | `SELECT SHIFTLEFT(3, 2);`                                                                       | 12             | 按位左移。             |
| `SHIFTRIGHT`         | 8 右移 2 位            | `SELECT SHIFTRIGHT(8, 2);`                                                                      | 2              | 带符号按位右移。          |
| `SHIFTRIGHTUNSIGNED` | 8 无符号右移 2 位         | `SELECT SHIFTRIGHTUNSIGNED(8, 2);`                                                              | 2              | 无符号按位右移。          |
| `SIGN`               | -5                  | `SELECT SIGN(-5);`                                                                              | -1             | 返回数值符号。           |
| `SIN`                | 0 弧度                | `SELECT SIN(0);`                                                                                | 0              | 计算正弦值。            |
| `SINH`               | 0                   | `SELECT SINH(0);`                                                                               | 0              | 计算双曲正弦值。          |
| `SQRT`               | 81                  | `SELECT SQRT(81);`                                                                              | 9              | 计算平方根。            |
| `TAN`                | 0 弧度                | `SELECT TAN(0);`                                                                                | 0              | 计算正切值。            |
| `TANH`               | 0                   | `SELECT TANH(0);`                                                                               | 0              | 计算双曲正切值。          |
| `TRUNC`              | 12.345，保留 2 位       | `SELECT TRUNC(12.345, 2);`                                                                      | 12.34          | 直接截断到指定小数位，不四舍五入。 |
| `UNHEX`              | 十六进制字符串 6162        | `SELECT UNHEX('6162');`                                                                         | BINARY 对应文本 ab | 把十六进制字符串转换为二进制。   |
| `WIDTH_BUCKET`       | 值 7，范围 0~10，分 5 桶   | `SELECT WIDTH_BUCKET(7, 0, 10, 5);`                                                             | 4              | 返回数值所在的等宽桶编号。     |

## 聚合函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/aggregate-functions/

把多行数据汇总成一行，例如求和、计数、拼接、百分位。

### 输入输出对照

**源数据：四行明细**

| user_id | amount | tag_name |
|---:|---:|---|
| 1001 | 100 | 美食 |
| 1001 | 200 | 探店 |
| 1001 | NULL | 探店 |
| 1002 | 50 | 汽车 |

```sql
SELECT
    user_id,
    COUNT(1) AS row_cnt,
    COUNT(amount) AS non_null_amount_cnt,
    SUM(amount) AS total_amount,
    AVG(amount) AS avg_amount,
    MAX(amount) AS max_amount,
    WM_CONCAT(',', tag_name) AS tag_names
FROM aggregate_demo
GROUP BY user_id;
```

**处理结果：按用户压缩为两行**

| user_id | row_cnt | non_null_amount_cnt | total_amount | avg_amount | max_amount | tag_names |
|---:|---:|---:|---:|---:|---:|---|
| 1001 | 3 | 2 | 300 | 150 | 200 | 美食,探店,探店 |
| 1002 | 1 | 1 | 50 | 50 | 50 | 汽车 |

`COUNT(1)` 统计所有行，`COUNT(amount)` 忽略 `NULL`，`AVG` 也只使用非空金额。未指定排序时，`WM_CONCAT` 的拼接顺序不应作为业务规则依赖。

### 逐函数输入输出对照（共 39 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `ANY` | 值 [A,B,A] | `SELECT ANY(value_col) FROM aggregate_demo;` | A 或 B 中任意一个 | 从分组中返回任意值，不能依赖具体返回哪一个。 |
| `ANY_VALUE` | 值 [A,B,A] | `SELECT ANY_VALUE(value_col) FROM aggregate_demo;` | A 或 B 中任意一个 | 从分组中返回任意代表值。 |
| `APPROX_DISTINCT` | 用户 [1001,1002,1001,1003] | `SELECT APPROX_DISTINCT(user_id) FROM aggregate_demo;` | 约等于 3 | 近似计算去重数量。 |
| `ARG_MAX` | (小王,80)、(小林,95) | `SELECT ARG_MAX(nickname, score) FROM aggregate_demo;` | 小林 | 返回最大排序值对应的参数。 |
| `ARG_MIN` | (小王,80)、(小林,95) | `SELECT ARG_MIN(nickname, score) FROM aggregate_demo;` | 小王 | 返回最小排序值对应的参数。 |
| `AVG` | 金额 [10,20,30] | `SELECT AVG(amount) FROM aggregate_demo;` | 20 | 计算非空值平均数。 |
| `BITWISE_AND_AGG` | 整数 [7,3] | `SELECT BITWISE_AND_AGG(value_col) FROM aggregate_demo;` | 3 | 对组内整数执行按位与。 |
| `BITWISE_OR_AGG` | 整数 [7,3] | `SELECT BITWISE_OR_AGG(value_col) FROM aggregate_demo;` | 7 | 对组内整数执行按位或。 |
| `BITWISE_XOR_AGG` | 整数 [7,3] | `SELECT BITWISE_XOR_AGG(value_col) FROM aggregate_demo;` | 4 | 对组内整数执行按位异或。 |
| `BOOL_AND` | 布尔值 [true,true,false] | `SELECT BOOL_AND(flag) FROM aggregate_demo;` | false | 所有值都为 true 才返回 true。 |
| `BOOL_OR` | 布尔值 [true,false,false] | `SELECT BOOL_OR(flag) FROM aggregate_demo;` | true | 任一值为 true 就返回 true。 |
| `COLLECT_LIST` | 标签 [美食,探店,美食] | `SELECT COLLECT_LIST(tag_name) FROM aggregate_demo;` | [美食,探店,美食] | 收集为数组并保留重复值。 |
| `COLLECT_SET` | 标签 [美食,探店,美食] | `SELECT COLLECT_SET(tag_name) FROM aggregate_demo;` | [美食,探店] | 收集为数组并去重。 |
| `CORR` | (1,2)、(2,4)、(3,6) | `SELECT CORR(x, y) FROM aggregate_demo;` | 1 | 计算两列相关系数。 |
| `COUNT` | 金额 [10,NULL,20] | `SELECT COUNT(amount) FROM aggregate_demo;` | 2 | COUNT(amount) 只统计非空值。 |
| `COUNT_IF` | 金额 [5,20,30]，条件 amount>10 | `SELECT COUNT_IF(amount > 10) FROM aggregate_demo;` | 2 | 统计满足条件的行数。 |
| `COVAR_POP` | x=[1,2,3]，y=[2,4,6] | `SELECT COVAR_POP(x, y) FROM aggregate_demo;` | 约 1.333333 | 计算总体协方差。 |
| `COVAR_SAMP` | x=[1,2,3]，y=[2,4,6] | `SELECT COVAR_SAMP(x, y) FROM aggregate_demo;` | 2 | 计算样本协方差。 |
| `HISTOGRAM` | 值 [A,A,B] | `SELECT HISTOGRAM(value_col) FROM aggregate_demo;` | {A:2,B:1} 形式的频数结果 | 生成离散值频数直方图。 |
| `MAP_AGG` | 键值 (a,1)、(b,2) | `SELECT MAP_AGG(key_col, value_col) FROM aggregate_demo;` | {a:1,b:2} | 把多行键值聚合成 MAP。 |
| `MAP_UNION` | MAP {a:1}、{b:2} | `SELECT MAP_UNION(map_col) FROM aggregate_demo;` | {a:1,b:2} | 合并多个 MAP。 |
| `MAP_UNION_SUM` | MAP {a:1,b:2}、{a:3,c:4} | `SELECT MAP_UNION_SUM(map_col) FROM aggregate_demo;` | {a:4,b:2,c:4} | 合并 MAP 并对同名键的数值求和。 |
| `MAX` | 金额 [10,20,30] | `SELECT MAX(amount) FROM aggregate_demo;` | 30 | 返回最大值。 |
| `MAX_BY` | (小王,80)、(小林,95) | `SELECT MAX_BY(nickname, score) FROM aggregate_demo;` | 小林 | 返回最大排序值对应的字段。 |
| `MEDIAN` | 金额 [10,20,30] | `SELECT MEDIAN(amount) FROM aggregate_demo;` | 20 | 返回中位数。 |
| `MIN` | 金额 [10,20,30] | `SELECT MIN(amount) FROM aggregate_demo;` | 10 | 返回最小值。 |
| `MIN_BY` | (小王,80)、(小林,95) | `SELECT MIN_BY(nickname, score) FROM aggregate_demo;` | 小王 | 返回最小排序值对应的字段。 |
| `MULTIMAP_AGG` | 键值 (a,1)、(a,2)、(b,3) | `SELECT MULTIMAP_AGG(key_col, value_col) FROM aggregate_demo;` | {a:[1,2],b:[3]} | 把同一个键对应的多个值收集为数组。 |
| `NUMERIC_HISTOGRAM` | 数值 [1,2,2,3]，桶数 3 | `SELECT NUMERIC_HISTOGRAM(3, amount) FROM aggregate_demo;` | 近似数值分布 MAP | 生成近似数值直方图。 |
| `PERCENTILE` | 整数 [1,2,3,4]，分位点 0.5 | `SELECT PERCENTILE(amount, 0.5) FROM aggregate_demo;` | 2 | 返回离散百分位值。 |
| `PERCENTILE_APPROX` | 数值 [1,2,3,4]，分位点 0.5 | `SELECT PERCENTILE_APPROX(amount, 0.5) FROM aggregate_demo;` | 约 2.5 | 近似计算百分位值。 |
| `PERCENTILE_CONT` | 数值 [1,2,3,4]，分位点 0.5 | `SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amount) FROM aggregate_demo;` | 2.5 | 连续分布百分位，必要时插值。 |
| `PERCENTILE_DISC` | 数值 [1,2,3,4]，分位点 0.5 | `SELECT PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY amount) FROM aggregate_demo;` | 2 | 返回实际存在的离散百分位值。 |
| `STDDEV` | 数值 [1,2,3] | `SELECT STDDEV(amount) FROM aggregate_demo;` | 约 0.816497 | 计算总体标准差。 |
| `STDDEV_SAMP` | 数值 [1,2,3] | `SELECT STDDEV_SAMP(amount) FROM aggregate_demo;` | 1 | 计算样本标准差。 |
| `SUM` | 金额 [10,20,30] | `SELECT SUM(amount) FROM aggregate_demo;` | 60 | 计算总和。 |
| `VAR_SAMP` | 数值 [1,2,3] | `SELECT VAR_SAMP(amount) FROM aggregate_demo;` | 1 | 计算样本方差。 |
| `VARIANCE/VAR_POP` | 数值 [1,2,3] | `SELECT VARIANCE(amount), VAR_POP(amount) FROM aggregate_demo;` | 约 0.666667 | 计算总体方差，两个名称表示同类口径。 |
| `WM_CONCAT` | 标签 [美食,探店,汽车]，分隔符逗号 | `SELECT WM_CONCAT(',', tag_name) FROM aggregate_demo;` | 美食,探店,汽车 | 把组内多行字符串拼接为一行，顺序不应作为业务规则依赖。 |

## 窗口函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/window-functions-1/

在明细行上计算排序、累计、分组内前后行、分组内聚合。

### 输入输出对照

**源数据**

| user_id | order_id | dt | amount |
|---:|---|---|---:|
| 1001 | A | 2026-07-18 | 100 |
| 1001 | B | 2026-07-19 | 200 |
| 1001 | C | 2026-07-20 | 50 |
| 1002 | D | 2026-07-20 | 80 |

```sql
SELECT
    user_id,
    order_id,
    dt,
    amount,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY amount DESC, order_id) AS amount_rn,
    LAG(amount, 1) OVER (PARTITION BY user_id ORDER BY dt, order_id) AS previous_amount,
    SUM(amount) OVER (
        PARTITION BY user_id
        ORDER BY dt, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_amount
FROM window_demo;
```

**处理结果：明细行仍然保留，只新增窗口计算列**

| user_id | order_id | amount | amount_rn | previous_amount | running_amount |
|---:|---|---:|---:|---:|---:|
| 1001 | A | 100 | 2 | NULL | 100 |
| 1001 | B | 200 | 1 | 100 | 300 |
| 1001 | C | 50 | 3 | 200 | 350 |
| 1002 | D | 80 | 1 | NULL | 80 |

窗口函数与 `GROUP BY` 的关键区别是：窗口函数不会把多行压缩成一行。

### 逐函数输入输出对照（共 20 个）

| 函数               | 输入数据                       | 示例 SQL                                                                                                                                                                      | 输出结果                   | 作用                          |
| ---------------- | -------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- | --------------------------- |
| `AVG`            | 用户 1001 金额 [100,200,200]   | `SELECT order_id, AVG(amount) OVER (PARTITION BY user_id) AS avg_amount FROM window_demo;`                                                                                  | 每行 avg_amount=166.6667 | 计算分组平均值但保留明细行。              |
| `CLUSTER_SAMPLE` | 每个部门多行数据，按 5 取 1           | `SELECT * FROM (SELECT t.*, CLUSTER_SAMPLE(5, 1) OVER (PARTITION BY dept_id) AS flag FROM window_demo t) s WHERE flag=true;`                                                | 每组约 20% 行 flag=true    | 在窗口分组中随机抽样，结果动态变化。          |
| `COUNT`          | 用户 1001 有 3 行              | `SELECT order_id, COUNT(*) OVER (PARTITION BY user_id) AS user_row_cnt FROM window_demo;`                                                                                   | 每行 user_row_cnt=3      | 计算窗口内行数。                    |
| `CUME_DIST`      | 金额升序 [100,200,200]         | `SELECT order_id, CUME_DIST() OVER (PARTITION BY user_id ORDER BY amount) AS cd FROM window_demo;`                                                                          | [0.3333,1,1]           | 返回当前值及其同值行所处的累计分布。          |
| `DENSE_RANK`     | 金额降序 [200,200,100]         | `SELECT order_id, DENSE_RANK() OVER (PARTITION BY user_id ORDER BY amount DESC) AS dr FROM window_demo;`                                                                    | [1,1,2]                | 同值同名次，名次连续不跳号。              |
| `FIRST_VALUE`    | 按日期金额 [100,200,200]        | `SELECT order_id, FIRST_VALUE(amount) OVER (PARTITION BY user_id ORDER BY dt) AS first_amount FROM window_demo;`                                                            | 每行 first_amount=100    | 返回窗口第一行的值。                  |
| `LAG`            | 按日期金额 [100,200,200]        | `SELECT order_id, LAG(amount, 1) OVER (PARTITION BY user_id ORDER BY dt) AS previous_amount FROM window_demo;`                                                              | [NULL,100,200]         | 读取当前行之前第 N 行的值。             |
| `LAST_VALUE`     | 按日期金额 [100,200,200]，全窗口    | `SELECT order_id, LAST_VALUE(amount) OVER (PARTITION BY user_id ORDER BY dt ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_amount FROM window_demo;`     | 每行 last_amount=200     | 返回指定窗口范围最后一行的值。             |
| `LEAD`           | 按日期金额 [100,200,200]        | `SELECT order_id, LEAD(amount, 1) OVER (PARTITION BY user_id ORDER BY dt) AS next_amount FROM window_demo;`                                                                 | [200,200,NULL]         | 读取当前行之后第 N 行的值。             |
| `MAX`            | 用户 1001 金额 [100,200,200]   | `SELECT order_id, MAX(amount) OVER (PARTITION BY user_id) AS max_amount FROM window_demo;`                                                                                  | 每行 max_amount=200      | 返回窗口最大值。                    |
| `MEDIAN`         | 用户 1001 金额 [100,200,200]   | `SELECT order_id, MEDIAN(amount) OVER (PARTITION BY user_id) AS median_amount FROM window_demo;`                                                                            | 每行 median_amount=200   | 返回窗口中位数。                    |
| `MIN`            | 用户 1001 金额 [100,200,200]   | `SELECT order_id, MIN(amount) OVER (PARTITION BY user_id) AS min_amount FROM window_demo;`                                                                                  | 每行 min_amount=100      | 返回窗口最小值。                    |
| `NTILE`          | 按日期 3 行，分为 2 桶             | `SELECT order_id, NTILE(2) OVER (PARTITION BY user_id ORDER BY dt) AS bucket_no FROM window_demo;`                                                                          | 桶号 [1,1,2]             | 尽量均匀地把有序行分到 N 个桶。           |
| `NTH_VALUE`      | 按日期金额 [100,200,200]，取第 2 个 | `SELECT order_id, NTH_VALUE(amount, 2) OVER (PARTITION BY user_id ORDER BY dt ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS second_amount FROM window_demo;` | 每行 second_amount=200   | 返回窗口内第 N 行的值。               |
| `PERCENT_RANK`   | 金额升序 [100,200,200]         | `SELECT order_id, PERCENT_RANK() OVER (PARTITION BY user_id ORDER BY amount) AS pr FROM window_demo;`                                                                       | [0,0.5,0.5]            | 按 (RANK-1)/(总行数-1) 计算百分比排名。 |
| `RANK`           | 金额降序 [200,200,100]         | `SELECT order_id, RANK() OVER (PARTITION BY user_id ORDER BY amount DESC) AS rnk FROM window_demo;`                                                                         | [1,1,3]                | 同值同名次，下一名会跳号。               |
| `ROW_NUMBER`     | 金额降序 [200,200,100]，再按订单号   | `SELECT order_id, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY amount DESC, order_id) AS rn FROM window_demo;`                                                          | [1,2,3]                | 为每一行分配唯一连续序号。               |
| `STDDEV`         | 用户 1001 金额 [100,200,200]   | `SELECT order_id, STDDEV(amount) OVER (PARTITION BY user_id) AS std_amount FROM window_demo;`                                                                               | 每行约 47.1405            | 计算窗口总体标准差。                  |
| `STDDEV_SAMP`    | 用户 1001 金额 [100,200,200]   | `SELECT order_id, STDDEV_SAMP(amount) OVER (PARTITION BY user_id) AS std_samp_amount FROM window_demo;`                                                                     | 每行约 57.7350            | 计算窗口样本标准差。                  |
| `SUM`            | 按日期金额 [100,200,200]        | `SELECT order_id, SUM(amount) OVER (PARTITION BY user_id ORDER BY dt ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_amount FROM window_demo;`                 | 累计值 [100,300,500]      | 按排序顺序计算累计和。                 |

## 字符串函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/string-functions/

处理字符串截取、拼接、替换、正则、URL、JSON字符串提取。

### 输入输出对照

**源数据**

| raw_text | tag_names |
|---|---|
| `  AbC-123  ` | 美食,探店,本地生活 |

```sql
SELECT
    TRIM(raw_text) AS text_trim,
    TOLOWER(TRIM(raw_text)) AS text_lower,
    TOUPPER(TRIM(raw_text)) AS text_upper,
    LENGTH(TRIM(raw_text)) AS text_length,
    SUBSTR(TRIM(raw_text), 1, 3) AS text_prefix,
    REGEXP_REPLACE(TRIM(raw_text), '[0-9]+', '***') AS text_masked,
    SPLIT_PART(tag_names, ',', 2) AS second_tag
FROM string_demo;
```

**处理结果**

| text_trim | text_lower | text_upper | text_length | text_prefix | text_masked | second_tag |
|---|---|---|---:|---|---|---|
| AbC-123 | abc-123 | ABC-123 | 7 | AbC | AbC-*** | 探店 |

字符串函数通常不改变行数，而是改变字段内容或提取字段的一部分。

### 逐函数输入输出对照（共 52 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `ASCII` | 字符 A | `SELECT ASCII('A');` | 65 | 返回首字符的 ASCII 编码。 |
| `CHAR_MATCHCOUNT` | abcabc 中匹配 a | `SELECT CHAR_MATCHCOUNT('abcabc','a');` | 2 | 统计指定字符的匹配次数。 |
| `CHR` | ASCII 编码 65 | `SELECT CHR(65);` | A | 把编码转换为字符。 |
| `CONCAT` | a、b、c | `SELECT CONCAT('a', 'b', 'c');` | abc | 拼接同一行的多个字符串。 |
| `CONCAT_WS` | 分隔符逗号，值 a、b、c | `SELECT CONCAT_WS(',', 'a', 'b', 'c');` | a,b,c | 使用指定分隔符拼接。 |
| `DECODE` | 十六进制文本 6162 | `SELECT DECODE('6162', 'hex');` | BINARY 对应 ab | 按指定编码解码。 |
| `ENCODE` | 文本 ab，编码 hex | `SELECT ENCODE('ab', 'hex');` | 6162 | 按指定编码转换。 |
| `FIND_IN_SET` | b，在 a,b,c 中查找 | `SELECT FIND_IN_SET('b','a,b,c');` | 2 | 返回逗号列表中的位置。 |
| `FORMAT_NUMBER` | 12345.678，保留 2 位 | `SELECT FORMAT_NUMBER(12345.678, 2);` | 12,345.68 | 格式化数值并添加千分位。 |
| `FROM_CHARSET` | abc，字符集 utf-8 | `SELECT FROM_CHARSET('abc','utf-8');` | abc | 从指定字符集转换为项目字符串。 |
| `FROM_JSON` | JSON {"a":1}，目标 map<string,bigint> | `SELECT FROM_JSON('{"a":1}', 'map<string,bigint>');` | MAP {a:1} | 把 JSON 字符串转换为复杂类型。 |
| `GET_JSON_OBJECT` | JSON {"a":1}，路径 $.a | `SELECT GET_JSON_OBJECT('{"a":1}', '$.a');` | 字符串 1 | 按 JSONPath 提取值。 |
| `INITCAP` | hello world | `SELECT INITCAP('hello world');` | Hello World | 把每个单词首字母转为大写。 |
| `INSTR` | abcabc 中查找 bc | `SELECT INSTR('abcabc','bc');` | 2 | 返回首次出现位置。 |
| `IS_ENCODING` | abc，字符集 utf-8 | `SELECT IS_ENCODING('abc','utf-8');` | true | 判断字符串是否符合指定编码。 |
| `JSON_TUPLE` | JSON {"a":1,"b":2}，键 a、b | `SELECT JSON_TUPLE('{"a":1,"b":2}', 'a', 'b');` | 两列：1、2 | 一次提取多个顶层 JSON 字段。 |
| `KEYVALUE` | a:1,b:2，提取键 a | `SELECT KEYVALUE('a:1,b:2', ',', ':', 'a');` | 1 | 从键值字符串提取指定键。 |
| `KEYVALUE_TUPLE` | a:1,b:2，提取 a、b | `SELECT KEYVALUE_TUPLE('a:1,b:2', ',', ':', 'a', 'b');` | 两列：1、2 | 一次提取多个键值。 |
| `LENGTH` | abc | `SELECT LENGTH('abc');` | 3 | 返回字符长度。 |
| `LENGTHB` | abc | `SELECT LENGTHB('abc');` | 3 | 返回字节长度。 |
| `LOCATE` | abcabc 中查找 bc | `SELECT LOCATE('bc','abcabc');` | 2 | 返回子串首次出现位置。 |
| `LPAD` | 7，长度 3，补 0 | `SELECT LPAD('7', 3, '0');` | 007 | 在左侧补齐字符串。 |
| `LTRIM` | 前面有两个空格的 abc | `SELECT LTRIM('  abc');` | abc | 删除左侧空格。 |
| `MASK_HASH` | 手机号 13800138000 | `SELECT MASK_HASH('13800138000');` | 不可逆脱敏哈希字符串 | 对敏感字符串做哈希脱敏。 |
| `MD5` | abc | `SELECT MD5('abc');` | 900150983cd24fb0d6963f7d28e17f72 | 计算 MD5 摘要。 |
| `PARSE_URL` | https://a.com/path?x=1，提取 HOST | `SELECT PARSE_URL('https://a.com/path?x=1', 'HOST');` | a.com | 提取 URL 指定部分。 |
| `PARSE_URL_TUPLE` | URL，提取 HOST、QUERY | `SELECT PARSE_URL_TUPLE('https://a.com/path?x=1', 'HOST', 'QUERY');` | 两列：a.com、x=1 | 一次提取多个 URL 部分。 |
| `REGEXP_COUNT` | abc123abc，正则 abc | `SELECT REGEXP_COUNT('abc123abc','abc');` | 2 | 统计正则匹配次数。 |
| `REGEXP_EXTRACT` | abc123，提取数字捕获组 | `SELECT REGEXP_EXTRACT('abc123', '([0-9]+)', 1);` | 123 | 提取一个正则捕获组。 |
| `REGEXP_EXTRACT_ALL` | a1b2，匹配所有数字 | `SELECT REGEXP_EXTRACT_ALL('a1b2', '[0-9]');` | [1,2] | 提取全部匹配结果为数组。 |
| `REGEXP_INSTR` | abc123，查找数字 | `SELECT REGEXP_INSTR('abc123', '[0-9]+');` | 4 | 返回正则首次匹配位置。 |
| `REGEXP_REPLACE` | abc123，删除数字 | `SELECT REGEXP_REPLACE('abc123', '[0-9]+', '');` | abc | 替换所有正则匹配内容。 |
| `REGEXP_SUBSTR` | abc123，提取数字 | `SELECT REGEXP_SUBSTR('abc123', '[0-9]+');` | 123 | 返回首个正则匹配子串。 |
| `REPEAT` | ab 重复 3 次 | `SELECT REPEAT('ab', 3);` | ababab | 重复字符串。 |
| `REPLACE` | a-b-c，把 - 替换为逗号 | `SELECT REPLACE('a-b-c', '-', ',');` | a,b,c | 执行普通字符串替换。 |
| `REVERSE` | abc | `SELECT REVERSE('abc');` | cba | 反转字符串。 |
| `RPAD` | 7，长度 3，补 0 | `SELECT RPAD('7', 3, '0');` | 700 | 在右侧补齐字符串。 |
| `RTRIM` | abc 后面两个空格 | `SELECT RTRIM('abc  ');` | abc | 删除右侧空格。 |
| `SOUNDEX` | Robert | `SELECT SOUNDEX('Robert');` | R163 | 生成英文发音编码。 |
| `SPACE` | a 和 b 中间插入 3 个空格 | `SELECT CONCAT("a", SPACE(3), "b");` | a   b | 生成指定数量空格。 |
| `SPLIT_PART` | a,b,c，取第 2 段 | `SELECT SPLIT_PART('a,b,c', ',', 2);` | b | 按分隔符取指定片段。 |
| `SUBSTR` | abcdef，从第 2 位取 3 个 | `SELECT SUBSTR('abcdef', 2, 3);` | bcd | 截取子字符串。 |
| `SUBSTRING` | abcdef，从第 2 位取 3 个 | `SELECT SUBSTRING('abcdef', 2, 3);` | bcd | 截取子字符串。 |
| `SUBSTRING_INDEX` | a.b.c，按点取前 2 段 | `SELECT SUBSTRING_INDEX('a.b.c', '.', 2);` | a.b | 按分隔符和出现次数截取。 |
| `TO_CHAR` | 日期 2026-07-20，格式 yyyyMMdd | `SELECT TO_CHAR(TO_DATE('2026-07-20','yyyy-mm-dd'), 'yyyyMMdd');` | 20260720 | 把日期格式化为字符串。 |
| `TO_JSON` | MAP {a:1} | `SELECT TO_JSON(MAP("a", 1));` | JSON {"a":1} | 把复杂类型转换为 JSON。 |
| `TOLOWER` | ABC | `SELECT TOLOWER('ABC');` | abc | 转换为小写。 |
| `TOUPPER` | abc | `SELECT TOUPPER('abc');` | ABC | 转换为大写。 |
| `TRANSLATE` | abc，把 a→1、b→2 | `SELECT TRANSLATE('abc', 'ab', '12');` | 12c | 按字符位置进行一对一替换。 |
| `TRIM` | 前后有空格的 abc | `SELECT TRIM('  abc  ');` | abc | 删除首尾空格。 |
| `URL_DECODE` | a%20b | `SELECT URL_DECODE('a%20b');` | a b | 解码 URL 转义字符串。 |
| `URL_ENCODE` | a b | `SELECT URL_ENCODE('a b');` | a%20b 形式的编码结果 | 对字符串进行 URL 编码。 |

## ARRAY函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/array-function/

处理数组构造、去重、排序、展开、转换和高阶函数。

### 输入输出对照

**源数据**

| id | scores |
|---:|---|
| 1 | `[3,1,3,2]` |

```sql
SELECT
    SIZE(scores) AS score_cnt,
    ARRAY_SORT(scores) AS scores_sorted,
    ARRAY_DISTINCT(scores) AS scores_distinct,
    ARRAY_CONTAINS(scores, 2) AS has_two,
    ARRAY_MAX(scores) AS max_score,
    ARRAY_JOIN(scores, ',') AS scores_text
FROM array_demo;
```

**处理结果**

| score_cnt | scores_sorted | scores_distinct | has_two | max_score | scores_text |
|---:|---|---|---|---:|---|
| 4 | `[1,2,3,3]` | `[3,1,2]` | true | 3 | 3,1,3,2 |

`ARRAY_DISTINCT` 去掉重复元素；`ARRAY_SORT` 只排序但不去重；`EXPLODE(scores)` 会进一步把这一行展开成 4 行。

### 逐函数输入输出对照（共 34 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `ARRAY` | 元素 1、2、3 | `SELECT ARRAY(1, 2, 3);` | [1,2,3] | 构造数组。 |
| `ALL_MATCH` | [1,2,3]，条件 x>0 | `SELECT ALL_MATCH(ARRAY(1,2,3), x -> x > 0);` | true | 全部元素满足条件才返回 true。 |
| `ANY_MATCH` | [1,2,3]，条件 x=2 | `SELECT ANY_MATCH(ARRAY(1,2,3), x -> x = 2);` | true | 任一元素满足条件就返回 true。 |
| `ARRAYS_OVERLAP` | [1,2] 与 [2,3] | `SELECT ARRAYS_OVERLAP(ARRAY(1,2), ARRAY(2,3));` | true | 判断两个数组是否存在共同元素。 |
| `ARRAYS_ZIP` | [1,2] 与 [a,b] | `SELECT ARRAYS_ZIP(ARRAY(1,2), ARRAY('a','b'));` | [(1,a),(2,b)] | 按位置把多个数组压缩为结构体数组。 |
| `ARRAY_CONTAINS` | [1,2,3] 中查找 2 | `SELECT ARRAY_CONTAINS(ARRAY(1,2,3), 2);` | true | 判断数组是否包含元素。 |
| `ARRAY_DISTINCT` | [1,1,2] | `SELECT ARRAY_DISTINCT(ARRAY(1,1,2));` | [1,2] | 数组去重。 |
| `ARRAY_EXCEPT` | [1,2,3] 减去 [2] | `SELECT ARRAY_EXCEPT(ARRAY(1,2,3), ARRAY(2));` | [1,3] | 返回第一个数组独有元素。 |
| `ARRAY_INTERSECT` | [1,2] 与 [2,3] | `SELECT ARRAY_INTERSECT(ARRAY(1,2), ARRAY(2,3));` | [2] | 返回交集。 |
| `ARRAY_JOIN` | [a,b,c]，分隔符逗号 | `SELECT ARRAY_JOIN(ARRAY('a','b','c'), ',');` | a,b,c | 把数组拼成字符串。 |
| `ARRAY_MAX` | [1,3,2] | `SELECT ARRAY_MAX(ARRAY(1,3,2));` | 3 | 返回最大元素。 |
| `ARRAY_MIN` | [1,3,2] | `SELECT ARRAY_MIN(ARRAY(1,3,2));` | 1 | 返回最小元素。 |
| `ARRAY_NORMALIZE` | 向量 [3.0,4.0]，p=2 | `SELECT ARRAY_NORMALIZE(ARRAY(3.0,4.0), 2);` | [0.6,0.8] | 按 p 范数归一化数组。 |
| `ARRAY_POSITION` | [1,2,3] 中查找 2 | `SELECT ARRAY_POSITION(ARRAY(1,2,3), 2);` | 2 | 返回元素位置。 |
| `ARRAY_REDUCE` | [1,2,3]，初始值 0，累加 | `SELECT ARRAY_REDUCE(ARRAY(1,2,3), 0, (s,x) -> s + x, s -> s);` | 6 | 把数组归约成单个值。 |
| `ARRAY_REMOVE` | [1,2,2,3]，删除 2 | `SELECT ARRAY_REMOVE(ARRAY(1,2,2,3), 2);` | [1,3] | 删除所有指定元素。 |
| `ARRAY_REPEAT` | a 重复 3 次 | `SELECT ARRAY_REPEAT('a', 3);` | [a,a,a] | 构造重复元素数组。 |
| `ARRAY_SORT` | [3,1,2] | `SELECT ARRAY_SORT(ARRAY(3,1,2));` | [1,2,3] | 数组升序排序。 |
| `ARRAY_UNION` | [1,2] 与 [2,3] | `SELECT ARRAY_UNION(ARRAY(1,2), ARRAY(2,3));` | [1,2,3] | 合并并去重。 |
| `COMBINATIONS` | [1,2,3]，每组 2 个 | `SELECT COMBINATIONS(ARRAY(1,2,3), 2);` | [[1,2],[1,3],[2,3]] | 生成指定长度的组合。 |
| `CONCAT` | 数组 [1,2] 与 [3,4] | `SELECT CONCAT(ARRAY(1,2), ARRAY(3,4));` | [1,2,3,4] | 拼接数组。 |
| `EXPLODE` | 一行数组 [1,2,3] | `SELECT EXPLODE(ARRAY(1,2,3));` | 三行：1、2、3 | 把数组元素展开为多行。 |
| `FILTER` | [1,2,3,4]，条件 x>2 | `SELECT FILTER(ARRAY(1,2,3,4), x -> x > 2);` | [3,4] | 筛选数组元素。 |
| `FLATTEN` | [[1,2],[3]] | `SELECT FLATTEN(ARRAY(ARRAY(1,2), ARRAY(3)));` | [1,2,3] | 把嵌套数组压平一层。 |
| `NGRAMS` | [a,b,c]，n=2 | `SELECT NGRAMS(ARRAY('a','b','c'), 2);` | [[a,b],[b,c]] | 生成连续 n 元片段。 |
| `POSEXPLODE` | 一行数组 [10,20] | `SELECT POSEXPLODE(ARRAY(10,20));` | 两行：(0,10)、(1,20) | 展开数组并保留位置。 |
| `REVERSE` | 数组 [1,2,3] | `SELECT REVERSE(ARRAY(1,2,3));` | [3,2,1] | 反转数组。 |
| `SEQUENCE` | 起点 1，终点 5 | `SELECT SEQUENCE(1, 5);` | [1,2,3,4,5] | 生成连续序列数组。 |
| `SHUFFLE` | [1,2,3] | `SELECT SHUFFLE(ARRAY(1,2,3));` | 随机排列，例如 [2,1,3] | 随机打乱数组，结果动态变化。 |
| `SIZE` | [1,2,3] | `SELECT SIZE(ARRAY(1,2,3));` | 3 | 返回数组元素数量。 |
| `SLICE` | [1,2,3,4]，从第 2 位取 2 个 | `SELECT SLICE(ARRAY(1,2,3,4), 2, 2);` | [2,3] | 截取数组片段。 |
| `SORT_ARRAY` | [3,1,2] | `SELECT SORT_ARRAY(ARRAY(3,1,2));` | [1,2,3] | 数组排序。 |
| `TRANSFORM` | [1,2,3]，每个元素乘 10 | `SELECT TRANSFORM(ARRAY(1,2,3), x -> x * 10);` | [10,20,30] | 逐元素转换数组。 |
| `ZIP_WITH` | [1,2] 与 [10,20]，对应元素相加 | `SELECT ZIP_WITH(ARRAY(1,2), ARRAY(10,20), (x,y) -> x + y);` | [11,22] | 按位置合并两个数组并应用函数。 |

## MAP函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/the-map-function/

处理键值对构造、取键值、合并、过滤和转换。

### 输入输出对照

**源数据**

| id | profile_map |
|---:|---|
| 1001 | `{"name":"小王","city":"杭州"}` |

```sql
SELECT
    id,
    profile_map['name'] AS name,
    profile_map['city'] AS city,
    SIZE(profile_map) AS entry_cnt,
    MAP_KEYS(profile_map) AS map_keys,
    MAP_VALUES(profile_map) AS map_values
FROM map_demo;
```

**处理结果**

| id | name | city | entry_cnt | map_keys | map_values |
|---:|---|---|---:|---|---|
| 1001 | 小王 | 杭州 | 2 | `[name,city]` | `[小王,杭州]` |

MAP 从一个键值集合中按键取值。键和值的数组顺序不应作为业务排序规则依赖。

### 逐函数输入输出对照（共 15 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `MAP` | 键值 a→1、b→2 | `SELECT MAP('a', 1, 'b', 2);` | {a:1,b:2} | 构造 MAP。 |
| `EXPLODE` | 一行 MAP {a:1,b:2} | `SELECT EXPLODE(MAP('a',1,'b',2));` | 两行：(a,1)、(b,2) | 把 MAP 的键值展开为多行。 |
| `INDEX` | MAP {a:1}，读取键 a | `SELECT MAP('a', 1)['a'];` | 1 | 按键读取 MAP 值。 |
| `MAP_CONCAT` | {a:1} 与 {b:2} | `SELECT MAP_CONCAT(MAP('a',1), MAP('b',2));` | {a:1,b:2} | 合并 MAP。 |
| `MAP_ENTRIES` | {a:1,b:2} | `SELECT MAP_ENTRIES(MAP('a',1,'b',2));` | [(a,1),(b,2)] | 把 MAP 转换为键值 STRUCT 数组。 |
| `MAP_FILTER` | {a:1,b:2}，保留 value>1 | `SELECT MAP_FILTER(MAP('a',1,'b',2), (k,v) -> v > 1);` | {b:2} | 按条件筛选键值。 |
| `MAP_FROM_ARRAYS` | 键数组 [a,b]，值数组 [1,2] | `SELECT MAP_FROM_ARRAYS(ARRAY('a','b'), ARRAY(1,2));` | {a:1,b:2} | 从两个数组构造 MAP。 |
| `MAP_FROM_ENTRIES` | 键值 STRUCT 数组 [(a,1)] | `SELECT MAP_FROM_ENTRIES(MAP_ENTRIES(MAP('a',1)));` | {a:1} | 从键值结构体数组构造 MAP。 |
| `MAP_KEYS` | {a:1,b:2} | `SELECT MAP_KEYS(MAP('a',1,'b',2));` | [a,b] | 返回键数组，顺序不应作为业务规则依赖。 |
| `MAP_VALUES` | {a:1,b:2} | `SELECT MAP_VALUES(MAP('a',1,'b',2));` | [1,2] | 返回值数组，顺序与对应键保持一致。 |
| `MAP_ZIP_WITH` | {a:1} 与 {a:10}，值相加 | `SELECT MAP_ZIP_WITH(MAP('a',1), MAP('a',10), (k,v1,v2) -> v1 + v2);` | {a:11} | 按键合并两个 MAP 并计算新值。 |
| `MULTIMAP_FROM_ENTRIES` | [(a,1),(a,2)] | `SELECT MULTIMAP_FROM_ENTRIES(ARRAY(NAMED_STRUCT('key','a','value',1), NAMED_STRUCT('key','a','value',2)));` | {a:[1,2]} | 把重复键的值收集成数组。 |
| `SIZE` | MAP {a:1,b:2} | `SELECT SIZE(MAP('a',1,'b',2));` | 2 | 返回键值数量。 |
| `TRANSFORM_KEYS` | {a:1}，键追加 _x | `SELECT TRANSFORM_KEYS(MAP('a',1), (k,v) -> CONCAT(k, '_x'));` | {a_x:1} | 转换 MAP 的键。 |
| `TRANSFORM_VALUES` | {a:1}，值加 1 | `SELECT TRANSFORM_VALUES(MAP('a',1), (k,v) -> v + 1);` | {a:2} | 转换 MAP 的值。 |

## STRUCT函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/struct-function/

处理结构体构造、字段访问和结构体数组展开。

### 输入输出对照

**源数据**

| id | name | fans_count |
|---:|---|---:|
| 1001 | 小王 | 8500 |

```sql
WITH s AS (
    SELECT
        id,
        NAMED_STRUCT('name', name, 'fans_count', fans_count) AS profile
    FROM struct_demo
)
SELECT
    id,
    profile.name AS name,
    profile.fans_count AS fans_count
FROM s;
```

**处理结果**

| id | profile 构造结果 | 再次读取字段 |
|---:|---|---|
| 1001 | `{name:小王,fans_count:8500}` | name=小王，fans_count=8500 |

STRUCT 把多个不同类型的字段包装成一个结构体，也可以通过点号重新取出内部字段。

### 逐函数输入输出对照（共 4 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `STRUCT` | 字段值 1、a | `SELECT STRUCT(1, 'a');` | STRUCT(1,a) | 按位置构造匿名结构体。 |
| `FIELD` | STRUCT {id:1,name:a}，读取 name | `SELECT NAMED_STRUCT('id',1,'name','a').name;` | a | 读取结构体字段。 |
| `INLINE` | 一行 STRUCT 数组 [{id:1,name:a}] | `SELECT INLINE(ARRAY(NAMED_STRUCT('id',1,'name','a')));` | 一行两列：id=1、name=a | 把结构体数组展开为表。 |
| `NAMED_STRUCT` | 字段 id=1、name=a | `SELECT NAMED_STRUCT('id', 1, 'name', 'a');` | {id:1,name:a} | 构造带字段名的结构体。 |

## JSON函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/json-function/

处理JSON解析、提取、构造、更新和格式化。

### 输入输出对照

**源数据**

| id | json_text |
|---:|---|
| 1 | `{"name":"小王","fans_count":8500,"city":null}` |

```sql
SELECT
    id,
    GET_JSON_OBJECT(json_text, '$.name') AS name,
    CAST(GET_JSON_OBJECT(json_text, '$.fans_count') AS BIGINT) AS fans_count,
    JSON_LENGTH(json_text) AS field_cnt,
    JSON_VALID(json_text) AS is_valid
FROM json_demo;
```

**处理结果**

| id | name | fans_count | field_cnt | is_valid |
|---:|---|---:|---:|---|
| 1 | 小王 | 8500 | 3 | true |

JSON 路径提取通常返回字符串；要参与数值计算时，应显式 `CAST` 成目标类型。

### 逐函数输入输出对照（共 20 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `FROM_JSON` | JSON {"a":1}，目标 MAP | `SELECT FROM_JSON('{"a":1}', 'map<string,bigint>');` | {a:1} | 把 JSON 文本转换为指定复杂类型。 |
| `GET_JSON_OBJECT` | JSON {"a":1}，路径 $.a | `SELECT GET_JSON_OBJECT('{"a":1}', '$.a');` | 字符串 1 | 按路径提取 JSON 值。 |
| `JSON_ARRAY` | 值 1、a、true | `SELECT JSON_ARRAY(1, 'a', true);` | [1,"a",true] | 构造 JSON 数组。 |
| `JSON_CONTAINS` | JSON {"a":1}，判断 $.a 是否含 1 | `SELECT JSON_CONTAINS(JSON_PARSE('{"a":1}'), JSON_PARSE('1'), '$.a');` | true | 判断 JSON 是否包含指定值。 |
| `JSON_EXISTS` | JSON {"a":1}，路径 $.a | `SELECT JSON_EXISTS(JSON_PARSE('{"a":1}'), '$.a');` | true | 判断路径是否存在。 |
| `JSON_EXPLODE` | JSON 数组 [1,2,3] | `SELECT JSON_EXPLODE(JSON_PARSE('[1,2,3]'));` | 三行：1、2、3 | 把 JSON 数组或对象展开为多行。 |
| `JSON_EXTRACT` | JSON {"a":1}，路径 $.a | `SELECT JSON_EXTRACT(JSON_PARSE('{"a":1}'), '$.a');` | JSON 值 1 | 提取并保留 JSON 类型。 |
| `JSON_FORMAT` | JSON 对象 {"a":1} | `SELECT JSON_FORMAT(JSON_PARSE('{"a":1}'));` | 紧凑 JSON 文本 {"a":1} | 把 JSON 类型格式化为字符串。 |
| `JSON_INSERT` | {"a":1}，插入 $.b=2 | `SELECT JSON_INSERT(JSON_PARSE('{"a":1}'), '$.b', JSON_PARSE('2'));` | {"a":1,"b":2} | 仅在路径不存在时插入值。 |
| `JSON_LENGTH` | JSON 数组 [1,2,3] | `SELECT JSON_LENGTH(JSON_PARSE('[1,2,3]'));` | 3 | 返回数组元素数或对象字段数。 |
| `JSON_OBJECT` | 键值 a=1、b=x | `SELECT JSON_OBJECT('a', 1, 'b', 'x');` | {"a":1,"b":"x"} | 构造 JSON 对象。 |
| `JSON_PARSE` | 字符串 {"a":1} | `SELECT JSON_PARSE('{"a":1}');` | JSON 类型对象 | 把字符串解析成 JSON 类型。 |
| `JSON_PRETTY` | 紧凑 JSON {"a":1} | `SELECT JSON_PRETTY(JSON_PARSE('{"a":1}'));` | 带缩进和换行的 JSON | 美化 JSON 显示。 |
| `JSON_SET` | {"a":1}，设置 $.a=2 | `SELECT JSON_SET(JSON_PARSE('{"a":1}'), '$.a', JSON_PARSE('2'));` | {"a":2} | 新增或覆盖指定路径。 |
| `JSON_STRIP_NULLS` | {"a":null,"b":1} | `SELECT JSON_STRIP_NULLS(JSON_PARSE('{"a":null,"b":1}'));` | {"b":1} | 删除值为 null 的字段。 |
| `JSON_TUPLE` | JSON {"a":1,"b":2}，键 a、b | `SELECT JSON_TUPLE('{"a":1,"b":2}', 'a', 'b');` | 两列：1、2 | 一次提取多个顶层字段。 |
| `JSON_TYPE` | JSON 对象 {"a":1} | `SELECT JSON_TYPE(JSON_PARSE('{"a":1}'));` | OBJECT | 返回 JSON 值类型。 |
| `JSON_UNQUOTE` | JSON 字符串 "abc" | `SELECT JSON_UNQUOTE(JSON_PARSE('"abc"'));` | abc | 移除 JSON 字符串引号和转义。 |
| `JSON_VALID` | 字符串 {"a":1} | `SELECT JSON_VALID('{"a":1}');` | true | 判断是否为合法 JSON。 |
| `TO_JSON` | MAP {a:1} | `SELECT TO_JSON(MAP("a", 1));` | JSON {"a":1} | 把复杂类型转换为 JSON。 |

## HyperLogLog++函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/hyperloglog-function/

用于大数据量近似去重，节省内存并提升速度。

### 输入输出对照

**源数据**

| user_id |
|---:|
| 1001 |
| 1002 |
| 1001 |
| 1003 |

```sql
SELECT
    COUNT(DISTINCT user_id) AS exact_uv,
    APPROX_DISTINCT(user_id) AS approximate_uv
FROM hll_demo;
```

**处理结果**

| exact_uv | approximate_uv |
|---:|---:|
| 3 | 约等于 3 |

HLL 用较小内存估算去重数量。小样例通常接近精确值，但大数据下允许存在估算误差，不能用于必须完全精确的财务口径。

### 逐函数输入输出对照（共 5 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `APPROX_DISTINCT` | 用户 [1001,1002,1001,1003] | `SELECT APPROX_DISTINCT(user_id) FROM table_name;` | 约等于 3 | 直接近似计算去重数。 |
| `HLL_COUNT_INIT` | 用户 [1001,1002,1001] | `SELECT HLL_COUNT_INIT(user_id) FROM table_name;` | HLL BINARY 中间状态 | 把明细值初始化为可合并的 HLL 状态。 |
| `HLL_COUNT_MERGE` | 多个分区的 HLL 状态 | `SELECT HLL_COUNT_MERGE(hll_col) FROM table_name;` | 合并后的近似去重数 | 合并 HLL 状态并返回估算数量。 |
| `HLL_COUNT_MERGE_PARTIAL` | 多个 HLL 状态 | `SELECT HLL_COUNT_MERGE_PARTIAL(hll_col) FROM table_name;` | 新的 HLL BINARY 中间状态 | 部分合并，便于继续跨层汇总。 |
| `HLL_COUNT_EXTRACT` | 一个 HLL BINARY 状态 | `SELECT HLL_COUNT_EXTRACT(hll_col) FROM table_name;` | 该状态对应的近似去重数 | 从 HLL 状态提取估算数量。 |

## 加密函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/encryption-and-decryption-functions/

处理对称加密和解密。

### 输入输出对照

**源数据**

| account | key_binary |
|---|---|
| dy1001 | 256 bit 二进制密钥 |

```sql
SELECT
    SYM_ENCRYPT(CAST(account AS BINARY), key_binary) AS cipher_text,
    CAST(
        SYM_DECRYPT(
            SYM_ENCRYPT(CAST(account AS BINARY), key_binary),
            key_binary
        ) AS STRING
    ) AS restored_account
FROM encryption_demo;
```

**处理结果**

| 原文 | 加密结果 | 解密结果 |
|---|---|---|
| dy1001 | BINARY 密文，每次随机加密结果可能不同 | dy1001 |

不要在 SQL 文本中硬编码生产密钥。密钥类型、长度、加密模式和附加认证数据必须与解密阶段保持一致。

### 逐函数输入输出对照（共 2 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `SYM_ENCRYPT` | BINARY 原文 dy1001 + 256 bit 密钥 | `SELECT SYM_ENCRYPT(CAST('dy1001' AS BINARY), key_binary) FROM encryption_demo;` | 随机 BINARY 密文 | 对称加密；同一原文多次密文可能不同。 |
| `SYM_DECRYPT` | BINARY 密文 + 同一密钥 | `SELECT CAST(SYM_DECRYPT(cipher_binary, key_binary) AS STRING) FROM encryption_demo;` | BINARY 原文 dy1001 | 使用相同密钥和模式解密。 |

## 网络函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/net-functions/

处理IP、URL、域名等网络相关数据。

### 输入输出对照

**源数据**

| url_text | ip_text | invalid_ip |
|---|---|---|
| https://sub.example.com/path?a=1 | 192.168.1.10 | 999.1.1.1 |

```sql
SELECT
    NET_HOST(url_text) AS host_name,
    NET_PUBLIC_SUFFIX(url_text) AS public_suffix,
    NET_REG_DOMAIN(url_text) AS registered_domain,
    NET_IP_FROM_STRING(ip_text) AS ip_binary,
    NET_SAFE_IP_FROM_STRING(invalid_ip) AS invalid_ip_binary
FROM network_demo;
```

**处理结果**

| host_name | public_suffix | registered_domain | ip_binary | invalid_ip_binary |
|---|---|---|---|---|
| sub.example.com | com | example.com | IPv4 的 BINARY 表示 | NULL |

`NET_SAFE_IP_FROM_STRING` 遇到非法 IP 返回 `NULL`；非 SAFE 版本可能直接报错。

### 逐函数输入输出对照（共 9 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `NET_HOST` | https://sub.example.com/path | `SELECT NET_HOST('https://sub.example.com/path');` | sub.example.com | 提取 URL 主机名。 |
| `NET_IP_FROM_STRING` | 192.168.1.10 | `SELECT NET_IP_FROM_STRING('192.168.1.10');` | IPv4 的 BINARY 表示 | 把合法 IP 字符串转换为二进制；非法值报错。 |
| `NET_SAFE_IP_FROM_STRING` | 非法 IP 999.1.1.1 | `SELECT NET_SAFE_IP_FROM_STRING('999.1.1.1');` | NULL | 安全转换 IP，非法值返回 NULL。 |
| `NET_IP_TO_STRING` | 192.168.1.10 的 BINARY 表示 | `SELECT NET_IP_TO_STRING(NET_IP_FROM_STRING('192.168.1.10'));` | 192.168.1.10 | 把二进制 IP 转回字符串。 |
| `NET_IPV4_TO_INT64` | 192.168.1.10 的 BINARY 表示 | `SELECT NET_IPV4_TO_INT64(NET_IP_FROM_STRING('192.168.1.10'));` | 3232235786 | 把 IPv4 转换为 BIGINT。 |
| `NET_IP_NET_MASK` | IPv4 长度 4 字节，前缀 24 | `SELECT NET_IP_NET_MASK(4, 24);` | 255.255.255.0 的 BINARY 表示 | 生成指定前缀长度的网络掩码。 |
| `NET_PUBLIC_SUFFIX` | https://sub.example.com/path | `SELECT NET_PUBLIC_SUFFIX('https://sub.example.com/path');` | com | 提取公共后缀。 |
| `NET_REG_DOMAIN` | https://sub.example.com/path | `SELECT NET_REG_DOMAIN('https://sub.example.com/path');` | example.com | 提取注册域名。 |
| `TCPING` | example.com:443 | `SELECT TCPING('example.com', 443);` | true/false，取决于执行时网络 | 检查目标端口连通性，结果动态变化。 |

## 其他函数

官方文档：https://help.aliyun.com/zh/maxcompute/user-guide/other-functions/

处理类型转换、空值、分区判断、哈希、采样、行列转换等。

### 输入输出对照

**源数据**

| raw_count | nickname | score | blank_text |
|---|---|---:|---|
| 123 | NULL | 65 | `<空字符串>` |

```sql
SELECT
    CAST(raw_count AS BIGINT) AS count_num,
    NVL(nickname, '未知') AS nickname_clean,
    IF(score >= 60, '及格', '不及格') AS score_result,
    NULLIF(blank_text, '') AS blank_to_null,
    COALESCE(nickname, NULLIF(blank_text, ''), '默认达人') AS final_nickname
FROM other_demo;
```

**处理结果**

| count_num | nickname_clean | score_result | blank_to_null | final_nickname |
|---:|---|---|---|---|
| 123 | 未知 | 及格 | NULL | 默认达人 |

这组函数常用于类型对齐、空值归一和条件判断，是 ODS 清洗与宽表建设中使用频率最高的一类。

### 逐函数输入输出对照（共 27 个）

| 函数 | 输入数据 | 示例 SQL | 输出结果 | 作用 |
|---|---|---|---|---|
| `CAST` | 字符串 123，目标 BIGINT | `SELECT CAST('123' AS BIGINT);` | 数值 123 | 显式转换数据类型。 |
| `COALESCE` | NULL、a、b | `SELECT COALESCE(NULL, 'a', 'b');` | a | 返回第一个非 NULL 值。 |
| `COMPRESS` | 字符串 hello | `SELECT COMPRESS('hello');` | 压缩后的 BINARY | 压缩数据。 |
| `CRC32` | abc | `SELECT CRC32('abc');` | 891568578 | 计算 CRC32 校验值。 |
| `DECOMPRESS` | COMPRESS('hello') 的结果 | `SELECT DECOMPRESS(COMPRESS('hello'));` | hello | 解压缩数据。 |
| `GET_IDCARD_AGE` | 身份证号中的生日 1990-01-01 | `SELECT GET_IDCARD_AGE('110101199001011237');` | 年龄随执行日期动态变化，2026 年约 36 | 提取并计算年龄。 |
| `GET_IDCARD_BIRTHDAY` | 身份证号 110101199001011237 | `SELECT GET_IDCARD_BIRTHDAY('110101199001011237');` | 1990-01-01 | 提取出生日期。 |
| `GET_IDCARD_SEX` | 身份证号 110101199001011237 | `SELECT GET_IDCARD_SEX('110101199001011237');` | 男 | 根据顺序码提取性别。 |
| `GET_USER_ID` | 无参数 | `SELECT GET_USER_ID();` | 当前 MaxCompute 执行用户 ID | 返回当前执行用户，结果依环境变化。 |
| `HASH` | abc | `SELECT HASH('abc');` | BIGINT 哈希值 | 计算哈希值；用于分桶，不用于密码安全。 |
| `IF` | score=65，条件 score>=60 | `SELECT IF(score >= 60, 'pass', 'fail') FROM table_name;` | pass | 按条件二选一。 |
| `MAX_PT` | 表分区 20260718、20260719、20260720 | `SELECT * FROM table_name WHERE ds = MAX_PT('table_name');` | 20260720 | 返回最大非空分区。 |
| `NULLIF` | a 与 a | `SELECT NULLIF('a', 'a');` | NULL | 两个值相等时返回 NULL。 |
| `NVL` | NULL，默认值 default | `SELECT NVL(NULL, 'default');` | default | NULL 值替换。 |
| `ORDINAL` | 序号 1 | `SELECT ORDINAL(1);` | 1 对应的序号结果 | 生成或读取序号语义值。 |
| `PARTITION_EXISTS` | table_name 的 ds=20260720 已存在 | `SELECT PARTITION_EXISTS('table_name', 'ds=20260720');` | true | 判断分区是否存在。 |
| `SAMPLE` | 10000 行，采样比例 0.01 | `SELECT * FROM table_name WHERE SAMPLE(0.01);` | 约 100 行 | 随机抽样，实际行数可能波动。 |
| `SHA` | abc | `SELECT SHA('abc');` | SHA 摘要字符串 | 计算 SHA 摘要。 |
| `SHA1` | abc | `SELECT SHA1('abc');` | a9993e364706816aba3e25717850c26c9cd0d89d | 计算 SHA-1 摘要。 |
| `SHA2` | abc，位数 256 | `SELECT SHA2('abc', 256);` | ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad | 计算 SHA-256 摘要。 |
| `STACK` | 2 行：(a,1)、(b,2) | `SELECT STACK(2, 'a', 1, 'b', 2) AS (k, v);` | 两行两列 | 把一行常量转换成多行。 |
| `STR_TO_MAP` | a:1,b:2 | `SELECT STR_TO_MAP('a:1,b:2', ',', ':');` | {a:1,b:2} | 把键值字符串转换为 MAP。 |
| `TABLE_EXISTS` | 已存在的 table_name | `SELECT TABLE_EXISTS('table_name');` | true | 判断表是否存在。 |
| `TRANS_ARRAY` | 数组列与普通列 | `SELECT TRANS_ARRAY(2, col1, col2) FROM table_name;` | 数组元素展开为多行 | 把数组列转换为行。 |
| `TRANS_COLS` | 多组键值列 | `SELECT TRANS_COLS(2, key_col, value_col) FROM table_name;` | 按键值转换后的多行 | 把列组转换为行。 |
| `UNIQUE_ID` | 无参数 | `SELECT UNIQUE_ID();` | 动态唯一 BIGINT | 生成唯一 ID。 |
| `UUID` | 无参数 | `SELECT UUID();` | 动态 UUID，例如 550e8400-e29b-41d4-a716-446655440000 | 生成随机 UUID。 |

## 达人宽表常用函数组合

> 本节保留常用组合的简版 SQL。包含完整源数据、中间结果和处理结果的讲解，请参见 [[MaxCompute复合函数与业务SQL模板]]。

### 每个达人取最新一条

```sql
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
WHERE rn = 1;
```

### 多个标签拼到一个字段

```sql
SELECT
    influencer_id,
    COUNT(tag_id) AS tag_count,
    WM_CONCAT(',', CAST(tag_id AS STRING)) AS tag_ids,
    WM_CONCAT(',', tag_name) AS tag_names
FROM influencer_tag_detail
GROUP BY influencer_id;
```

### 空值处理和类型转换

```sql
SELECT
    id,
    NVL(nickname, '未知') AS nickname,
    CAST(fans_count AS BIGINT) AS fans_count
FROM table_name;
```
