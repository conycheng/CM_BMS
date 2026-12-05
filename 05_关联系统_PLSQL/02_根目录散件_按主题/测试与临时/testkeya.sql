-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_socket     varchar2(90);
var v_menu      varchar2(2000);
var v_comid    varchar2(10);
var v_respcode varchar2(10);

execute sp_keya('13903021670','kevin#F','09580',:v_socket,:v_menu,:v_comid,:v_respcode);

print v_socket;
print v_menu;
print v_comid;
print v_respcode;

