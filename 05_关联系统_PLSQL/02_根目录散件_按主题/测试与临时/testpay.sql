-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_seid    varchar2(90);
var v_feetype      varchar2(2000);
var v_feecode    varchar2(10);
var v_moflag    varchar2(2);
var v_respcode varchar2(10);

execute sp_callmsg_pay('80000189','1234','M','null','13903021670','A00','Y',:v_seid,:v_respcode);

print v_seid;
print v_feetype;
print v_feecode;
print v_moflag;
print v_respcode;

