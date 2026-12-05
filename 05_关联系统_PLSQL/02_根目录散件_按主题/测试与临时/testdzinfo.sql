-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_socket     varchar2(90);
var v_menu      varchar2(200);
var v_comid    varchar2(10);
var v_respcode varchar2(10);

execute sp_dz_info('6266408','DZTT','D',:v_menu,:v_respcode);

print v_socket;
print v_menu;
print v_comid;
print v_respcode;

