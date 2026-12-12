# customer_numbers/message_platform/rpc

客户与号码管理目录：customer_numbers/message_platform/rpc。

本目录直接包含文件 9 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| sp_add_fee_user.prc | RPC 接口 | 用户本月重开通（sp_add_fee_user） | 2003-11-13 | Hu Haishu | xuyongzhi | 2003-10-08, 2003-11-13 |
| sp_add_fee_user_1113.prc | RPC 接口 | 用户本月重开通（sp_add_fee_user_1113） | 2003-11-13 | Hu Haishu | xuyongzhi | 2003-10-08, 2003-11-13 |
| sp_check_game_user_on.prc | 增值服务平台 | 用于查找用户上行量，把这段时间有使用的用户名单保存在m_abandoned_gsm_no（sp_check_game_user_on） | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_chinagame.prc | 增值服务平台 | 用户输入移动号码（sp_chinagame） | 2026-12-08 | 未知 | 未记录 | 2003-09-04 |
| sp_get_user_game_info.prc | 增值服务平台 | 用户出入手机号码，例如[REDACTED_MOBILE]（sp_get_user_game_info） | 2026-12-08 | 未知 | 未记录 | 2026-12-08 |
| sp_remove_gsm_no.prc | RPC 接口 | SQL 脚本，实现客户号码相关处理（sp_remove_gsm_no）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |
| sp_send_fee_user.prc | 短信平台 | 游标：用来从m_fee_user里取出用户信息。0为还没发记费信息，3为一定要发记费信息的（sp_send_fee_user） | 2003-09-19 | 未知 | xuyongzhi | 2003-09-19, 2003-11-13 |
| sp_send_fee_user_1113.prc | 短信平台 | 游标：用来从m_fee_user里取出用户信息。0为还没发记费信息，3为一定要发记费信息的（sp_send_fee_user_1113） | 2003-09-19 | 未知 | xuyongzhi | 2003-09-19, 2003-11-13 |
| sp_visa_call.prc | RPC 接口 | SQL 脚本，实现寻呼投递相关处理（sp_visa_call）。 | 2026-12-08 | 未知 | 未记录 | 2026-12-05 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
