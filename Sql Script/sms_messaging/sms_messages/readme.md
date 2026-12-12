# sms_messaging/sms_messages

短信与消息平台目录：sms_messaging/sms_messages。

本目录直接包含文件 53 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| do_smsc_check.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（do_smsc_check）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| g_v_wa1.sql | VMS 平台 | SQL 脚本，实现业务相关处理（sp_vsm_write_a1）。 | 1998-03-24 | Robert | 未记录 | 1998-03-24 |
| g_v_wa2.sql | VMS 平台 | SQL 脚本，实现业务相关处理（sp_vsm_write_a2）。 | 1998-03-23 | Robert | 未记录 | 1998-03-23 |
| g_v_wchf.sql | VMS 平台 | 除公务机，已停机的客户及香港客户（sp_vsm_write_chf） | 1998-03-24 | Robert | 未记录 | 1998-03-24 |
| g_v_whf.sql | VMS 平台 | SQL 脚本，实现业务相关处理（sp_vsm_write_hf）。 | 1998-03-24 | Robert | 未记录 | 1998-03-24 |
| g_v_wmvf.sql | VMS 平台 | SQL 脚本，实现业务相关处理（sp_vsm_write_mvf）。 | 1998-03-23 | Robert | 未记录 | 1998-03-23 |
| g_v_wvms.sql | VMS 平台 | SQL 脚本，实现短信消息相关处理（sp_vsm_write_vms_info）。 | 1998-03-23 | Robert | 未记录 | 1998-03-23 |
| p_smsswitch_web.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（p_smsswitch_web）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-08 |
| pkg_smsc_card.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（pkg_smsc_card）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| pkg_smsc_card_head.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（pkg_smsc_card）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| smsc.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（smsc_web_report）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_callmsg_pay_030605.sql | 短信平台 | 用户名需透传（sp_callmsg_pay） | 2001-09-07 | Kevin | kevin 01 | 2001-09-07, 2001-12-11, 2002-01-09, 2002-01-31, 2002-05-30 |
| sp_get_help_info.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_get_help_info）。 | 2003-05-15 | Kevin | 未记录 | 2003-05-15 |
| sp_get_longnb_info.sql | 短信平台 | sp_get_longnb_info 该过程给用于长号的SVC调用，记录用户（sp_get_longnb_info） | 2003-06-18 | Kevin | 未记录 | 2003-06-18, 2003-07-10 |
| sp_get_special_info.sql | DMS 计费接口 | sp_get_special_info 该过程给sp_get_game_info调用，完成（sp_get_special_info） | 2003-03-03 | Kevin | 未记录 | 2003-03-03 |
| sp_insert_msglog.sql | 短信平台 | sp_insert_msglog 该过程隔15分钟（sp_insert_msglog） | 2002-04-12 | Sam | 未记录 | 2002-04-12 |
| sp_mot_log.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_mot_log）。 | 2003-03-26 | Kevin | 未记录 | 2003-03-26 |
| sp_mot_log_0507.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_mot_log）。 | 2003-03-26 | Kevin | 未记录 | 2003-03-26 |
| sp_msg_filter.sql | 短信平台 | sp_msg_filter 用于中间件取信息平台数据后过滤（sp_msg_filter） | 2002-10-23 | Kevin | 未记录 | 2002-10-23 |
| sp_receive_mt_info.sql | 短信平台 | sp_receive_mt_info 该过程给业务前置机接收下行信息用（sp_receive_mt_info） | 2003-04-28 | Kevin | 未记录 | 2003-04-28 |
| sp_send1258.sql | 短信平台 | 1258用户量给管理人员（sp_send1258_tomanager） | 2000-06-07 | Kevin | 未记录 | 2000-06-07 |
| sp_send_callmsg.sql | 短信平台 | 该过程将m_callmsg中due_flag<>'N'（sp_send_callmsg） | 2001-12-25 | Kevin | sam 2003-3-6 | 2001-12-25, 2003-03-06, 2002-10-29 |
| sp_send_dxl.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_send_dxl）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_send_fee_for_oldcust.sql | 短信平台 | 移动增值业务用户计费包发送（系统记录老用户）（sp_send_fee_for_oldcust） | 2003-07-04 | Cony Chen | 未记录 | 2003-07-04, 2003-05-01, 2003-05-31, 2003-06-01, 2003-06-30 |
| sp_send_info.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_send_info）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_send_mwfee.sql | 短信平台 | sp_send_mwfee 该过程将包月用户的梦网代收费信息每月1日10点发送（sp_send_mwfee） | 2003-05-21 | Kevin | 未记录 | 2003-05-21, 2003-06-01 |
| sp_send_shortnews.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_auto_shortmessage_post）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_sendsms_info.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_smsc_sendinfo）。 | 2001-09-07 | Kevin | 未记录 | 2001-09-07 |
| sp_sendto_callmsg1.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（sp_sendin_callmsg1）。 | 2001-09-06 | Kevin | klw 12.20 | 2001-09-06 |
| sp_sms_card_open.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_sms_card_open）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_sms_delete.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_sms_delete）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_sms_fromhx.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_sms_get_data_from_hx）。 | 2000-12-05 | Kevin | 未记录 | 2000-09-08, 2000-12-05 |
| sp_sms_inquiry.sql | 短信平台 | gsm中文秘书查询（sp_sms_inquiry） | 1999-03-18 | Kevin | 未记录 | 1999-03-18, 1999-05-25 |
| sp_sms_post_data.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（sp_sms_post_data）。 | 1999-06-07 | Lauhwa | Lauhwa 1999 | 1999-06-07, 1999-05-21 |
| sp_sms_post_data_plus.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（sp_auto_shortmessage_post_plus）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_sms_post_data_silence.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（sp_sms_post_data_silence）。 | 1999-06-07 | Lauhwa | Lauhwa 1999 | 1999-06-07, 1999-05-21 |
| sp_sms_scan.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_sms_scan）。 | 2002-08-19 | Kevin | 未记录 | 2002-08-19 |
| sp_sms_transmit_data.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_sms_transmit_data）。 | 2002-09-16 | Kevin | kevin 02 | 2002-09-16, 2000-09-08, 2000-12-05 |
| sp_sms_transmit_fail.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_sms_transmit_fail）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_smsc_card_open.sql | 短信平台 | 手机传呼预付费卡开户（sp_smsc_card_open） | 2001-06-20 | Windy | 未记录 | 2001-06-20 |
| sp_smsc_card_pay.sql | 短信平台 | 手机传呼预付费卡缴费（sp_smsc_card_pay） | 2001-06-20 | Windy | 未记录 | 2001-06-20, 2001-06-26 |
| sp_smsc_copy.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_smsc_copy）。 | 2001-04-05 | Kevin | kevin 2001.5.12 copy data fro | 2001-04-05, 2001-05-12 |
| sp_smsc_open.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（smsc_tran_log）。 | 2001-04-18 | Windy | 未记录 | 2001-04-18 |
| sp_smsc_report.sql | 短信平台 | 生成手机寻呼数据（sp_smsc_report） | 2001-05-12 | Kevin | 未记录 | 2001-05-12 |
| sp_smsc_report_jx.sql | 短信平台 | 生成手机寻呼数据（sp_smsc_report） | 2001-05-12 | Kevin | 未记录 | 2001-05-12 |
| sp_smsc_report_sh.sql | 短信平台 | 生成手机寻呼数据（smsc_web_report） | 2001-05-12 | Kevin | 未记录 | 2001-05-12 |
| sp_smsc_send_check.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（smsc_stn）。 | 2001-04-16 | Windy | 未记录 | 2001-04-16 |
| sp_smsc_write.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_smsc_write）。 | 2001-03-13 | Windy | 未记录 | 2001-03-13 |
| sp_smsc_write_silent.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_smsc_write_silent）。 | 2001-03-13 | Windy | 未记录 | 2001-03-13 |
| sp_smsswitch_log.sql | 短信平台 | sp_smsswitch_log 该SP完成从P_smsswitch到（sp_smsswitch_log） | 2003-05-07 | Kevin | 未记录 | 2003-05-07 |
| tr_callmsg1.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（tr_m_callmsg1_afterstatement）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| tr_m_callmsg.sql | 短信平台 | SQL 脚本，实现寻呼投递相关处理（tr_m_callmsg_afterstatement）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| tr_m_inti.sql | 短信平台 | SQL 脚本，实现业务相关处理（tr_m_intimemsg_afterrow）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
