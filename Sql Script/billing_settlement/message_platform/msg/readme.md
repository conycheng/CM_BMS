# billing_settlement/message_platform/msg

计费结算系统目录：billing_settlement/message_platform/msg。

本目录直接包含文件 7 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| p_smsswitch.sql | 短信平台 | 处理标志 N 待处理 Y 成功处理 E 处理错误（m_moinfo） | 2003-05-21 | Kevin | 未记录 | 2003-05-21, 2003-06-05, 2003-04-14, 2003-04-09 |
| sp_cmis_proc_settle.sql | CMIS 信息平台 | 得到用户曾接收的服务类型和条数（sp_cmis_proc_settle） | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_cmis_settle.sql | CMIS 信息平台 | 得到用户曾接收的服务类型和条数（sp_cmis_proc_settle） | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_feesettle_month.sql | BMS 计费结算 | 该过程将m_portsettle_month中的数据按照fee_plan计算后（sp_feesettle_month） | 2003-04-05 | Kevin | 未记录 | 2003-04-05 |
| sp_lossfee_alarm.sql | BMS 计费结算 | sp_lossfee_alarm 该SP当用户的费用除于押金《10%时报警给相关人员（sp_lossfee_alarm） | 2003-05-27 | Kevin | 未记录 | 2003-05-27 |
| table_new030402.txt | BMS 计费结算 | 收费表 m_receipt（m_company） | 2003-04-01 | Kevin | 未记录 | 2003-04-01, 2003-03-25, 2003-03-29 |
| yxtable.sql | 增值服务平台 | 用户上行操作码（g_receiveinfo） | 2003-04-09 | Kevin | 未记录 | 2003-04-09 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
