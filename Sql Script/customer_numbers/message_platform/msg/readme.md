# customer_numbers/message_platform/msg

客户与号码管理目录：customer_numbers/message_platform/msg。

本目录直接包含文件 15 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| information_platform_phase1_newtable.txt | CMIS 信息平台 | (6).call_msg是申请该服务时的出柯语,告诉用户已开通该服务（m_sertype） | 2001-07-01 | 未知 | 未记录 | 2001-12-06, 2001-12-13, 2002-01-21, 2002-08-09, 2002-09-11, 2001-04-29 |
| sp_callinfo.sql | BMS 客户管理 | sp_call_info 接收从呼叫中心传入的信息（sp_call_info） | 2002-02-04 | Kevin | 未记录 | 2002-02-04 |
| sp_check_input_old.sql | 增值服务平台 | sp_check_input 该过程给sp_get_game_info调用，完成（sp_check_input） | 2002-12-16 | Kevin | kevin 2003 | 2002-12-16, 2003-03-26 |
| sp_check_msgfee.sql | BMS 客户管理 | SQL 脚本，实现短信消息相关处理（sp_check_msgfee）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_cmis_proc_batch_new.sql | HK 区域接口 | 该过程被119.237的info_server 8000进程调用（sp_cmis_proc_batch） | 2002-03-15 | Kevin | xu yongzhi 2003-06-25 增加处理多个号 | 2002-03-15, 2002-05-29, 2002-07-18, 2003-03-29, 2004-04-03, 2003-06-25 |
| sp_cmis_proc_batch_newbk.sql | HK 区域接口 | 该过程被119.237的info_server 8000进程调用（sp_cmis_proc_batch_new） | 2002-03-15 | Kevin | 未记录 | 2002-03-15, 2002-05-29, 2002-07-18, 2003-03-29, 2002-04-23, 2002-07-19 |
| sp_cmis_proc_forecast.sql | CMIS 信息平台 | 该过程完成福建联通手机用户定制福建天气预报后，出柯短信用（sp_cmis_proc_forecast） | 2002-05-30 | Zhangjiankun | Gaozhi 2002 | 2002-05-30, 2002-07-03, 2002-09-28 |
| sp_cmis_proc_forecast_fj.sql | CMIS 信息平台 | 该过程完成福建联通手机用户定制福建天气预报后，出柯短信用（sp_cmis_proc_forecast_fj） | 2002-05-30 | Zhangjiankun | Gaozhi 2002 | 2002-05-30, 2002-07-03, 2002-09-28 |
| sp_cmis_proc_forecast_gz_bk.sql | CMIS 信息平台 | 该过程完成定制广州天气预报后，出柯短信用（sp_cmis_proc_forecast_gz） | 2002-05-30 | Zhangjiankun | Gaozhi 2002 | 2002-05-30, 2002-07-03, 2002-10-04 |
| sp_cmis_proc_warn.sql | CMIS 信息平台 | 该过程被119.237的timer.ini进程调用（sp_cmis_proc_warn） | 2002-05-31 | 未知 | 未记录 | 2002-05-31 |
| sp_get_dc_info.sql | BMS 客户管理 | sp_get_dc_info 该过程给default.svc调用，完成（sp_get_dc_info） | 2002-12-16 | Kevin | 未记录 | 2002-12-16 |
| sp_get_help_info_lt.sql | BMS 客户管理 | sp_get_help_info_one 提供帮助服务用,给出该客户定制的菜单,用户输入0000（sp_get_help_info_lt） | 2003-05-15 | Kevin | 未记录 | 2003-05-15, 2003-05-21 |
| sp_get_help_info_one.sql | BMS 客户管理 | sp_get_help_info_one 提供帮助服务用,给出该客户定制的菜单,用户输入0000（sp_get_help_info_one） | 2003-05-15 | Kevin | 未记录 | 2003-05-15, 2003-05-21 |
| sp_keya.sql | 增值服务平台 | sp_get_special_info 该过程给sp_get_game_info调用，完成（sp_keya） | 2003-03-03 | Kevin | 未记录 | 2003-03-03 |
| tr_m_infosend.sql | BMS 客户管理 | 用户状态和服务状态（tr_m_infosend_afterrow） | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
