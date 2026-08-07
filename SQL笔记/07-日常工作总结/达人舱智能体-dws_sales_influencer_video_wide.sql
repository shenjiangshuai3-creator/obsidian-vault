INSERT OVERWRITE TABLE dws_sales_influencer_video_wide
PARTITION (ds = '20260717')
SELECT
    m.id,
    m.nickname,
    m.account,
    m.platform,
    m.personal_page_url,
    m.avatar,
    CASE TRIM(CAST(m.`location` AS STRING))
        WHEN '370000' THEN '山东省'
        WHEN '620000' THEN '甘肃省'
        WHEN '320000' THEN '江苏省'
        WHEN '110000' THEN '北京市'
        WHEN '530000' THEN '云南省'
        WHEN '460000' THEN '海南省'
        WHEN '330000' THEN '浙江省'
        WHEN '310000' THEN '上海市'
        WHEN '120000' THEN '天津市'
        WHEN '610000' THEN '陕西省'
        WHEN '650000' THEN '新疆维吾尔自治区'
        WHEN '520000' THEN '贵州省'
        WHEN '340000' THEN '安徽省'
        WHEN '430000' THEN '湖南省'
        WHEN '130000' THEN '河北省'
        WHEN '210000' THEN '辽宁省'
        WHEN '510000' THEN '四川省'
        WHEN '640000' THEN '宁夏回族自治区'
        WHEN '220000' THEN '吉林省'
        WHEN '350000' THEN '福建省'
        WHEN '420000' THEN '湖北省'
        WHEN '440000' THEN '广东省'
        WHEN '500000' THEN '重庆市'
        WHEN '140000' THEN '山西省'
        WHEN '360000' THEN '江西省'
        WHEN '230000' THEN '黑龙江省'
        WHEN '630000' THEN '青海省'
        WHEN '410000' THEN '河南省'
        WHEN '150000' THEN '内蒙古自治区'
        WHEN '540000' THEN '西藏自治区'
        WHEN '450000' THEN '广西壮族自治区'
        ELSE
            CASE
                WHEN m.`location` IS NULL
                  OR TRIM(CAST(m.`location` AS STRING)) = ''
                  OR TRIM(CAST(m.`location` AS STRING)) RLIKE '^[0-9]+$'
                THEN '未知'
                ELSE CAST(m.`location` AS STRING)
            END
    END AS `location`,
    m.fans_count,
    m.likes_count,
    m.description,
    CASE TRIM(CAST(m.`status` AS STRING))
        WHEN 'active' THEN '活跃'
        WHEN 'inactive' THEN '非活跃'
        WHEN 'incomplete' THEN '信息不完整'
        WHEN 'parsing' THEN '解析中'
        WHEN 'invalided' THEN '失效'
        WHEN '0' THEN '活跃'
        WHEN '1' THEN '非活跃'
        WHEN '2' THEN '信息不完整'
        WHEN '3' THEN '解析中'
        WHEN '4' THEN '失效'
        ELSE CAST(m.`status` AS STRING)
    END AS `status`,
    m.cooperation_types,
    m.requirements,
    m.cooperation_history,
    m.create_time,
    m.update_time,
    m.tenant_id,
    m.del_flag,
    m.join_time,
    m.create_by,
    m.update_by,
    CASE CAST(m.gender AS STRING)
        WHEN '1' THEN '男'
        WHEN '2' THEN '女'
        WHEN '0' THEN '未知'
        ELSE CAST(m.gender AS STRING)
    END AS gender,
    m.level,
    m.organization,
    m.star_map_price,
    m.discount_price,
    m.base_price,
    m.rebate_rate,
    m.content_features,
    m.remark,
    m.cooperation_customer,
    CASE
        WHEN m.cooperation_count IS NULL
          OR TRIM(CAST(m.cooperation_count AS STRING)) = ''
          OR TRIM(CAST(m.cooperation_count AS STRING)) = '\\N'
          OR LOWER(TRIM(CAST(m.cooperation_count AS STRING))) = 'nan'
        THEN CAST(NULL AS BIGINT)
        ELSE CAST(m.cooperation_count AS BIGINT)
    END AS cooperation_count,
    m.avatar_id,
    m.uid,
    m.store_address,
    m.user_id,
    m.star_map_twenty_price,
    m.star_map_sixty_price,
    m.live_sell_level,
    m.video_sell_level,
    m.account_category,
    m.coop_category_preference,
    m.distributable_platform,
    CASE CAST(m.`type` AS STRING)
        WHEN '1' THEN '普通达人'
        WHEN '2' THEN '车垂达人'
        ELSE CAST(m.`type` AS STRING)
    END AS `type`,
    m.cooperation_brands,
    NVL(tg.tag_count, 0) AS tag_count,
    NVL(tg.tag_ids, '') AS tag_ids,
    NVL(tg.tag_names, '') AS tag_names,
    NVL(tg.tag_descriptions, '') AS tag_descriptions,
    NVL(tg.tag_statuses, '') AS tag_statuses,
    NVL(tg.tag_tenant_ids, '') AS tag_tenant_ids,
    NVL(tg.tag_del_flags, '') AS tag_del_flags,
    NVL(tg.tag_create_times, '') AS tag_create_times,
    NVL(tg.tag_update_times, '') AS tag_update_times,
    NVL(tg.tag_create_bys, '') AS tag_create_bys,
    NVL(tg.tag_update_bys, '') AS tag_update_bys,
    NVL(tg.influencer_tag_relation_ids, '') AS influencer_tag_relation_ids,
    NVL(tg.influencer_tag_relation_create_times, '') AS influencer_tag_relation_create_times,
    NVL(tg.influencer_tag_relation_update_times, '') AS influencer_tag_relation_update_times,
    NVL(tg.influencer_tag_relation_tenant_ids, '') AS influencer_tag_relation_tenant_ids,
    NVL(tg.influencer_tag_relation_create_bys, '') AS influencer_tag_relation_create_bys,
    NVL(tg.influencer_tag_relation_update_bys, '') AS influencer_tag_relation_update_bys,
    NVL(tg.influencer_tag_relation_del_flags, '') AS influencer_tag_relation_del_flags,
    NVL(v.total_relation_video_cnt, 0) AS total_relation_video_cnt,
    NVL(v.total_matched_syj_video_cnt, 0) AS total_matched_syj_video_cnt,
    NVL(v.total_project_cnt, 0) AS total_project_cnt,
    NVL(v.total_material_cnt, 0) AS total_material_cnt,
    NVL(v.total_poi_anchor_video_cnt, 0) AS total_poi_anchor_video_cnt,
    NVL(v.total_product_anchor_video_cnt, 0) AS total_product_anchor_video_cnt,
    NVL(v.total_item_pay_gmv, 0) AS total_item_pay_gmv,
    NVL(v.total_item_indirect_pay_gmv, 0) AS total_item_indirect_pay_gmv,
    NVL(v.total_item_pay_gmv_all, 0) AS total_item_pay_gmv_all,
    NVL(v.total_item_pay_cert_cnt, 0) AS total_item_pay_cert_cnt,
    NVL(v.total_item_play_cnt, 0) AS total_item_play_cnt,
    NVL(v.total_valid_item_play_cnt, 0) AS total_valid_item_play_cnt,
    NVL(v.total_enter_poi_detail_cnt, 0) AS total_enter_poi_detail_cnt,
    NVL(v.total_project_detail_show_cnt, 0) AS total_project_detail_show_cnt,
    NVL(v.total_item_comment_cnt, 0) AS total_item_comment_cnt,
    CAST(NVL(v.avg_item_comment_cnt, 0) AS BIGINT) AS avg_item_comment_cnt,
    NVL(v.total_item_like_cnt, 0) AS total_item_like_cnt,
    CAST(NVL(v.avg_item_like_cnt, 0) AS BIGINT) AS avg_item_like_cnt,
    NVL(v.total_valid_item_like_cnt, 0) AS total_valid_item_like_cnt,
    NVL(v.total_item_favourite_cnt, 0) AS total_item_favourite_cnt,
    CAST(NVL(v.avg_item_favourite_cnt, 0) AS BIGINT) AS avg_item_favourite_cnt,
    NVL(v.total_valid_item_favourite_cnt, 0) AS total_valid_item_favourite_cnt,
    NVL(v.total_item_share_cnt, 0) AS total_item_share_cnt,
    NVL(v.total_valid_item_share_cnt, 0) AS total_valid_item_share_cnt,
    NVL(v.total_item_verify_cert_cnt, 0) AS total_item_verify_cert_cnt,
    NVL(v.total_item_verify_gmv, 0) AS total_item_verify_gmv,
    NVL(v.total_item_refund_cert_cnt, 0) AS total_item_refund_cert_cnt,
    NVL(v.total_item_refund_gmv, 0) AS total_item_refund_gmv,
    NVL(v.total_item_verify_commission_amount, 0) AS total_item_verify_commission_amount,
    NVL(v.total_thous_play_pay_gmv, 0) AS total_thous_play_pay_gmv,
    NVL(v.total_item_time_play_duration, 0) AS total_item_time_play_duration,
    CAST(NVL(v.avg_item_time_play_duration, 0) AS BIGINT) AS avg_item_time_play_duration,
    NVL(v.total_item_sec, 0) AS total_item_sec,
    NVL(v.total_top1_actual_amount, 0) AS total_top1_actual_amount,
    NVL(tg.tag_name_1, '') AS tag_name_1,
    NVL(tg.tag_name_2, '') AS tag_name_2,
    NVL(tg.tag_name_3, '') AS tag_name_3,
    NVL(tg.tag_name_4, '') AS tag_name_4,
    NVL(tg.tag_name_5, '') AS tag_name_5,
    NVL(tg.tag_name_6, '') AS tag_name_6,
    NVL(tg.tag_name_7, '') AS tag_name_7,
    NVL(tg.tag_name_8, '') AS tag_name_8,
    NVL(tg.tag_name_9, '') AS tag_name_9,
    NVL(tg.tag_name_10, '') AS tag_name_10
FROM (
    SELECT *
    FROM (
        SELECT
            t.*,
            ROW_NUMBER() OVER (
                PARTITION BY t.id
                ORDER BY t.ds DESC, t.update_time DESC, t.create_time DESC
            ) AS latest_rn
        FROM ods_sales_sales_influencer_final t
        WHERE t.ds > '20260501'
          AND t.id IS NOT NULL
          AND t.account IS NOT NULL
          AND TRIM(t.account) <> ''
          AND NVL(t.del_flag, 0) = 0
          AND (TRIM(t.personal_page_url) <> '' OR t.personal_page_url IS NULL)
    ) main_ranked
    WHERE latest_rn = 1
) m
LEFT JOIN (
    SELECT
        tag_detail.influencer_id,
        COUNT(tag_detail.tag_id) AS tag_count,
        WM_CONCAT(',', CAST(tag_detail.tag_id AS STRING)) AS tag_ids,
        CASE
            WHEN MAX(
                CASE
                    WHEN INSTR(tag_detail.tag_name, '其他') > 0 THEN 1
                    ELSE 0
                END
            ) = 1
            THEN ''
            ELSE WM_CONCAT(',', tag_detail.tag_name)
        END AS tag_names,
        WM_CONCAT(',', NVL(tag_detail.tag_description, '')) AS tag_descriptions,
        WM_CONCAT(',', CAST(tag_detail.tag_status AS STRING)) AS tag_statuses,
        WM_CONCAT(',', CAST(tag_detail.tag_tenant_id AS STRING)) AS tag_tenant_ids,
        WM_CONCAT(',', CAST(tag_detail.tag_del_flag AS STRING)) AS tag_del_flags,
        WM_CONCAT(',', CAST(tag_detail.tag_create_time AS STRING)) AS tag_create_times,
        WM_CONCAT(',', CAST(tag_detail.tag_update_time AS STRING)) AS tag_update_times,
        WM_CONCAT(',', CAST(tag_detail.tag_create_by AS STRING)) AS tag_create_bys,
        WM_CONCAT(',', CAST(tag_detail.tag_update_by AS STRING)) AS tag_update_bys,
        WM_CONCAT(',', CAST(tag_detail.relation_id AS STRING)) AS influencer_tag_relation_ids,
        WM_CONCAT(',', CAST(tag_detail.relation_create_time AS STRING)) AS influencer_tag_relation_create_times,
        WM_CONCAT(',', CAST(tag_detail.relation_update_time AS STRING)) AS influencer_tag_relation_update_times,
        WM_CONCAT(',', CAST(tag_detail.relation_tenant_id AS STRING)) AS influencer_tag_relation_tenant_ids,
        WM_CONCAT(',', CAST(tag_detail.relation_create_by AS STRING)) AS influencer_tag_relation_create_bys,
        WM_CONCAT(',', CAST(tag_detail.relation_update_by AS STRING)) AS influencer_tag_relation_update_bys,
        WM_CONCAT(',', CAST(tag_detail.relation_del_flag AS STRING)) AS influencer_tag_relation_del_flags,
        MAX(CASE WHEN tag_detail.tag_rn = 1 THEN tag_detail.tag_name END) AS tag_name_1,
        MAX(CASE WHEN tag_detail.tag_rn = 2 THEN tag_detail.tag_name END) AS tag_name_2,
        MAX(CASE WHEN tag_detail.tag_rn = 3 THEN tag_detail.tag_name END) AS tag_name_3,
        MAX(CASE WHEN tag_detail.tag_rn = 4 THEN tag_detail.tag_name END) AS tag_name_4,
        MAX(CASE WHEN tag_detail.tag_rn = 5 THEN tag_detail.tag_name END) AS tag_name_5,
        MAX(CASE WHEN tag_detail.tag_rn = 6 THEN tag_detail.tag_name END) AS tag_name_6,
        MAX(CASE WHEN tag_detail.tag_rn = 7 THEN tag_detail.tag_name END) AS tag_name_7,
        MAX(CASE WHEN tag_detail.tag_rn = 8 THEN tag_detail.tag_name END) AS tag_name_8,
        MAX(CASE WHEN tag_detail.tag_rn = 9 THEN tag_detail.tag_name END) AS tag_name_9,
        MAX(CASE WHEN tag_detail.tag_rn = 10 THEN tag_detail.tag_name END) AS tag_name_10
    FROM (
        SELECT
            tag_kept.influencer_id,
            tag_kept.tag_id,
            tag_kept.tag_name,
            tag_kept.tag_description,
            tag_kept.tag_status,
            tag_kept.tag_tenant_id,
            tag_kept.tag_del_flag,
            tag_kept.tag_create_time,
            tag_kept.tag_update_time,
            tag_kept.tag_create_by,
            tag_kept.tag_update_by,
            tag_kept.relation_id,
            tag_kept.relation_create_time,
            tag_kept.relation_update_time,
            tag_kept.relation_tenant_id,
            tag_kept.relation_create_by,
            tag_kept.relation_update_by,
            tag_kept.relation_del_flag,
            ROW_NUMBER() OVER (
                PARTITION BY tag_kept.influencer_id
                ORDER BY tag_kept.tag_id ASC, tag_kept.relation_id ASC
            ) AS tag_rn
        FROM (
            SELECT
                short_tag.influencer_id,
                short_tag.tag_id,
                short_tag.tag_name,
                short_tag.tag_description,
                short_tag.tag_status,
                short_tag.tag_tenant_id,
                short_tag.tag_del_flag,
                short_tag.tag_create_time,
                short_tag.tag_update_time,
                short_tag.tag_create_by,
                short_tag.tag_update_by,
                short_tag.relation_id,
                short_tag.relation_create_time,
                short_tag.relation_update_time,
                short_tag.relation_tenant_id,
                short_tag.relation_create_by,
                short_tag.relation_update_by,
                short_tag.relation_del_flag
            FROM (
                SELECT
                    raw_tag.*,
                    ROW_NUMBER() OVER (
                        PARTITION BY raw_tag.influencer_id, raw_tag.tag_name
                        ORDER BY raw_tag.tag_id ASC, raw_tag.relation_id ASC
                    ) AS same_name_rn
                FROM (
                    SELECT
                        relation_latest.influencer_id,
                        tag_latest.id AS tag_id,
                        REPLACE(
                            REPLACE(TRIM(tag_latest.name), 'vlgo', 'vlog'),
                            'Vlog',
                            'vlog'
                        ) AS tag_name,
                        tag_latest.description AS tag_description,
                        tag_latest.`status` AS tag_status,
                        tag_latest.tenant_id AS tag_tenant_id,
                        tag_latest.del_flag AS tag_del_flag,
                        tag_latest.create_time AS tag_create_time,
                        tag_latest.update_time AS tag_update_time,
                        tag_latest.create_by AS tag_create_by,
                        tag_latest.update_by AS tag_update_by,
                        relation_latest.id AS relation_id,
                        relation_latest.create_time AS relation_create_time,
                        relation_latest.update_time AS relation_update_time,
                        relation_latest.tenant_id AS relation_tenant_id,
                        relation_latest.create_by AS relation_create_by,
                        relation_latest.update_by AS relation_update_by,
                        relation_latest.del_flag AS relation_del_flag
                    FROM (
                        SELECT *
                        FROM (
                            SELECT
                                t.*,
                                ROW_NUMBER() OVER (
                                    PARTITION BY t.influencer_id, t.tag_id
                                    ORDER BY t.ds DESC, t.update_time DESC, t.create_time DESC, t.id DESC
                                ) AS relation_rn
                            FROM ods_sales_sales_influencer_tag t
                            WHERE t.ds > '20260501'
                              AND t.influencer_id IS NOT NULL
                              AND t.tag_id IS NOT NULL
                              AND NVL(t.del_flag, 0) = 0
                        ) relation_ranked
                        WHERE relation_rn = 1
                    ) relation_latest
                    INNER JOIN (
                        SELECT *
                        FROM (
                            SELECT
                                t.*,
                                ROW_NUMBER() OVER (
                                    PARTITION BY t.id
                                    ORDER BY t.ds DESC, t.update_time DESC, t.create_time DESC
                                ) AS tag_latest_rn
                            FROM ods_sales_tag_final t
                            WHERE t.ds > '20260501'
                              AND t.id IS NOT NULL
                              AND NVL(t.del_flag, 0) = 0
                        ) tag_ranked
                        WHERE tag_latest_rn = 1
                    ) tag_latest
                        ON relation_latest.tag_id = tag_latest.id
                    WHERE tag_latest.name IS NOT NULL
                      AND TRIM(tag_latest.name) <> ''
                ) raw_tag
            ) short_tag
            LEFT JOIN (
                SELECT DISTINCT
                    relation_candidate.influencer_id,
                    REPLACE(
                        REPLACE(TRIM(tag_candidate.name), 'vlgo', 'vlog'),
                        'Vlog',
                        'vlog'
                    ) AS tag_name
                FROM ods_sales_sales_influencer_tag relation_candidate
                INNER JOIN (
                    SELECT *
                    FROM (
                        SELECT
                            t.*,
                            ROW_NUMBER() OVER (
                                PARTITION BY t.id
                                ORDER BY t.ds DESC, t.update_time DESC, t.create_time DESC
                            ) AS tag_latest_rn
                        FROM ods_sales_tag_final t
                        WHERE t.ds > '20260501'
                          AND t.id IS NOT NULL
                          AND NVL(t.del_flag, 0) = 0
                    ) tag_ranked
                    WHERE tag_latest_rn = 1
                ) tag_candidate
                    ON relation_candidate.tag_id = tag_candidate.id
                WHERE relation_candidate.ds > '20260501'
                  AND relation_candidate.influencer_id IS NOT NULL
                  AND relation_candidate.tag_id IS NOT NULL
                  AND NVL(relation_candidate.del_flag, 0) = 0
                  AND tag_candidate.name IS NOT NULL
                  AND TRIM(tag_candidate.name) <> ''
            ) longer_tag
                ON short_tag.influencer_id = longer_tag.influencer_id
               AND LENGTH(short_tag.tag_name) < LENGTH(longer_tag.tag_name)
               AND INSTR(longer_tag.tag_name, short_tag.tag_name) > 0
            WHERE short_tag.same_name_rn = 1
              AND longer_tag.tag_name IS NULL
        ) tag_kept
    ) tag_detail
    GROUP BY tag_detail.influencer_id
) tg
    ON m.id = tg.influencer_id
LEFT JOIN (
    SELECT
        relation_latest.influencer_id,
        COUNT(DISTINCT relation_latest.douyin_video_id) AS total_relation_video_cnt,
        COUNT(DISTINCT syj_agg.item_id) AS total_matched_syj_video_cnt,
        COUNT(DISTINCT relation_latest.project_id) AS total_project_cnt,
        COUNT(DISTINCT relation_latest.material_id) AS total_material_cnt,
        SUM(CASE WHEN relation_latest.video_anchor = 1 THEN 1 ELSE 0 END) AS total_poi_anchor_video_cnt,
        SUM(CASE WHEN relation_latest.video_anchor = 2 THEN 1 ELSE 0 END) AS total_product_anchor_video_cnt,
        SUM(NVL(syj_agg.item_pay_gmv, 0)) AS total_item_pay_gmv,
        SUM(NVL(syj_agg.item_indirect_pay_gmv, 0)) AS total_item_indirect_pay_gmv,
        SUM(NVL(syj_agg.item_pay_gmv_all, 0)) AS total_item_pay_gmv_all,
        SUM(NVL(syj_agg.item_pay_cert_cnt, 0)) AS total_item_pay_cert_cnt,
        SUM(NVL(syj_agg.item_play_cnt, 0)) AS total_item_play_cnt,
        SUM(NVL(syj_agg.valid_item_play_cnt, 0)) AS total_valid_item_play_cnt,
        SUM(NVL(syj_agg.enter_poi_detail_cnt, 0)) AS total_enter_poi_detail_cnt,
        SUM(NVL(syj_agg.project_detail_show_cnt, 0)) AS total_project_detail_show_cnt,
        SUM(NVL(syj_agg.item_comment_cnt, 0)) AS total_item_comment_cnt,
        CASE
            WHEN COUNT(DISTINCT syj_agg.item_id) > 0
            THEN CAST(ROUND(
                CAST(SUM(NVL(syj_agg.item_comment_cnt, 0)) AS DECIMAL(38,18))
                / COUNT(DISTINCT syj_agg.item_id), 0
            ) AS BIGINT)
            ELSE CAST(0 AS BIGINT)
        END AS avg_item_comment_cnt,
        SUM(NVL(syj_agg.item_like_cnt, 0)) AS total_item_like_cnt,
        CASE
            WHEN COUNT(DISTINCT syj_agg.item_id) > 0
            THEN CAST(ROUND(
                CAST(SUM(NVL(syj_agg.item_like_cnt, 0)) AS DECIMAL(38,18))
                / COUNT(DISTINCT syj_agg.item_id), 0
            ) AS BIGINT)
            ELSE CAST(0 AS BIGINT)
        END AS avg_item_like_cnt,
        SUM(NVL(syj_agg.valid_item_like_cnt, 0)) AS total_valid_item_like_cnt,
        SUM(NVL(syj_agg.item_favourite_cnt, 0)) AS total_item_favourite_cnt,
        CASE
            WHEN COUNT(DISTINCT syj_agg.item_id) > 0
            THEN CAST(ROUND(
                CAST(SUM(NVL(syj_agg.item_favourite_cnt, 0)) AS DECIMAL(38,18))
                / COUNT(DISTINCT syj_agg.item_id), 0
            ) AS BIGINT)
            ELSE CAST(0 AS BIGINT)
        END AS avg_item_favourite_cnt,
        SUM(NVL(syj_agg.valid_item_favourite_cnt, 0)) AS total_valid_item_favourite_cnt,
        SUM(NVL(syj_agg.item_share_cnt, 0)) AS total_item_share_cnt,
        SUM(NVL(syj_agg.valid_item_share_cnt, 0)) AS total_valid_item_share_cnt,
        SUM(NVL(syj_agg.item_verify_cert_cnt, 0)) AS total_item_verify_cert_cnt,
        SUM(NVL(syj_agg.item_verify_gmv, 0)) AS total_item_verify_gmv,
        SUM(NVL(syj_agg.item_refund_cert_cnt, 0)) AS total_item_refund_cert_cnt,
        SUM(NVL(syj_agg.item_refund_gmv, 0)) AS total_item_refund_gmv,
        SUM(NVL(syj_agg.item_verify_commission_amount, 0)) AS total_item_verify_commission_amount,
        SUM(NVL(syj_agg.thous_play_pay_gmv, 0)) AS total_thous_play_pay_gmv,
        SUM(NVL(syj_agg.item_time_play_duration, 0)) AS total_item_time_play_duration,
        CASE
            WHEN COUNT(DISTINCT syj_agg.item_id) > 0
            THEN CAST(ROUND(
                CAST(SUM(NVL(syj_agg.item_time_play_duration, 0)) AS DECIMAL(38,18))
                / COUNT(DISTINCT syj_agg.item_id), 0
            ) AS BIGINT)
            ELSE CAST(0 AS BIGINT)
        END AS avg_item_time_play_duration,
        SUM(NVL(syj_agg.item_sec, 0)) AS total_item_sec,
        SUM(NVL(syj_agg.top1_actual_amount, 0)) AS total_top1_actual_amount
    FROM (
        SELECT *
        FROM (
            SELECT
                t.*,
                ROW_NUMBER() OVER (
                    PARTITION BY t.influencer_id, t.douyin_video_id
                    ORDER BY t.ds DESC, t.update_time DESC, t.create_time DESC, t.id DESC
                ) AS video_relation_rn
            FROM ods_sales_sales_influencer_coop_project_influencer_video t
            WHERE t.ds > '20260501'
              AND t.influencer_id IS NOT NULL
              AND t.douyin_video_id IS NOT NULL
              AND TRIM(t.douyin_video_id) <> ''
              AND NVL(t.del_flag, 0) = 0
        ) video_relation_ranked
        WHERE video_relation_rn = 1
    ) relation_latest
    LEFT JOIN (
        SELECT
            syj_latest.item_id,
            SUM(syj_latest.item_pay_gmv) AS item_pay_gmv,
            SUM(syj_latest.item_indirect_pay_gmv) AS item_indirect_pay_gmv,
            SUM(syj_latest.item_pay_gmv_all) AS item_pay_gmv_all,
            SUM(syj_latest.item_pay_cert_cnt) AS item_pay_cert_cnt,
            SUM(syj_latest.item_play_cnt) AS item_play_cnt,
            SUM(syj_latest.valid_item_play_cnt) AS valid_item_play_cnt,
            SUM(syj_latest.enter_poi_detail_cnt) AS enter_poi_detail_cnt,
            SUM(syj_latest.project_detail_show_cnt) AS project_detail_show_cnt,
            SUM(syj_latest.item_comment_cnt) AS item_comment_cnt,
            SUM(syj_latest.item_like_cnt) AS item_like_cnt,
            SUM(syj_latest.valid_item_like_cnt) AS valid_item_like_cnt,
            SUM(syj_latest.item_favourite_cnt) AS item_favourite_cnt,
            SUM(syj_latest.valid_item_favourite_cnt) AS valid_item_favourite_cnt,
            SUM(syj_latest.item_share_cnt) AS item_share_cnt,
            SUM(syj_latest.valid_item_share_cnt) AS valid_item_share_cnt,
            SUM(syj_latest.item_verify_cert_cnt) AS item_verify_cert_cnt,
            SUM(syj_latest.item_verify_gmv) AS item_verify_gmv,
            SUM(syj_latest.item_refund_cert_cnt) AS item_refund_cert_cnt,
            SUM(syj_latest.item_refund_gmv) AS item_refund_gmv,
            SUM(syj_latest.item_verify_commission_amount) AS item_verify_commission_amount,
            SUM(syj_latest.thous_play_pay_gmv) AS thous_play_pay_gmv,
            SUM(syj_latest.item_time_play_duration) AS item_time_play_duration,
            SUM(syj_latest.item_sec) AS item_sec,
            SUM(syj_latest.top1_actual_amount) AS top1_actual_amount
        FROM (
            SELECT *
            FROM (
                SELECT
                    t.*,
                    ROW_NUMBER() OVER (
                        PARTITION BY t.item_id, t.time_type, t.start_time, t.end_time
                        ORDER BY t.ds DESC, t.update_time DESC, t.create_time DESC, t.id DESC
                    ) AS syj_rn
                FROM ods_xd_manage_data_syj_talent_video t
                WHERE t.ds > '20260501'
                  AND t.item_id IS NOT NULL
                  AND TRIM(t.item_id) <> ''
            ) syj_ranked
            WHERE syj_rn = 1
        ) syj_latest
        GROUP BY syj_latest.item_id
    ) syj_agg
        ON relation_latest.douyin_video_id = syj_agg.item_id
    GROUP BY relation_latest.influencer_id
) v
    ON m.id = v.influencer_id



