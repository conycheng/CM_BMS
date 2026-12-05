-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_socket     varchar2(90);
var v_menu      varchar2(2000);
var v_menu2     varchar2(150);
var v_comid    varchar2(10);
var v_ipad    varchar2(30);
var v_port    varchar2(20);
var v_respcode varchar2(10);

execute sp_get_dcjh_info('13903021670','FD','B','09580',:v_socket,:v_menu,:v_menu2,:v_comid,:v_ipad,:v_port,:v_respcode);

print v_socket;
print v_menu;
print v_menu2;
print v_comid;
print v_respcode;

