# sms_messaging/message_platform/msg

短信与消息平台目录：sms_messaging/message_platform/msg。

本目录直接包含文件 36 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| do_sendmsgtolog.sql | DMS 计费接口 | SQL 脚本，实现短信消息相关处理（do_sendmsgtolog）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| m_callmsg_trigger.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（tr_m_callmsg_afterstatement）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_callmsg_parm.sql | 短信平台 | 用户名需透传（sp_callmsg_parm） | 2001-09-07 | Kevin | kevin 01 | 2001-09-07, 2001-12-11, 2002-01-09, 2002-08-12, 2002-01-31, 2002-05-30 |
| sp_cmis_proc_forecast_gz.sql | CMIS 信息平台 | 该过程完成定制广州天气预报后，出柯短信用（sp_cmis_proc_forecast_gz） | 2002-05-30 | Zhangjiankun | Gaozhi 2002 | 2002-05-30, 2002-07-03, 2002-10-04 |
| sp_del_xminfo.sql | 短信平台 | 该过程被119.237的timer.ini进程调用（sp_del_xminfo） | 2002-06-07 | Kevin | 未记录 | 2002-06-07 |
| sp_due_sendflag.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_due_sendflag）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_dz_info.sql | 短信平台 | sp_dz_info 该过程完成用户取消定制或查询定制信息功能（sp_dz_info） | 2003-03-24 | Kevin | 未记录 | 2003-03-24 |
| sp_fetch_switch_info.sql | 短信平台 | sp_fetch_smsswitch_info 该过程给前置机取数据传送用，（sp_fetch_smsswitch_info） | 2003-04-30 | Kevin | 未记录 | 2003-04-30 |
| sp_get_game_info.sql | 短信平台 | sp_get_game_info 该过程给ztgame.svc调用，完成（sp_get_game_info） | 2002-10-11 | Kevin | kevin 2002 | 2002-10-11, 2002-10-13, 2003-01-21, 2003-03-03, 2003-04-09, 2002-12-20 |
| sp_get_game_info_1017.sql | 短信平台 | sp_get_game_info 该过程给ztgame.svc调用，完成（sp_get_game_info） | 2002-10-11 | Kevin | kevin 2002 | 2002-10-11, 2002-10-13, 2003-01-21, 2002-12-20, 2003-01-10 |
| sp_get_game_info_szptt.sql | 短信平台 | sp_get_game_info 该过程给ztgame.svc调用，完成（sp_get_game_info） | 2002-10-11 | Kevin | kevin 2002 | 2002-10-11, 2002-10-13, 2003-01-21, 2003-03-03, 2003-04-09, 2002-12-20 |
| sp_get_game_info_test.sql | 短信平台 | sp_get_game_info 该过程给ztgame.svc调用，完成（sp_get_game_info1） | 2002-10-11 | Kevin | kevin 2002 | 2002-10-11, 2002-10-13, 2003-01-21, 2003-03-03, 2002-12-20 |
| sp_get_help_info.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_get_help_info）。 | 2003-05-15 | Kevin | 未记录 | 2003-05-15 |
| sp_get_special_info.sql | DMS 计费接口 | sp_get_special_info 该过程给sp_get_game_info调用，完成（sp_get_special_info） | 2003-03-03 | Kevin | 未记录 | 2003-03-03 |
| sp_get_stnpageno.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（sp_get_stnpageno）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_info_dele.sql | 短信平台 | 该进程用于清除天气预报和手机上行信息的过期内容，（sp_info_delete） | 2002-09-12 | Kevin | 未记录 | 2002-09-12 |
| sp_mot_log_0417.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_mot_log）。 | 2003-03-26 | Kevin | 未记录 | 2003-03-26 |
| sp_msg_filter.sql | 短信平台 | sp_msg_filter 用于中间件取信息平台数据后过滤（sp_msg_filter） | 2002-10-23 | Kevin | 未记录 | 2002-10-23 |
| sp_msglog_bak.sql | 短信平台 | sp_msglog_bak 该过程每天22点将m_msglog中的数据移到m_msglog2中备份（sp_msglog_bak） | 2002-04-12 | Kevin | 未记录 | 2002-04-12 |
| sp_ordermsg_anssay.sql | 短信平台 | 定制信息分析处理，到发送时间后将需要发送的信息（sp_ordermsg_anssay） | 2002-08-28 | Kevin | 未记录 | 2002-08-28 |
| sp_send_callmsg.sql | 短信平台 | 该过程将m_callmsg中due_flag<>'N'（sp_send_callmsg） | 2001-12-25 | Kevin | sam 2003-3-6 | 2001-12-25, 2003-03-06, 2002-10-29 |
| sp_send_callmsg1.sql | 短信平台 | 该过程将m_callmsg1中due_flag<>'N'（sp_send_callmsg1） | 2001-12-25 | Kevin | 未记录 | 2001-12-25 |
| sp_send_ordermsg.sql | 短信平台 | 该过程完成用户定制了信息后定时发送短信用（sp_send_ordermsg） | 2003-03-03 | Kevin | kevin 2003 | 2003-03-03, 2003-03-25 |
| sp_send_ordermsg10.sql | 短信平台 | 该过程完成用户定制了信息后定时发送短信用（sp_send_ordermsg10） | 2003-03-03 | Kevin | kevin 2003 | 2003-03-03, 2003-03-25 |
| sp_send_ordermsg15.sql | 短信平台 | 该过程完成用户定制了信息后定时发送短信用（sp_send_ordermsg15） | 2003-03-03 | Kevin | kevin 2003 | 2003-03-03, 2003-03-25 |
| sp_send_ordermsg30.sql | 短信平台 | 该过程完成用户定制了信息后定时发送短信用（sp_send_ordermsg30） | 2003-03-03 | Kevin | kevin 2003 | 2003-03-03, 2003-03-25 |
| sp_send_ordermsg45.sql | 短信平台 | 该过程完成用户定制了信息后定时发送短信用（sp_send_ordermsg45） | 2003-03-03 | Kevin | kevin 2003 | 2003-03-03, 2003-03-25 |
| sp_sendin_callmsg1.sql | HK 区域接口 | sp_cmis_proc 接收从网上传入的信息(sf_server 9910)（sp_sendin_callmsg1） | 2001-05-10 | Wenyi | klw 12.20 | 2001-05-10, 2001-09-06, 2001-12-28, 2002-01-10, 2002-04-09 |
| sp_sms_transmit_fail.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_sms_transmit_fail）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| table1258.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sms_transmit）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| testsend.sql | 短信平台 | 该过程将m_msglog2中的LOG放到m_msglog中（sp_send_test） | 2001-12-25 | Kevin | 未记录 | 2001-12-25 |
| tr_ip_all_list.sql | 短信平台 | SQL 脚本，实现业务相关处理（tr_ip_all_list）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| tr_m_cminfo_afterstatement.sql | 短信平台 | SQL 脚本，实现报表统计相关处理（tr_m_cminfo_afterstatement）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| v_getordercall.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（v_getordercall）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| wttable.sql | 短信平台 | SQL 脚本，实现数据库结构相关处理（p_smsswitch）。 | 2003-05-21 | Kevin | 未记录 | 2003-05-21, 2003-06-05 |
| zy1258.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sms_transmit）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
