-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_flag varchar2(200);
var v_code varchar2(10);
execute sp_cmis_proc_batch('78120932#80000145#fjtq#U#[REDACTED_MOBILE]#FJTQ#FU#小强，方便请回我电话0755-2189310',:v_flag);
print v_flag;
print v_code;
