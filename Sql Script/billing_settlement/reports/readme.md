# billing_settlement/reports

计费结算系统目录：billing_settlement/reports。

本目录直接包含文件 7 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| g_report.sql | BMS 计费结算 | SQL 脚本，实现报表统计相关处理（gsm_report_daily）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_check_account.sql | 银行缴费接口 | internet代理服务银行帐号检查（sp_check_account） | 1998-03-19 | Kevin | kevin 98.10.22 | 1998-03-19, 1998-10-22 |
| sp_check_account_bk.sql | 银行缴费接口 | internet代理服务银行帐号检查（sp_check_account） | 1998-03-19 | 未知 | 未记录 | 1998-03-19 |
| sp_portsettle_daily.sql | BMS 报表统计 | 该过程将m_msglog中的数据每天按端口，业务类型，（sp_portsettle_daily） | 2002-09-11 | Kevin | 未记录 | 2002-09-11 |
| sp_portsettle_month.sql | BMS 报表统计 | 该过程将m_portsettle_daily中的数据每月按端口，业务类型，（sp_portsettle_month） | 2002-09-11 | Kevin | 未记录 | 2002-09-11 |
| sp_reply_bank_del.sql | 银行缴费接口 | 银行缴费删除（sp_reply_bank_del） | 2000-03-13 | Windy | 未记录 | 2000-03-13 |
| sp_reply_km_bank_del.txt | 银行缴费接口 | 银行缴费删除（sp_reply_bank_del） | 2000-03-13 | Windy | 未记录 | 2000-03-13 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
