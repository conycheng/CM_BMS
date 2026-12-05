-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_flag     varchar2(90);
var v_menu      varchar2(200);
var v_comid    varchar2(10);
var v_respcode varchar2(20);

execute sp_cmis_proc_batch('1346#80000132#89990#M#62444460#A00#OMC:ID=19575,report ',:v_respcode);

print v_flag;
print v_menu;
print v_comid;
print v_respcode;

