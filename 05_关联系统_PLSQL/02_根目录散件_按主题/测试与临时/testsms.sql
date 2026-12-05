-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_flag     varchar2(90);
var v_menu      varchar2(200);
var v_comid    varchar2(10);
var v_respcode varchar2(20);

execute sp_cmis_proc_pay('1#80000021#103456#09580#13903021670#ZQ#kevintest123456#### ',:v_respcode);

print v_flag;
print v_menu;
print v_comid;
print v_respcode;

