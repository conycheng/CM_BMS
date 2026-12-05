-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_socket     varchar2(90);
var v_menu      varchar2(200);
var v_comid    varchar2(10);
var v_respcode varchar2(10);
var v_socketstr varchar2(100);
var v_ipaddress varchar2(25);
var v_portid  varchar2(20);
execute sp_get_longnb_info('13903021670','09580','SH','SH',:v_socketstr,:v_ipaddress,:v_portid,:v_comid,:v_respcode);

print v_socketstr;
print v_ipaddress;
print v_portid;
print v_comid;
print v_respcode;

