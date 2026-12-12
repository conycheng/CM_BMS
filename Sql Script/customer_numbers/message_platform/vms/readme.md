# customer_numbers/message_platform/vms

客户与号码管理目录：customer_numbers/message_platform/vms。

本目录直接包含文件 6 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| rpc_subm.sql | VMS 平台 | 查询台费应缴金额（sp_paging_sub_fee_query_amount） | 1998-09-06 | Robert | 未记录 | 1998-09-06 |
| rpc_subp.sql | VMS 平台 | SQL 脚本，实现系统接口相关处理（sp_paging_get_sub_fee）。 | 1998-09-06 | Robert | 未记录 | 1998-09-06, 1998-12-04, 2000-01-16 |
| rpc_subr.sql | VMS 平台 | 申请银行缴费（sp_paging_sub_fee_requistion） | 1998-09-06 | Robert | 未记录 | 1998-09-06 |
| rpc_subu.sql | VMS 平台 | 促销招行缴台费客户，送台费n/6 or n/12 个月（sp_paging_sub_fee_update） | 1998-09-06 | Robert | 未记录 | 1998-09-06, 2000-01-16 |
| sp_gsite.sql | VMS 平台 | 得到客户所在地区代码（sp_get_cust_location） | 1998-11-30 | Robert | 未记录 | 1998-11-30 |
| szcb_subu.sql | VMS 平台 | 促销招行缴台费客户，送台费n/6 or n/12 个月（sp_paging_sub_fee_update_szcb） | 2000-01-16 | Kevin | 未记录 | 2000-01-16, 2000-01-19 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
