# customer_numbers/customer_numbers

客户与号码管理目录：customer_numbers/customer_numbers。

本目录直接包含文件 33 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| newyears.sql | BMS 客户管理 | SQL 脚本，实现业务相关处理（newyears）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| send_a5530.sql | BMS 客户管理 | Function: 后台进程,催台费, 不停机（send_all_call_5530） | 1995-12-29 | Kevin | Joan Bao at 1998.5.29 about s | 1995-12-29, 1998-05-29, 1998-09-18, 1999-01-26, 1999-02-12, 1999-03-18 |
| send_a_new.sql | BMS 客户管理 | Function: 后台进程,催台费, 不停机（send_all_call） | 1998-05-29 | Kevin | Joan Bao at 1998.5.29 about s | 1998-05-29, 1998-09-18, 1999-01-26, 1999-02-12, 1999-03-18, 1999-07-01 |
| send_a_old.sql | BMS 客户管理 | 定义cursor 读取欠费客户资料（send_all_call） | 1998-09-18 | Pony | Joan at 1998.9.18 for cust_ty | 1998-05-24, 1998-09-18, 1999-02-12, 1998-05-29 |
| sp_bazaar_open.sql | BMS 客户管理 | 传呼机百货化系统客户注册BMS调用开台程序（sp_bazaar_open） | 2000-01-19 | Cony Chen | 未记录 | 2000-01-19, 2000-03-15 |
| sp_bazaar_open_rpc.sql | RPC 接口 | 传呼机百货化系统客户注册RPC调用开台程序（sp_bazaar_open_rpc） | 2000-01-19 | Cony Chen | 未记录 | 2000-01-19 |
| sp_bazaar_open_rpc_chk.sql | RPC 接口 | 传呼机百货化系统客户注册RPC调用查看百货化开台客户密码和台费有效期程序（sp_bazaar_open_rpc_chk） | 2000-01-19 | Cony Chen | 未记录 | 2000-01-19 |
| sp_bazaar_test.sql | BMS 客户管理 | SQL 脚本，实现测试临时相关处理（sp_bazaar_test）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_cust_lost_1258.sql | 增值服务平台 | 1258客户流失分析（sp_cust_lost_1258） | 2000-08-31 | Zhy | 未记录 | 2000-08-31 |
| sp_del_smscust.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_del_smscust）。 | 2000-09-15 | Kevin | 未记录 | 2000-09-15 |
| sp_delete_smscust.sql | 短信平台 | SQL 脚本，实现短信消息相关处理（sp_delete_smscust）。 | 2000-09-15 | Kevin | 未记录 | 2000-09-15 |
| sp_dms_modi_fee.sql | DMS 计费接口 | SQL 脚本，实现计费结算相关处理（sp_dms_modi_fee）。 | 1998-08-11 | Kevin | 未记录 | 1998-08-11 |
| sp_dms_modi_info.sql | DMS 计费接口 | SQL 脚本，实现系统接口相关处理（sp_dms_modify）。 | 1998-08-11 | Kevin | kevin 98.9.10 set flag | 1998-08-11, 1998-09-10 |
| sp_dms_open.sql | DMS 计费接口 | SQL 脚本，实现系统接口相关处理（sp_dms_open）。 | 1998-08-10 | Kevin | kevin 98.9.12 | 1998-08-10, 1998-09-12 |
| sp_dms_post.sql | DMS 计费接口 | SQL 脚本，实现寻呼投递相关处理（sp_dms_post）。 | 1998-09-15 | Robert | 未记录 | 1998-09-15 |
| sp_dms_receipt_fee.sql | DMS 计费接口 | 该过程用于产生客户交费信息（sp_dms_receipt_fee） | 1998-08-17 | Kevin | kevin 98.9.3 | 1998-08-17, 1998-09-03, 1998-09-13 |
| sp_dms_voild.sql | DMS 计费接口 | SQL 脚本，实现系统接口相关处理（sp_dms_tran_back）。 | 1998-08-12 | Kevin | kevin 98.8.12 | 1998-08-12 |
| sp_exchange_data.sql | BMS 客户管理 | SQL 脚本，实现业务相关处理（sp_input_data）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_fetch_switch_info.sql | 短信平台 | SQL 脚本，实现业务相关处理（sp_fetch_smsswitch_info）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_get_cs_info.sql | BMS 客户管理 | sp_get_dc_info 该过程给cmdc.svc,cmdcany.svc调用，完成（sp_get_dc_info） | 2002-12-16 | Kevin | 未记录 | 2002-12-16, 2003-01-09 |
| sp_get_dc_info.sql | BMS 客户管理 | sp_get_dc_info 该过程给cmdc.svc,cmdcany.svc调用，完成（sp_get_dc_info） | 2002-12-16 | Kevin | 未记录 | 2002-12-16, 2003-03-18 |
| sp_get_dcjh_info.sql | 增值服务平台 | sp_get_dcjh_info 该过程处理调查交互类业务（sp_get_dcjh_info） | 2002-10-11 | Kevin | 未记录 | 2002-10-11 |
| sp_get_sh_info.sql | BMS 客户管理 | sp_get_sh_info 该过程给SH.svc用，记录用户（sp_get_sh_info） | 2003-06-18 | Kevin | 未记录 | 2003-06-18 |
| sp_get_user_game_info.prc | 增值服务平台 | 用户出入手机号码，例如[REDACTED_MOBILE]（sp_get_user_game_info） | 2026-12-08 | 未知 | 未记录 | 2026-12-08 |
| sp_info_change.sql | BMS 客户管理 | 输入参数：台号、传呼号、(汇讯CP866)信息商、(快译通)操作、操作人（sp_info_change） | 2000-09-11 | Windy | 未记录 | 2000-09-11 |
| sp_ip_all_list.sql | BMS 客户管理 | SQL 脚本，实现业务相关处理（sp_ip_all_list）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_paging_get_sub_fee.sql | BMS 客户管理 | SQL 脚本，实现寻呼投递相关处理（sp_paging_get_sub_fee）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_syl_paging_subfee.sql | BMS 客户管理 | 交易类型即交易码，01为查询，02为缴费（sp_syl_paging_subfee） | 2000-04-20 | Cony Chen | 未记录 | 2000-04-20 |
| sp_syl_paging_subfee_q_amount.sql | BMS 客户管理 | 查询台费应缴金额（sp_syl_paging_subfee_q_amount） | 1998-09-06 | Robert | 未记录 | 1998-09-06, 2001-07-02 |
| sp_syl_paging_subfee_update.sql | BMS 客户管理 | 用户号总台错误（sp_syl_paging_subfee_update） | 1998-09-06 | Robert | 未记录 | 1998-09-06, 2001-07-02 |
| sp_sz_newcust.sql | BMS 客户管理 | SQL 脚本，实现客户号码相关处理（sp_sz_newcust）。 | 2000-03-23 | Kevin | 未记录 | 2000-03-23 |
| sp_sznewcust.sql | BMS 客户管理 | sp_sz_newcust 深圳区域各公司用户净增量（sz_newcust） | 2000-03-23 | Kevin | 未记录 | 2000-03-23 |
| sp_visa.sql | BMS 客户管理 | SQL 脚本，实现客户号码相关处理（sp_visa）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
