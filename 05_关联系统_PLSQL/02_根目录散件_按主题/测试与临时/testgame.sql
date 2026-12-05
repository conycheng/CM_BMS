-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_socket     varchar2(90);
var v_menu      varchar2(2000);
var v_menu2    varchar2(140);
var v_ipadd    varchar2(30);
var v_port     varchar2(10);
var v_comid    varchar2(10);
var v_sertype  varchar2(30);
var v_feetype  varchar2(3);
var v_feecode varchar2(5);
var v_respcode varchar2(10);

execute sp_get_game_info('13903021670','SH','09580',:v_socket,:v_menu,:v_menu2,:v_comid,:v_ipadd,:v_port,:v_sertype,:v_feetype,:v_feecode,:v_respcode);

print v_port;
print v_comid;
print v_menu2;
print v_ipadd;
print v_socket;
print v_feecode;
print v_sertype;
print v_feetype;
print v_menu;
print v_respcode;

