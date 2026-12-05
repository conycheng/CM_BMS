-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_sertype     varchar2(90);
var v_feetype      varchar2(200);
var v_feecode    varchar2(7);
var v_moflag  number;
var v_usertype varchar2(3);
var v_delivery number;
var v_respcode varchar2(10);

execute sp_get_feeparm_action('BYA','N','89598',:v_sertype,:v_feetype,:v_feecode,:v_moflag,:v_usertype,:v_delivery,:v_respcode);

print v_sertype;
print v_feetype;
print v_feecode;
print v_moflag;
print v_usertype;
print v_delivery;
print v_respcode;

