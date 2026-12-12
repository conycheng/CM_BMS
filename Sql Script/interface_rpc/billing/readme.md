# interface_rpc/billing

接口与 RPC 系统目录：interface_rpc/billing。

本目录直接包含文件 4 个，子目录 0 个。

| 文件 | 涉及系统 | 功能描述 | 建立时间 | 建立者 | 修改者 | 修订日期 |
|---|---|---|---|---|---|---|
| sp_cmis_proc.sql | HK 区域接口 | sp_cmis_proc 接收从网上传入的信息(sf_server 9910)（sp_cmis_proc） | 2001-05-10 | Wenyi | 未记录 | 2001-05-10, 2002-03-15, 2002-04-23, 2002-07-19, 2003-03-29, 2002-05-29 |
| sp_cmis_proc_batch.sql | HK 区域接口 | 该过程被119.237的info_server 8000进程调用（sp_cmis_proc_batch） | 2002-03-15 | Kevin | xu yongzhi 2003-06-25 增加处理多个号 | 2002-03-15, 2002-05-29, 2002-07-18, 2003-03-29, 2004-04-03, 2003-06-25 |
| sp_cmis_proc_forecast.sql | CMIS 信息平台 | 该过程完成福建联通手机用户定制福建天气预报后，出柯短信用（sp_cmis_proc_forecast） | 2002-05-30 | Zhangjiankun | Gaozhi 2002 | 2002-05-30, 2002-07-03, 2002-09-28 |
| sp_cmis_proc_pay.sql | CMIS 信息平台 | 该过程被119.237的sms_server 9000进程调用（sp_cmis_proc_pay） | 2004-04-02 | Kevin | kevin 04 | 2004-04-02, 2004-04-04 |

信息根据源码注释、文件路径、扩展名与文件名推断；缺少显式记录时使用文件系统时间。
文件与数据库对象名称作为标识符保留英文小写。
