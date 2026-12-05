-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*  procedure  sp_ltmsg_parm                *
 *  create by  kevin 2002.12.27                  *
 *  该SP实现联通手机批发业务时返回相应参数给     *
 *   db2mob.svc用                                *
 **********************************************8 */


create or replace procedure sp_ltmsg_parm
( vs_gsmno		in      varchar2,
  vs_feeusertype	out	number,
  vs_feetype		out	varchar2,
  vs_feecode		out	varchar2,
  vs_feemobile		out	varchar2,
  vs_moflag		out	number,
  vs_respcode		out	varchar2
  )
 is

 begin
     if substrb(vs_gsmno,1,3)='133' then
        vs_feeusertype :=3;
        vs_feetype     :='01';
        vs_feecode     :='0';
        vs_feemobile   :='13352950416';

        vs_moflag      :=2;
        vs_respcode    :='0';
        return;
     elsif substrb(vs_gsmno,1,3) in ('130','131','132','134') then
        vs_feeusertype :=3;
        vs_feetype     :='01';
        vs_feecode     :='0';
        vs_feemobile   :='13077819168';
        vs_moflag      :=2;
        vs_respcode    :='0';
        return;

     else
        vs_feeusertype :=3;
        vs_feetype     :='01';
        vs_feecode     :='0';
        vs_feemobile   :='*';
        vs_moflag      :=2;
        vs_respcode    :='-1';
        return;
     end if; 

 end;
/
