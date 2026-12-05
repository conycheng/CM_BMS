-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_flag varchar2(200);
var v_code varchar2(10);

--execute sp_cmis_proc_batch('531713#80000145#123456#U#13067460001#TQFZ#FU#1天气预报，福州晴',:v_flag);
execute sp_cmis_proc_batch('531713#80000013#8899#U#13622295150#A00#MW#足球信息测试',:v_flag);


print v_flag;
print v_code;
