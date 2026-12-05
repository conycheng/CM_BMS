-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
var v_code varchar2(10);

execute sp_msg_filter('测试信息过滤，包括法轮功都不让发。',:v_code);

print v_code;
