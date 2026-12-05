-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable respcode number;
variable resptext varchar2(600);
exec sp_post_page_capcode('28063','688481','我个人的情况本人后建设，1965年毕业于河南财经学眼，在一点闹公司工作主要从事广告创痍设计和制作等工作并多次参加良好的基础后台程序的实际公诉到底看法可靠 但是开裆裤基础后台程序的实际公诉到底看法可靠一而三四无六起把就是','C','BMS',:respcode,:resptext);
print respcode;
print resptext;
