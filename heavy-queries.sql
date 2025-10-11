1. Widget queries

1.1. Rolling
SELECT
  x_structure_level_17_lines.structure_line_id AS dim_1,
  MIN(x_structure_level_17_lines.name) AS dim_1_label,
  MIN(x_structure_level_17_lines.sorting) AS dim_1_sort,
  x_structure_level_18_lines.structure_line_id AS dim_2,
  MIN(x_structure_level_18_lines.name) AS dim_2_label,
  MIN(x_structure_level_18_lines.sorting) AS dim_2_sort,
  x_structure_level_19_lines.structure_line_id AS dim_3,
  MIN(x_structure_level_19_lines.name) AS dim_3_label,
  MIN(x_structure_level_19_lines.sorting) AS dim_3_sort,
  x_structure_level_43_lines.structure_line_id AS dim_4,
  MIN(x_structure_level_43_lines.name) AS dim_4_label,
  MIN(x_structure_level_43_lines.sorting) AS dim_4_sort,
  x_structure_level_114_lines.structure_line_id AS dim_5,
  MIN(x_structure_level_114_lines.name) AS dim_5_label,
  MIN(x_structure_level_114_lines.sorting) AS dim_5_sort,
  x_structure_level_115_lines.structure_line_id AS dim_6,
  MIN(x_structure_level_115_lines.name) AS dim_6_label,
  MIN(x_structure_level_115_lines.sorting) AS dim_6_sort,
  x_structure_level_20_lines.structure_line_id AS dim_7,
  MIN(x_structure_level_20_lines.name) AS dim_7_label,
  MIN(x_structure_level_20_lines.sorting) AS dim_7_sort,
  dates_5.period AS dim_0,
  MIN(dates_5.period) AS dim_0_label,
  MIN(dates_5.period) AS dim_0_sort,
  IFNULL(
    sum(
      transaction_lines_c37.ds_17_amount_neg * IFNULL(currency_rates.rate, 1)
    ),
    0
  ) AS metric_5,
  MD5(
    BRANA_REMOVE_ACCENTS(
      CONCAT(
        IFNULL(
          MIN(x_structure_level_17_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_18_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_19_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_43_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_114_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_115_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_20_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(dates_5.period, "")
      )
    )
  ) AS hash
FROM
  transaction_lines_c37
  JOIN x_mapping_1_lines AS x_mapping_1_lines ON x_mapping_1_lines.id = transaction_lines_c37.mapping_line_id
  AND x_mapping_1_lines.is_invalid = 0
  JOIN x_structure_level_20_lines AS x_structure_level_20_lines ON x_structure_level_20_lines.structure_line_id = x_mapping_1_lines.structure_line_id
  LEFT JOIN gl_accounts AS gl_accounts_16 ON gl_accounts_16.id = transaction_lines_c37.gl_accounts_16_id
  LEFT JOIN journals_tc9 AS journals_14 ON journals_14.id = transaction_lines_c37.journals_14_id
  LEFT JOIN postings_tc1 AS postings_15 ON postings_15.id = transaction_lines_c37.postings_15_id
  LEFT JOIN countries AS countries_1 ON countries_1.id = transaction_lines_c37.countries_1_id
  LEFT JOIN companies AS companies_2 ON companies_2.id = transaction_lines_c37.companies_2_id
  LEFT JOIN x_structure_level_115_lines AS x_structure_level_115_lines ON x_structure_level_115_lines.id = x_structure_level_20_lines.parent_id
  LEFT JOIN x_structure_level_114_lines AS x_structure_level_114_lines ON x_structure_level_114_lines.id = x_structure_level_115_lines.parent_id
  LEFT JOIN x_structure_level_43_lines AS x_structure_level_43_lines ON x_structure_level_43_lines.id = x_structure_level_114_lines.parent_id
  LEFT JOIN x_structure_level_19_lines AS x_structure_level_19_lines ON x_structure_level_19_lines.id = x_structure_level_43_lines.parent_id
  LEFT JOIN x_structure_level_18_lines AS x_structure_level_18_lines ON x_structure_level_18_lines.id = x_structure_level_19_lines.parent_id
  LEFT JOIN x_structure_level_17_lines AS x_structure_level_17_lines ON x_structure_level_17_lines.id = x_structure_level_18_lines.parent_id
  LEFT JOIN dates AS dates ON dates.id = transaction_lines_c37.dates_5_id
  LEFT JOIN dossiers AS dossiers_3 ON dossiers_3.id = transaction_lines_c37.dossiers_3_id
  LEFT JOIN currency_rates AS currency_rates ON currency_rates.date = IF(
    transaction_lines_c37.date > CURDATE(),
    CONCAT(YEAR(CURDATE()), "-", MONTH(CURDATE()), "-01"),
    transaction_lines_c37.date
  )
  AND currency_rates.currency_code_from = dossiers_3.currency_code
  AND currency_rates.currency_code_to = "SEK"
  AND currency_rates.type = "ytd_average"
  JOIN data_range_results AS dates_5 ON transaction_lines_c37.date BETWEEN dates_5.start_date
  AND dates_5.end_date
  AND transaction_lines_c37.date >= "2025-01-01"
  AND transaction_lines_c37.date <= "2025-08-01"
WHERE
  (gl_accounts_16.code NOT LIKE "%61%")
  AND (
    (
      journals_14.is_cf_correction = 0
      OR journals_14.is_cf_correction IS NULL
    )
  )
  AND (
    postings_15.app_id = 1
    OR postings_15.app_id IS NULL
  )
  AND (
    postings_15.cta_extref = ""
    OR postings_15.cta_extref = "SEK"
  )
  AND (postings_15.conso_group_id IS NULL)
  AND (countries_1.region IN ("eastern asia", "north america"))
  AND (companies_2.group_company = "group working b")
  AND (postings_15.is_ic_elimination = 0)
GROUP BY
  x_structure_level_17_lines.structure_line_id,
  x_structure_level_18_lines.structure_line_id,
  x_structure_level_19_lines.structure_line_id,
  x_structure_level_43_lines.structure_line_id,
  x_structure_level_114_lines.structure_line_id,
  x_structure_level_115_lines.structure_line_id,
  x_structure_level_20_lines.structure_line_id,
  dates_5.period

1.2. Pivot
  SELECT
  x_structure_level_17_lines.structure_line_id AS dim_1,
  MIN(x_structure_level_17_lines.name) AS dim_1_label,
  MIN(x_structure_level_17_lines.sorting) AS dim_1_sort,
  x_structure_level_18_lines.structure_line_id AS dim_2,
  MIN(x_structure_level_18_lines.name) AS dim_2_label,
  MIN(x_structure_level_18_lines.sorting) AS dim_2_sort,
  x_structure_level_19_lines.structure_line_id AS dim_3,
  MIN(x_structure_level_19_lines.name) AS dim_3_label,
  MIN(x_structure_level_19_lines.sorting) AS dim_3_sort,
  x_structure_level_43_lines.structure_line_id AS dim_4,
  MIN(x_structure_level_43_lines.name) AS dim_4_label,
  MIN(x_structure_level_43_lines.sorting) AS dim_4_sort,
  x_structure_level_114_lines.structure_line_id AS dim_5,
  MIN(x_structure_level_114_lines.name) AS dim_5_label,
  MIN(x_structure_level_114_lines.sorting) AS dim_5_sort,
  x_structure_level_115_lines.structure_line_id AS dim_6,
  MIN(x_structure_level_115_lines.name) AS dim_6_label,
  MIN(x_structure_level_115_lines.sorting) AS dim_6_sort,
  x_structure_level_20_lines.structure_line_id AS dim_7,
  MIN(x_structure_level_20_lines.name) AS dim_7_label,
  MIN(x_structure_level_20_lines.sorting) AS dim_7_sort,
  IFNULL(companies_2.id, 0) AS dim_0,
  MIN(IFNULL(companies_2.name, ("(Empty)"))) AS dim_0_label,
  MIN(companies_2.name) AS dim_0_sort,
  IFNULL(
    sum(
      transaction_lines_c32.ds_17_amount_neg * IFNULL(currency_rates.rate, 1)
    ),
    0
  ) AS metric_9,
  MD5(
    BRANA_REMOVE_ACCENTS(
      CONCAT(
        IFNULL(
          MIN(x_structure_level_17_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_18_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_19_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_43_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_114_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_115_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(
          MIN(x_structure_level_20_lines.structure_line_id),
          ""
        ),
        "_#_",
        IFNULL(MIN(companies_2.id), "")
      )
    )
  ) AS hash
FROM
  transaction_lines_c32
  JOIN x_structure_level_20_lines AS x_structure_level_20_lines ON x_structure_level_20_lines.structure_line_id = transaction_lines_c32.structure_line_id
  LEFT JOIN journals_tc9 AS journals_14 ON journals_14.id = transaction_lines_c32.journals_14_id
  LEFT JOIN postings_tc1 AS postings_15 ON postings_15.id = transaction_lines_c32.postings_15_id
  LEFT JOIN countries AS countries_1 ON countries_1.id = transaction_lines_c32.countries_1_id
  LEFT JOIN companies AS companies_2 ON companies_2.id = transaction_lines_c32.companies_2_id
  LEFT JOIN x_structure_level_115_lines AS x_structure_level_115_lines ON x_structure_level_115_lines.id = x_structure_level_20_lines.parent_id
  LEFT JOIN x_structure_level_114_lines AS x_structure_level_114_lines ON x_structure_level_114_lines.id = x_structure_level_115_lines.parent_id
  LEFT JOIN x_structure_level_43_lines AS x_structure_level_43_lines ON x_structure_level_43_lines.id = x_structure_level_114_lines.parent_id
  LEFT JOIN x_structure_level_19_lines AS x_structure_level_19_lines ON x_structure_level_19_lines.id = x_structure_level_43_lines.parent_id
  LEFT JOIN x_structure_level_18_lines AS x_structure_level_18_lines ON x_structure_level_18_lines.id = x_structure_level_19_lines.parent_id
  LEFT JOIN x_structure_level_17_lines AS x_structure_level_17_lines ON x_structure_level_17_lines.id = x_structure_level_18_lines.parent_id
  LEFT JOIN dossiers AS dossiers_3 ON dossiers_3.id = transaction_lines_c32.dossiers_3_id
  LEFT JOIN dates AS dates ON dates.id = transaction_lines_c32.dates_5_id
  LEFT JOIN currency_rates AS currency_rates ON currency_rates.date = IF(
    transaction_lines_c32.date > CURDATE(),
    CONCAT(YEAR(CURDATE()), "-", MONTH(CURDATE()), "-01"),
    transaction_lines_c32.date
  )
  AND currency_rates.currency_code_from = dossiers_3.currency_code
  AND currency_rates.currency_code_to = "SEK"
  AND currency_rates.type = "ytd_average"
  JOIN data_range_results AS dates_5 ON transaction_lines_c32.date BETWEEN dates_5.start_date
  AND dates_5.end_date
  AND transaction_lines_c32.date >= "2025-01-01"
  AND transaction_lines_c32.date <= "2025-08-01"
WHERE
  (
    (
      journals_14.is_cf_correction = 0
      OR journals_14.is_cf_correction IS NULL
    )
  )
  AND (
    postings_15.app_id = 1
    OR postings_15.app_id IS NULL
  )
  AND (
    postings_15.cta_extref = ""
    OR postings_15.cta_extref = "SEK"
  )
  AND (postings_15.conso_group_id IS NULL)
  AND (countries_1.region IN ("eastern asia", "north america"))
  AND (companies_2.group_company = "group working b")
  AND (postings_15.is_ic_elimination = 0)
GROUP BY
  x_structure_level_17_lines.structure_line_id,
  x_structure_level_18_lines.structure_line_id,
  x_structure_level_19_lines.structure_line_id,
  x_structure_level_43_lines.structure_line_id,
  x_structure_level_114_lines.structure_line_id,
  x_structure_level_115_lines.structure_line_id,
  x_structure_level_20_lines.structure_line_id,
  IFNULL(companies_2.id, 0)

1.3. Operations
  SELECT
  dates_5.period AS dim_0,
  MIN(dates_5.period) AS dim_0_label,
  MIN(dates_5.period) AS dim_0_sort,
  IFNULL(
    sum(y_fact_budget_headcount_wages_192.total_cost),
    0
  ) AS metric_5,
  MD5(
    BRANA_REMOVE_ACCENTS(CONCAT(IFNULL(dates_5.period, "")))
  ) AS hash
FROM
  y_fact_budget_headcount_wages AS y_fact_budget_headcount_wages_192
  LEFT JOIN y_budget_headcount AS y_budget_headcount_191 ON y_fact_budget_headcount_wages_192.dossier_id = y_budget_headcount_191.dossier_id
  AND y_fact_budget_headcount_wages_192.budget_headcount_extref = y_budget_headcount_191.extref
  JOIN dates AS dates ON dates.date = y_fact_budget_headcount_wages_192.wage_date
  JOIN data_range_results AS dates_5 ON dates.date BETWEEN dates_5.start_date
  AND dates_5.end_date
  AND dates.date >= "2024-09-01"
  AND dates.date <= "2025-08-31"
WHERE
  (
    y_budget_headcount_191.department_extref IN ("cs", "it")
  )
GROUP BY
  dates_5.period

1.4. Conso flat table
SELECT
  MIN(transaction_lines_c59.id) AS id,
  x_structure_level_33_lines.name AS c_193,
  x_structure_level_34_lines.name AS c_221,
  x_structure_level_36_lines.name AS c_224,
  transaction_lines_c59.date AS c_179,
  companies_2.name AS c_180,
  dossiers_3.code AS c_218,
  ic_partners_10.partner_name AS c_191,
  cost_centers_6.name AS c_181,
  cost_units_7.name AS c_182,
  y_project_task_37.project_grouping AS c_189,
  journals_14.code AS c_183,
  journals_14.name AS c_190,
  gl_accounts_16.code AS c_184,
  gl_accounts_16.name AS c_185,
  SUM(
    transaction_lines_c59.ds_17_amount_neg * IFNULL(currency_rates.rate, 1)
  ) AS c_186,
  SUM(transaction_lines_c59.ds_17_amount_neg) AS c_186_original,
  MIN(dossiers_3.currency_code) AS original_currency_code,
  MIN("dossiers") AS original_currency_source
FROM
  transaction_lines_c59
  JOIN x_structure_level_36_lines AS x_structure_level_36_lines ON x_structure_level_36_lines.structure_line_id = transaction_lines_c59.structure_line_id
  LEFT JOIN x_structure_level_38_lines AS x_structure_level_38_lines ON x_structure_level_38_lines.id = x_structure_level_36_lines.parent_id
  LEFT JOIN x_structure_level_35_lines AS x_structure_level_35_lines ON x_structure_level_35_lines.id = x_structure_level_38_lines.parent_id
  LEFT JOIN x_structure_level_34_lines AS x_structure_level_34_lines ON x_structure_level_34_lines.id = x_structure_level_35_lines.parent_id
  LEFT JOIN x_structure_level_33_lines AS x_structure_level_33_lines ON x_structure_level_33_lines.id = x_structure_level_34_lines.parent_id
  LEFT JOIN postings_tc11 AS postings_15 ON postings_15.id = transaction_lines_c59.postings_15_id
  LEFT JOIN companies AS companies_2 ON companies_2.id = transaction_lines_c59.companies_2_id
  LEFT JOIN dossiers AS dossiers_3 ON dossiers_3.id = transaction_lines_c59.dossiers_3_id
  LEFT JOIN ic_partners AS ic_partners_10 ON ic_partners_10.id = transaction_lines_c59.ic_partners_10_id
  LEFT JOIN cost_centers AS cost_centers_6 ON cost_centers_6.id = transaction_lines_c59.cost_centers_6_id
  LEFT JOIN cost_units AS cost_units_7 ON cost_units_7.id = transaction_lines_c59.cost_units_7_id
  LEFT JOIN y_project_task_tc10 AS y_project_task_37 ON y_project_task_37.id = transaction_lines_c59.y_project_task_37_id
  LEFT JOIN journals AS journals_14 ON journals_14.id = transaction_lines_c59.journals_14_id
  LEFT JOIN gl_accounts AS gl_accounts_16 ON gl_accounts_16.id = transaction_lines_c59.gl_accounts_16_id
  LEFT JOIN dates AS dates ON dates.id = transaction_lines_c59.dates_5_id
  LEFT JOIN currency_rates AS currency_rates ON currency_rates.date = IF(
    transaction_lines_c59.date > CURDATE(),
    CONCAT(YEAR(CURDATE()), "-", MONTH(CURDATE()), "-01"),
    transaction_lines_c59.date
  )
  AND currency_rates.currency_code_from = dossiers_3.currency_code
  AND currency_rates.currency_code_to = "EUR"
  AND currency_rates.type = "month_closing"
  JOIN (
    SELECT
      GREATEST(
        MIN(conso_ranges.start_date),
        MIN(sub_dates.date)
      ) AS start_date,
      LEAST(MAX(conso_ranges.end_date), MAX(sub_dates.date)) AS end_date,
      sub_dates.year_month AS period,
      dossiers.id AS dossier_id
    FROM
      dates_tc4 AS sub_dates
      JOIN conso_periods AS conso_periods ON conso_periods.app_id = 9
      AND sub_dates.date >= conso_periods.start_date
      AND sub_dates.date <= conso_periods.end_date
      LEFT JOIN conso_company_period_totals AS conso_company_period_totals ON conso_company_period_totals.conso_period_id = conso_periods.id
      JOIN dossiers AS dossiers ON (
        dossiers.company_id = conso_company_period_totals.company_id
        OR dossiers.conso_group_id IN (
          SELECT
            conso_groups.id
          FROM
            conso_groups AS conso_groups
            JOIN conso_levels AS conso_levels ON conso_levels.id = conso_groups.conso_level_id
          WHERE
            conso_levels.app_id = 9
        )
      )
      LEFT JOIN (
        SELECT
          ccpt.conso_group_id,
          ccpt.company_id,
          MIN(cp.start_date) as start_date,
          MAX(cp.end_date) as end_date
        FROM
          conso_company_period_totals AS ccpt
          JOIN conso_periods AS cp on cp.id = ccpt.conso_period_id
        WHERE
          ccpt.control_percentage > 0
        GROUP BY
          ccpt.conso_group_id,
          ccpt.company_id
      ) AS conso_ranges ON conso_ranges.conso_group_id = conso_company_period_totals.conso_group_id
      AND conso_ranges.company_id = conso_company_period_totals.company_id
    WHERE
      sub_dates.year_month >= "202508"
      AND sub_dates.year_month <= "202508"
      AND (
        (conso_company_period_totals.conso_group_id = 36)
        OR dossiers.conso_group_id IS NOT NULL
      )
    GROUP BY
      sub_dates.year_month,
      dossiers.id
  ) dates_5 ON transaction_lines_c59.date BETWEEN dates_5.start_date
  AND dates_5.end_date
  AND dossiers_3.id = dates_5.dossier_id
WHERE
  (
    postings_15.app_id = 9
    OR postings_15.app_id IS NULL
  )
  AND (
    postings_15.cta_extref = ""
    OR postings_15.cta_extref = "EUR"
  )
  AND (
    postings_15.conso_group_id = 36
    OR postings_15.conso_group_id IS NULL
  )
  AND (postings_15.is_ic_elimination = 0)
  AND (
    dates_5.period >= 202508
    AND dates_5.period <= 202508
  )
GROUP BY
  c_193,
  c_221,
  c_224,
  c_179,
  c_180,
  c_218,
  c_191,
  c_181,
  c_182,
  c_189,
  c_183,
  c_190,
  c_184,
  c_185
LIMIT
  201 OFFSET 0

2. Heavy finance queries
2.1. CTA4

SELECT
  dates.year_month,
  transaction_lines.gl_account_extref,
  postings.app_id,
  postings.conso_group_id,
  postings.original_conso_group_id,
  postings.is_ic_elimination,
  postings.original_journal_extref,
  postings.conso_journal_extref,
  IF(
    accounts.ic_company_id <> 0
    AND gl_accounts.is_ic_excluded = 0
    AND (
      postings.date >= companies.ic_start_date
      AND postings.date >= partner.ic_start_date
    )
    AND (
      postings.date <= companies.ic_end_date
      AND postings.date <= partner.ic_end_date
    ),
    accounts.extref,
    ""
  ) AS account_extref,
  transaction_lines.cost_center_extref,
  SUM(
    IFNULL(
      (
        (
          transaction_lines.amount * pl_currency_rates_month.rate
        ) - (
          transaction_lines.amount * prev_month_pl_currency_rates.rate
        )
      ) / pl_currency_rates_month.rate,
      0
    )
  ) AS amount,
  SUM(
    IFNULL(
      (
        transaction_lines.amount * pl_currency_rates_month.rate
      ) - (
        transaction_lines.amount * prev_month_pl_currency_rates.rate
      ),
      0
    )
  ) AS doc_amount
FROM
  transaction_lines
  JOIN dossiers ON dossiers.id = transaction_lines.dossier_id
  JOIN postings ON postings.dossier_id = dossiers.id
  AND postings.extref = transaction_lines.posting_extref
  JOIN gl_accounts ON gl_accounts.dossier_id = dossiers.parent_dossier_id
  AND gl_accounts.extref = transaction_lines.gl_account_extref
  LEFT JOIN accounts ON accounts.dossier_id = dossiers.parent_dossier_id
  AND accounts.extref = transaction_lines.account_extref
  JOIN (
    SELECT
      dates.year,
      dates.year_month,
      book_years.year AS book_year,
      dates.date AS cur_date,
      CASE
        WHEN year_ytd_avg.start_date <= book_years_min_max.start_date THEN book_years_min_max.start_date
        ELSE year_ytd_avg.start_date
      END AS first_date,
      year_ytd_avg.end_date AS last_date
    FROM
      dates
      JOIN (
        SELECT
          dates.year,
          MIN(date_sequences_moving.date) AS start_date,
          MAX(date_sequences_moving.date) AS end_date
        FROM
          dates
          JOIN date_sequences ON date_sequences.date = dates.date
          JOIN date_sequences date_sequences_moving ON right(date_sequences_moving.date, 2) = "01"
          AND date_sequences_moving.year_month_order = date_sequences.year_month_order + 1 - 1
        WHERE
          RIGHT(dates.date, 2) = "01"
        GROUP BY
          dates.year
      ) year_ytd_avg ON year_ytd_avg.start_date <= dates.date
      AND year_ytd_avg.end_date >= dates.date
      JOIN (
        SELECT
          MIN(start_date) AS start_date,
          MAX(end_date) AS end_date
        FROM
          book_years
        WHERE
          dossier_id = 49
      ) book_years_min_max ON book_years_min_max.start_date <= dates.date
      AND book_years_min_max.end_date >= dates.date
      JOIN book_years ON book_years.dossier_id = 49
      AND book_years.start_date <= dates.date
      AND book_years.end_date >= dates.date
    WHERE
      right(dates.date, 2) = "01"
    ORDER BY
      dates.date
  ) dates ON postings.date >= dates.first_date
  AND postings.date <= dates.last_date
  JOIN currency_rates AS prev_month_pl_currency_rates ON prev_month_pl_currency_rates.currency_code_from = dossiers.currency_code
  AND prev_month_pl_currency_rates.currency_code_to = "SEK"
  AND prev_month_pl_currency_rates.date = DATE_SUB(dates.cur_date, INTERVAL 1 MONTH)
  AND prev_month_pl_currency_rates.type = "ytd_average"
  AND prev_month_pl_currency_rates.date >= postings.date
  JOIN currency_rates AS pl_currency_rates_month ON pl_currency_rates_month.currency_code_from = dossiers.currency_code
  AND pl_currency_rates_month.currency_code_to = "SEK"
  AND pl_currency_rates_month.date = dates.cur_date
  AND pl_currency_rates_month.type = "ytd_average"
  LEFT JOIN workflows ON transaction_lines.workflow_id = workflows.id
  LEFT JOIN adjustment_journals ON workflows.adjustment_journal_id = adjustment_journals.id
  LEFT JOIN companies partner ON partner.id = accounts.ic_company_id
  LEFT JOIN companies ON companies.id = dossiers.company_id
WHERE
  postings.cta_extref = ""
  AND (
    (
      gl_accounts.statement = "income"
      AND gl_accounts.is_historical_currency_rate = 0
    )
    OR gl_accounts.extref = "bs_result_current_period"
  )
  AND dossiers.id = 49
  AND postings.book_year >= 2024
  AND (
    workflows.id IS NULL
    OR adjustment_journals.ref NOT IN ("ic", "auto")
  )
GROUP BY
  dates.year_month,
  transaction_lines.gl_account_extref,
  postings.app_id,
  postings.conso_group_id,
  postings.original_conso_group_id,
  postings.is_ic_elimination,
  postings.original_journal_extref,
  postings.conso_journal_extref,
  IF(
    accounts.ic_company_id <> 0
    AND gl_accounts.is_ic_excluded = 0
    AND (
      postings.date >= companies.ic_start_date
      AND postings.date >= partner.ic_start_date
    )
    AND (
      postings.date <= companies.ic_end_date
      AND postings.date <= partner.ic_end_date
    ),
    accounts.extref,
    ""
  ),
  transaction_lines.cost_center_extref
HAVING
  SUM(amount) != 0

2.2. Cluster table

INSERT
  IGNORE INTO x_cluster_e8d3caf5ae951a92f9a99bf47396f0fc (
    dossier_id,
    currency_code,
    ds_10_tc_45,
    dl_1,
    dl_2,
    dl_3,
    dl_17,
    hash
  )
SELECT
  IFNULL(dossiers_3.id, 0) AS dossier_id,
  LOWER(IFNULL(dossiers_3.currency_code, "")) AS currency_code,
  LOWER(IFNULL(ic_partners_10.ic_crosscheck_name, "")) AS ds_10_tc_45,
  LOWER(IFNULL(companies_2.name, "")) AS dl_1,
  LOWER(IFNULL(cost_centers_6.code, "")) AS dl_2,
  LOWER(IFNULL(cost_units_7.code, "")) AS dl_3,
  null AS dl_17,
  MD5(
    CONCAT(
      IFNULL(MIN(dossiers_3.id), ""),
      "_#_",
      IFNULL(LOWER(MIN(dossiers_3.currency_code)), ""),
      "_#_",
      IFNULL(LOWER(MIN(ic_partners_10.ic_crosscheck_name)), ""),
      "_#_",
      IFNULL(LOWER(MIN(companies_2.name)), ""),
      "_#_",
      IFNULL(LOWER(MIN(cost_centers_6.code)), ""),
      "_#_",
      IFNULL(LOWER(MIN(cost_units_7.code)), ""),
      "_#_",
      ""
    )
  ) AS hash
FROM
  transaction_lines AS transaction_lines_17
  LEFT JOIN gl_accounts AS gl_accounts_16 ON transaction_lines_17.parent_dossier_id = gl_accounts_16.dossier_id
  AND transaction_lines_17.gl_account_extref = gl_accounts_16.extref
  LEFT JOIN accounts AS accounts_11 ON transaction_lines_17.parent_dossier_id = accounts_11.dossier_id
  AND transaction_lines_17.account_extref = accounts_11.extref
  LEFT JOIN postings AS postings_15 ON transaction_lines_17.dossier_id = postings_15.dossier_id
  AND transaction_lines_17.posting_extref = postings_15.extref
  JOIN dossiers AS dossiers_3 ON transaction_lines_17.dossier_id = dossiers_3.id
  LEFT JOIN ic_partners AS ic_partners_10 ON accounts_11.dossier_id = ic_partners_10.dossier_id
  AND accounts_11.ic_company_id = ic_partners_10.partner_id
  LEFT JOIN companies AS companies_2 ON dossiers_3.company_id = companies_2.id
  LEFT JOIN cost_centers AS cost_centers_6 ON transaction_lines_17.parent_dossier_id = cost_centers_6.dossier_id
  AND transaction_lines_17.cost_center_extref = cost_centers_6.extref
  LEFT JOIN cost_units AS cost_units_7 ON transaction_lines_17.parent_dossier_id = cost_units_7.dossier_id
  AND transaction_lines_17.cost_unit_extref = cost_units_7.extref
WHERE
  (gl_accounts_16.is_ic_excluded = 0)
  AND (accounts_11.ic_company_id != 0)
  AND (postings_15.type != "opening_balance")
  AND (postings_15.conso_group_id IS NULL)
  AND (
    dossiers_3.id IN (49, 50, 51, 52)
    OR dossiers_3.id IS NULL
  )
GROUP BY
  IFNULL(dossiers_3.id, 0),
  LOWER(IFNULL(dossiers_3.currency_code, "")),
  LOWER(IFNULL(ic_partners_10.ic_crosscheck_name, "")),
  LOWER(IFNULL(companies_2.name, "")),
  LOWER(IFNULL(cost_centers_6.code, "")),
  LOWER(IFNULL(cost_units_7.code, ""))

2.3. IC GL accounts workflow

SELECT
  concat('ic_gl_', p.date, '_', p.cta_extref) as posting_extref,
  p.date,
  p.conso_group_id,
  p.original_journal_extref,
  p.cta_extref,
  t.entry_nr,
  t.gl_account_extref,
  gl_acc.account_extref as account_extref,
  t.project_extref,
  t.employee_extref,
  t.cost_center_extref,
  t.cost_unit_extref,
  t.analytical_1,
  t.analytical_2,
  t.analytical_3,
  t.description,
  t.transaction_type,
  t.amount,
  t.amount_neg,
  t.debit,
  t.credit,
  t.doc_debit,
  t.doc_credit,
  0 as is_ic_elimination
FROM
  transaction_lines t
  INNER JOIN dossiers d on d.id = t.dossier_id
  INNER JOIN companies c on c.id = d.company_id
  INNER JOIN postings p on p.dossier_id = d.id
  and p.extref = t.posting_extref
  INNER JOIN gl_accounts gl_acc on gl_acc.dossier_id = d.parent_dossier_id
  and gl_acc.extref = t.gl_account_extref
  LEFT JOIN accounts a on a.dossier_id = d.parent_dossier_id
  and a.extref = t.account_extref
  INNER JOIN accounts a_gl on a_gl.dossier_id = d.parent_dossier_id
  and a_gl.extref = gl_acc.account_extref
  INNER JOIN companies partner on partner.id = a_gl.ic_company_id
  LEFT JOIN ic_excluded_transaction_lines ic_excl_t on ic_excl_t.dossier_id = t.dossier_id
  and ic_excl_t.transaction_line_extref = t.extref
WHERE
  d.id = 49
  AND p.book_year >= 2024
  AND a.ic_company_id is null
  AND a_gl.ic_company_id is not null
  AND ic_excl_t.dossier_id is null
  AND (
    p.journal_extref not in (
      'brana_ic',
      'brana_ic_gl',
      'brana_ic_corr',
      'brana_ic_sdc',
      'brana_ic_edc',
      'brana_auto',
      'brana_auto_own'
    )
    or p.workflow_id is null
  )
  AND p.conso_group_id is null
UNION ALL
SELECT
  concat('ic_gl_', p.date, '_', p.cta_extref) as posting_extref,
  p.date,
  p.conso_group_id,
  p.original_journal_extref,
  p.cta_extref,
  t.entry_nr,
  t.gl_account_extref,
  t.account_extref as account_extref,
  t.project_extref,
  t.employee_extref,
  t.cost_center_extref,
  t.cost_unit_extref,
  t.analytical_1,
  t.analytical_2,
  t.analytical_3,
  t.description,
  t.transaction_type,
  t.amount_neg as amount,
  t.amount as amount_neg,
  t.credit as debit,
  t.debit as credit,
  t.doc_credit as doc_debit,
  t.doc_debit as doc_credit,
  0 as is_ic_elimination
FROM
  transaction_lines t
  INNER JOIN dossiers d on d.id = t.dossier_id
  INNER JOIN companies c on c.id = d.company_id
  INNER JOIN postings p on p.dossier_id = d.id
  and p.extref = t.posting_extref
  INNER JOIN gl_accounts gl_acc on gl_acc.dossier_id = d.parent_dossier_id
  and gl_acc.extref = t.gl_account_extref
  LEFT JOIN accounts a on a.dossier_id = d.parent_dossier_id
  and a.extref = t.account_extref
  INNER JOIN accounts a_gl on a_gl.dossier_id = d.parent_dossier_id
  and a_gl.extref = gl_acc.account_extref
  INNER JOIN companies partner on partner.id = a_gl.ic_company_id
  LEFT JOIN ic_excluded_transaction_lines ic_excl_t on ic_excl_t.dossier_id = t.dossier_id
  and ic_excl_t.transaction_line_extref = t.extref
WHERE
  t.dossier_id = 49
  AND p.book_year >= 2024
  AND a.ic_company_id is null
  AND a_gl.ic_company_id is not null
  AND ic_excl_t.dossier_id is null
  AND (
    p.journal_extref not in (
      'brana_ic',
      'brana_ic_gl',
      'brana_ic_corr',
      'brana_ic_sdc',
      'brana_ic_edc',
      'brana_auto',
      'brana_auto_own'
    )
    or p.workflow_id is null
  )
  AND p.conso_group_id is null