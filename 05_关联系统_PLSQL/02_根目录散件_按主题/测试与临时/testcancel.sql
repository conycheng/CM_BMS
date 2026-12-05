-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_socket     varchar2(90);
var v_menu      varchar2(2000);
var v_menu2    varchar2(140);
var v_moflag    varchar2(30);
var v_usertype     varchar2(10);
var v_deler    varchar2(10);
var v_sertype  varchar2(30);
var v_feetype  varchar2(3);
var v_feecode varchar2(5);
var v_respcode varchar2(10);

execute sp_cancel_service('#1234','0','9580','TZD','00000',:v_menu,:v_menu2,:v_sertype,:v_feetype,:v_feecode,:v_moflag,:v_usertype,:v_deler,:v_respcode);

print v_moflag;
print v_usertype;
print v_menu2;
print v_deler;
print v_socket;
print v_feecode;
print v_sertype;
print v_feetype;
print v_menu;
print v_respcode;

