# billing_settlement/billing

计费结算系统目录：billing_settlement/billing。

本目录直接包含文件 33 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| fee.sql | BMS 计费结算 | SQL 脚本，实现计费结算相关处理（fee）。 | 2003-06-01 | 未知 | 未记录 | 2003-06-01 |
| g_f_gacc.sql | BMS 计费结算 | SQL 脚本，实现计费结算相关处理（f_get_account_company_personal）。 | 1998-02-05 | Robert | 未记录 | 1998-02-05 |
| g_f_gidd.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（f_get_idd）。 | 1997-11-12 | Robert | 未记录 | 1997-11-12 |
| g_f_grm.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（f_get_roam）。 | 1997-11-12 | Robert | 未记录 | 1997-11-12 |
| g_f_gst.sql | BMS 计费结算 | 1 -- 正常; T,5 -- 停机; 8,7,I -- 欠费停机（f_get_status） | 1997-11-12 | Robert | 未记录 | 1997-11-12 |
| g_f_ntsb.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（f_number_convert_stringb）。 | 1998-03-26 | Robert | 未记录 | 1998-03-26 |
| g_hfeein.sql | BMS 计费结算 | SQL 脚本，实现计费结算相关处理（sp_gsm_high_fee_inport）。 | 1998-05-11 | Robert | 未记录 | 1998-05-11 |
| g_mdfee.sql | BMS 计费结算 | 当过户操作时，外地可户过给本地客户时，退保证金（sp_gsm_modify_price） | 1997-07-08 | Robert | KEVIN 98.11.5 | 1997-07-08, 1998-09-05, 1998-11-05, 1998-08-21, 1998-12-03, 1998-11-30 |
| g_sfeein.sql | BMS 计费结算 | SQL 脚本，实现计费结算相关处理（sp_gsm_service_fee_inport）。 | 1997-07-23 | Robert | 未记录 | 1997-07-23 |
| sf_upper.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（sf_upper_str）。 | 1998-03-06 | Kevin At | kevin last time at 1998.03.06 | 1998-03-06 |
| sf_upper_money.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（sf_upper_money）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sf_upp~2.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（sf_upper_money）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_cacu_guarant.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（sp_calu_guarant）。 | 1998-11-04 | Kevin | 未记录 | 1998-11-04, 1998-11-30 |
| sp_calcu_bas.sql | HK 区域接口 | 本SP求每个GSM客户的基值，是实现打1送1的基础（sp_calculate_base_fee） | 1998-12-16 | Kevin | 未记录 | 1998-12-16, 1998-12-17, 1998-12-18 |
| sp_calcu_free.sql | BMS 计费结算 | 该SP实现求出每个客户倒入话费入MONTH_DEBIT_NOTE后算出（sp_calculate_free_amount） | 1998-12-17 | Kevin | kevin 99.3.3包月制客户第一个月按普通用户算 | 1998-12-17, 1998-12-29, 1999-01-20, 1999-03-03 |
| sp_calcu_free_fee.sql | BMS 计费结算 | 该SP实现求出每个客户倒入话费入MONTH_DEBIT_NOTE后算出（sp_calculate_free_amount） | 1998-12-17 | Kevin | 未记录 | 1998-12-17, 1998-12-29 |
| sp_calcu_temp.sql | BMS 计费结算 | 本SP求每个GSM客户的基值，是实现打1送1的基础（sp_calculate_base_fee） | 1998-12-16 | Kevin | 未记录 | 1998-12-16, 1998-12-17, 1998-12-18 |
| sp_calcu_test.sql | BMS 计费结算 | SQL 脚本，实现测试临时相关处理（sp_calcu_test）。 | 1998-12-01 | 未知 | 未记录 | 2026-12-05 |
| sp_cmis_proc_settle.sql | CMIS 信息平台 | sp_cmis_proc_settle 该过程完成每月计费，（sp_cmis_proc_settle） | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_debit_note.sql | BMS 计费结算 | 该过程求每年一月到目前月的应收话费，实收话费，还欠话费，每天更新一次，存（sp_debit_note） | 1998-04-27 | Kevin | kevin 1998.04.27 | 1998-04-27 |
| sp_debit_note_det.sql | BMS 计费结算 | 该过程求每年一月到目前月的应收话费，实收话费，还欠话费的细节，每天更新一次，存（sp_debit_det） | 1998-04-27 | Kevin | kevin 1998.04.27 | 1998-04-27 |
| sp_debit_note_receipt.sql | BMS 计费结算 | 该过程算每日收到的话费，每日欠费停机，强制停机，要求停机数（sp_debit_note_receipt） | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_debit_note_report.sql | BMS 计费结算 | SQL 脚本，实现计费结算相关处理（sp_debit_note_report）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_ers_outprice.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（sp_get_out_price）。 | 1999-05-24 | Kevin | 未记录 | 1999-05-24 |
| sp_feesettle_month.sql | BMS 计费结算 | 该过程将m_portsettle_month中的数据按照fee_plan计算后（sp_feesettle_month） | 2003-04-05 | Kevin | 未记录 | 2003-04-05 |
| sp_fina.sql | BMS 计费结算 | 定义cursor 读取欠费客户资料（send_fina_call） | 1997-03-21 | 未知 | 未记录 | 1997-03-21, 1997-08-18 |
| sp_get_fee_parm.sql | BMS 计费结算 | sp_get_fee_parm 该过程通过给出润迅业务代码，（sp_get_fee_parm） | 2003-03-10 | Kevin | kevin 2003 | 2003-03-10, 2003-05-14 |
| sp_get_fee_parm0507.sql | BMS 计费结算 | sp_get_fee_parm 该过程通过给出润迅业务代码，（sp_get_fee_parm） | 2003-03-10 | Kevin | 未记录 | 2003-03-10 |
| sp_get_feeparm_action.sql | BMS 计费结算 | sp_get_feeparm_action 该过程通过给出操作码，（sp_get_feeparm_action） | 2003-03-10 | Kevin | kevin 2003 | 2003-03-10, 2003-05-14, 2003-05-28 |
| sp_get_feeparm_action0507.sql | BMS 计费结算 | sp_get_feeparm_action 该过程通过给出操作码，（sp_get_feeparm_action） | 2003-03-10 | Kevin | 未记录 | 2003-03-10 |
| sp_inv.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（sp_volid）。 | 1998-07-24 | 未知 | 未记录 | 2026-12-05 |
| sp_m_debit.sql | BMS 计费结算 | SQL 脚本，实现计费结算相关处理（sp_m_debit）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_ret_guarant.sql | BMS 计费结算 | SQL 脚本，实现业务相关处理（sp_return_guarant）。 | 1998-10-14 | Kevin | kevin 98.11.04 | 1998-10-14, 1998-11-04, 1998-11-30 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
