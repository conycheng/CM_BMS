-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_socket     varchar2(90);
var v_menu      varchar2(2000);
var v_sertype    varchar2(140);
var v_feetype    varchar2(30);
var v_feecode     varchar2(10);
var v_comid    varchar2(10);
var v_respcode varchar2(10);

execute sp_check_input('13809892320','YX','09580',:v_socket,:v_menu,:v_comid,:v_sertype,:v_feetype,:v_feecode,:v_respcode);

print v_socket;
print v_menu;
print v_sertype;
print v_feetype;
print v_feecode;
print v_comid;
print v_respcode;

