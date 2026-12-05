-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*
      dbms_output.put_line('reg_sys_tmp:['||reg_sys_tmp||']');
      dbms_output.put_line('reg_sys_str:['||reg_sys_str||']');
      dbms_output.put_line('roam_order:['||roam_order||']');
**  This Procedure is Used for Rreading Input_String,and Then
**  Analysis the String,Generate Channel(s)
**
----------------------------------------------------------------
ActName (40)      ActName2 (40)      Pager Type (2)    =82   82
Capcode1 (10)     Capcode2 (10)      Capcode3 (10)     =30  112
Syst Pn IX (1)*8  Format (2)                           =10  122
Reg System (4)*8  In System (1)*8    Out System (1)*8  =48  170
Channel1 (4)*8    .................  Channel8 (4)*8    =256 426
Default CH (1)*8  Group Acct (1)     DR Acct (1)       =10  436
Roam CH (8)       Roam Start (16)    Roam End (16)     =40  476
OUT Pwd (8)       Status (1)         IPSProfNo (2)     =11  487
Instr1 (50)       Network Access (1)                   =51  538
----------------------------------------------------------------
-- Sample String:

      'K8888888A14h-1238341*北京 98-11-12*10:00  98-12-01 20:00aa'
      'K8888888A14-h-1238341bb'
----------------------------------------------------------------

history:
        2000/01/20  enable check_auth
        2000/03/09  when call post_tran,check to_number(ret_respcode)
        2000/08/16  add check field if NULL when fetch cursor
        2000/08/16  add "readflag" field at table roam_req; 
*/

Create or Replace Procedure sp_roam (ret_code out number) is
  as_pagerid     varchar2(10);
  as_reg_pag_sys varchar2(4);
  as_post_sysid  varchar2(2);
  as_stn_type    varchar2(4);
  ai_respcode    number(4);
  as_resptext    varchar2(200);

  cursor Read_Input_String is
     select req_date,rtrim(req_msg),rowid from roam_req
       where readflag = '0';

  cursor Get_StnId (this_stnid varchar2) is
     select stn_id from roam_stn 
        where (stn_id = this_stnid);
--        where (stn_id = this_stnid or tel_no = this_stnid);

  cursor Get_Freq (this_channel varchar2) is
     select distinct(freq) from roam_channel where (channel=this_channel);

  cursor Get_Roam_Channel (this_freq varchar2,this_dest varchar2) is
     select channel,nvl(describe,'') from roam_channel 
        where (freq=this_freq and roamarea = this_dest);

  cursor Get_Pager_Model (this_code varchar2) is
     select nvl(pager_class, '') from roam_pager_model
        where (pager_code = this_code and rownum=1);

  cursor Get_Local_Area (this_stnid varchar2,this_pagnum number) is
     select nvl(city,''),
            nvl(area,''),
            nvl(province,''),
            nvl(forwardnum,'')
        from area_pagnum
        where (upper(stn_id) = this_stnid 
        and this_pagnum between start_num and end_num);

  c_stn_id    varchar2(4);
  this_date   date;
  this_str    varchar2(200);
  this_rowid  varchar2(18);
  temp_str    varchar2(200);

  first_space number(2);
  first_char  varchar2(1);
  pos_space1  number(3);
  pos_star1   number(3);
  pos_place1  number(3);

  num_area     varchar2(20);
  c_tel_no     varchar2(8);
  c_page_no    varchar2(10);
  c_str_time   varchar2(16);
  c_end_time   varchar2(16);
  o_end_time   varchar2(16);
  roam_time    varchar2(34);
  log_str_time varchar2(20);
  log_end_time varchar2(20);
  cancel_time  varchar2(20); 
  pre_engage   varchar2(5); 
  posi_end_time number(2);

  ret_content  varchar2(600);
  ret_respcode varchar2(2);
  ret_respcode1 varchar2(2);
  reg_sys_str  varchar2(32);
  reg_sys_tmp  varchar2(32);
  reg_chl_str  varchar2(256);
  reg_sys_num  number(2);
  in_system    varchar2(8);
  out_system   varchar2(8);
  default_chl  varchar2(8);

  cont_part1   varchar2(122);
  cont_part2   varchar2(16);
  cont_part3   varchar2(18);
  cont_part4   varchar2(62);

  pager_type      varchar2(2);
  pag_class       varchar2(1);
  loc_channel     varchar2(32);
  loc_channel_num number;
  loc_reg_sys     varchar2(4);
  d_reg_pag_sys   varchar2(4);
  c_freq          varchar2(5);
  roam_areas      varchar2(10);
  roam_area_desc  varchar2(10);
  roam_channels   varchar2(32);
  channel_temp1   varchar2(4);
  channel_temp2   varchar2(4);

  roam_order      number(2);
  pre_roam_string varchar2(600);

  respcode        number(2);
  resptext        varchar2(200);
  c_act_code      char(1); 
  succeed         char(1);
  c_reason        varchar2(50);
  resp_msg        varchar2(50);

  local_city      varchar2(20);
  local_area      varchar2(20);
  local_province  varchar2(10);
  forward_str     varchar2(15);
  forward_stnid   varchar2(10);
  forward_pageno  varchar2(10);
  dest_area       varchar2(20);
  dest_province   varchar2(10);

  posi_1          number(2);
  posi_2          number(2);
  posi_3          number(2);
  posi_4          number(2);
  posi_5          number(2);
  posi_6          number(2);
 
  start_time_str  varchar2(16);
  end_time_str    varchar2(16);
  c_year          varchar2(4);
  c_month         varchar2(2);
  c_day           varchar2(2);
  c_hour          varchar2(2);
  c_minute        varchar2(2);

  stn_pageno_str  varchar2(10);
  system_time     varchar2(16);
  reg_roam_sys    varchar2(4);
  cust_callword   varchar2(40);

  i               number(2);
  j               number(2);

  call_str        varchar2(100);
begin
  open Read_Input_String;
     -- loop   modify by winny
     fetch Read_Input_String into this_date,this_str,this_rowid;
     if Read_Input_String%notfound = TRUE then return; 
     end if;
     -- lock table roam_req in row exclusive mode nowait;
     update roam_req set readflag = '1' where rowid = this_rowid;
     commit;

/*************************
*
* Split the input string
*
**************************/

     this_str := substrb(this_str,1,lengthb(this_str)-2);
     this_str := rtrim(ltrim(this_str));

--   first_space := instrb(this_str,' ');
--   this_str := substrb(this_str,first_space+1,lengthb(this_str)-first_space);
     this_str := substrb(this_str,10,lengthb(this_str)-9);

     if this_str = '' or this_str is null then
        delete from Roam_Req where rowid=this_rowid;
        commit;
        ret_code := 0;
        return;
     end if;

     temp_str := replace(this_str,'*',' ');
     temp_str := replace(temp_str,'  ',' ');
     temp_str := replace(replace(temp_str,'省',''),'市','');

     first_char := substrb(temp_str,1,1);
     pre_engage := 'FALSE';

     if first_char <> '-' then
       c_act_code := '+';

       posi_1 := instrb(temp_str,' ',1,1);
       posi_2 := instrb(temp_str,' ',1,2);
       posi_3 := instrb(temp_str,' ',1,3);
       posi_4 := instrb(temp_str,' ',1,4);
       posi_5 := instrb(temp_str,' ',1,5);
       posi_6 := instrb(temp_str,' ',1,6);

       stn_pageno_str := substrb(temp_str,1,posi_1-1);
       roam_areas     := rtrim(substrb(temp_str,posi_1+1,posi_2-posi_1-1));
       start_time_str := substrb(temp_str,posi_2+1,posi_4-posi_2-1);
       if posi_6 > 0 then
          end_time_str := substrb(temp_str,posi_5+1,lengthb(temp_str)-posi_5);
       else
          end_time_str := substrb(temp_str,posi_4+1,lengthb(temp_str)-posi_4);
       end if;

       c_tel_no :=upper(substrb(stn_pageno_str,1,instrb(stn_pageno_str,'-')-1));
       c_page_no := substrb(stn_pageno_str,instrb(stn_pageno_str,'-')+1,
                    lengthb(stn_pageno_str)-instrb(stn_pageno_str,'-'));
       c_page_no  := to_char(to_number(c_page_no));

       c_year  := substrb(start_time_str,1,instrb(start_time_str,'-',1,1)-1);
       c_month := substrb(start_time_str,instrb(start_time_str,'-',1,1)+1,
               instrb(start_time_str,'-',1,2)-instrb(start_time_str,'-',1,1)-1);
       c_day   := substrb(start_time_str,instrb(start_time_str,'-',1,2)+1,
                  instrb(start_time_str,' ')-instrb(start_time_str,'-',1,2)-1);
       c_hour  := substrb(start_time_str,instrb(start_time_str,' ')+1,
                  instrb(start_time_str,':')-instrb(start_time_str,' ')-1);
       c_minute:= substrb(start_time_str,instrb(start_time_str,':')+1,
                  lengthb(start_time_str)-instrb(start_time_str,':'));

       if lengthb(c_year) = 1 then
          c_year := '0'||c_year;
       elsif lengthb(c_year) = 4 then
          c_year := substrb(c_year,3,2);
       end if;
       if lengthb(c_month) = 1 then
          c_month := '0'||c_month;
       end if;
       if lengthb(c_day) = 1 then
          c_day := '0'||c_day;
       end if;
       if lengthb(c_hour) = 1 then
          c_hour := '0'||c_hour;
       end if;
       if lengthb(c_minute) = 1 then
          c_minute := '0'||c_minute;
       end if;

       c_str_time := c_year||c_month||c_day||' '||c_hour||c_minute||'00';

       if substrb(c_str_time,8,2) = '24' and substrb(c_str_time,10,2) ='00' then
         c_str_time := substrb(c_str_time,1,7)||'235900';
       end if;

       c_str_time := to_char(to_date(c_str_time,'YYMMDD HH24MISS')+0.002,
                             'YYMMDD HH24MISS');

       system_time := to_char(sysdate,'YYMMDD HH24MI')||'00';
       if c_str_time <= system_time then
          c_str_time := rpad(' ',16,' ');  -- begin from stratus' current time
       else
          c_str_time := rpad(c_str_time,16);
       end if;

       c_year  := substrb(end_time_str,1,instrb(end_time_str,'-',1,1)-1);
       c_month := substrb(end_time_str,instrb(end_time_str,'-',1,1)+1,
                  instrb(end_time_str,'-',1,2)-instrb(end_time_str,'-',1,1)-1);
       c_day   := substrb(end_time_str,instrb(end_time_str,'-',1,2)+1,
                  instrb(end_time_str,' ')-instrb(end_time_str,'-',1,2)-1);
       c_hour  := substrb(end_time_str,instrb(end_time_str,' ')+1,
                  instrb(end_time_str,':')-instrb(end_time_str,' ')-1);
       c_minute:= substrb(end_time_str,instrb(end_time_str,':')+1,
                  lengthb(end_time_str)-instrb(end_time_str,':'));

       if lengthb(c_year) = 1 then
          c_year := '0'||c_year;
       elsif lengthb(c_year) = 4 then
          c_year := substrb(c_year,3,2);
       end if;
       if lengthb(c_month) = 1 then
          c_month := '0'||c_month;
       end if;
       if lengthb(c_day) = 1 then
          c_day := '0'||c_day;
       end if;
       if lengthb(c_hour) = 1 then
          c_hour := '0'||c_hour;
       end if;
       if lengthb(c_minute) = 1 then
          c_minute := '0'||c_minute;
       end if;
       c_end_time := c_year||c_month||c_day||' '||c_hour||c_minute||'00';

       if substrb(c_end_time,8,2) = '24' and substrb(c_end_time,10,2) ='00' then
         c_end_time := substrb(c_end_time,1,7)||'235900';
       end if;
       c_end_time := rpad(c_end_time,16);

       if lengthb(rtrim(c_str_time)) > 0 then
          if to_number(substr(c_str_time,1,2)) >=98 then
             log_str_time := '19'||c_str_time;
          else
             log_str_time := '20'||c_str_time;
          end if;
       else
          if to_number(substr(system_time,1,2)) >=98 then
             log_str_time := '19'||system_time;
          else
             log_str_time := '20'||system_time;
          end if;
       end if;

       if to_number(substr(c_end_time,1,2)) >=98 then
          log_end_time := '19'||c_end_time;
       else
          log_end_time := '20'||c_end_time;
       end if;
     else                  -- Cancel Roamming
       c_act_code := '-';
       c_tel_no   := upper(substrb(this_str,2,instrb(this_str,'-',1,2)-2));

       temp_str := replace(this_str,'*',' ');

       if instrb(this_str,' ') <> 0 or instrb(this_str,':') <> 0 then
          c_page_no  := substrb(temp_str,instrb(temp_str,'-',1,2)+1,
                        instrb(temp_str,' ',1,1)-instrb(this_str,'-',1,2)-1);
          if instrb(temp_str,' ',1,3) = 0 then
             cancel_time := substrb(temp_str,instrb(temp_str,' ',1,1)+1,
                            lengthb(temp_str)-instrb(temp_str,' ',1,1));
          else
             cancel_time := substrb(temp_str,instrb(temp_str,' ',1,2)+1,
                            lengthb(temp_str)-instrb(temp_str,' ',1,2));
          end if;
          pre_engage := 'TRUE';   --  Preengage cancel Roamming

          c_year  := substrb(cancel_time,1,instrb(cancel_time,'-',1,1)-1);
          c_month := substrb(cancel_time,instrb(cancel_time,'-',1,1)+1,
                     instrb(cancel_time,'-',1,2)-instrb(cancel_time,'-',1,1)-1);
          c_day   := substrb(cancel_time,instrb(cancel_time,'-',1,2)+1,
                     instrb(cancel_time,' ')-instrb(cancel_time,'-',1,2)-1);
          c_hour  := substrb(cancel_time,instrb(cancel_time,' ')+1,
                     instrb(cancel_time,':')-instrb(cancel_time,' ')-1);
          c_minute:= substrb(cancel_time,instrb(cancel_time,':')+1,
                     lengthb(cancel_time)-instrb(cancel_time,':'));

          if lengthb(c_year) = 1 then
             c_year := '0'||c_year;
          elsif lengthb(c_year) = 4 then
             c_year := substrb(c_year,3,2);
          end if;
          if lengthb(c_month) = 1 then
             c_month := '0'||c_month;
          end if;
          if lengthb(c_day) = 1 then
             c_day := '0'||c_day;
          end if;
          if lengthb(c_hour) = 1 then
             c_hour := '0'||c_hour;
          end if;
          if lengthb(c_minute) = 1 then
             c_minute := '0'||c_minute;
          end if;
          cancel_time := c_year||c_month||c_day||' '||c_hour||c_minute||'00';

          if substrb(cancel_time,8,2) = '24'
                     and substrb(cancel_time,10,2) ='00' then
             cancel_time := substrb(cancel_time,1,7)||'235900';
          end if;

          if to_number(substr(cancel_time,1,2)) >=98 then
             cancel_time := '19'||cancel_time;
          else
             cancel_time := '20'||cancel_time;
          end if;

          cancel_time := to_char(to_date(cancel_time,'YYYYMMDD HH24MISS')+0.002,
                             'YYYYMMDD HH24MISS');
          system_time := to_char(sysdate,'YYYYMMDD HH24MI')||'00';
          if cancel_time <= system_time then
             c_end_time := rpad(' ',16,' ');
             pre_engage := 'FALSE';   --  Cancel Immediately 
          else
             c_end_time := rpad(substrb(cancel_time,3,lengthb(cancel_time)-2),16);
          end if;

          c_str_time := rpad(' ',16,' ');

          log_str_time := c_str_time;
          if pre_engage <> 'FALSE' then
             if to_number(substr(c_end_time,1,2)) >=98 then
                log_end_time := '19'||c_end_time;
             else
                log_end_time := '20'||c_end_time;
             end if;
          else
             log_end_time := c_end_time;
          end if;
       else         -- Cancel Roamming Immediately 
          c_page_no  := substrb(this_str,instrb(this_str,'-',2)+1,
                        lengthb(this_str)-instrb(this_str,'-',2));
          c_str_time := rpad(' ',16,' ');
          c_end_time := rpad(' ',16,' ');
          log_str_time := c_str_time;
          log_end_time := c_end_time;
       end if;
     end if;  -- end of first_char <> '-' 

/*********************************************************
*
* Convert the tel_no to Stn_id,
*   for example,'95800'-->'H' 
*
**********************************************************/
/*
     open Get_StnId(c_tel_no);
     fetch Get_StnId into c_stn_id;
     if Get_StnId%notfound then
        insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,ROAMAREA,
          REQ_MSG,SUCCEED,REASON) values (this_date,c_act_code,c_tel_no,
          c_page_no,roam_areas,this_str,'N','错误: 不能找到相应台号，请与信息部联系。');
        delete from Roam_Req where rowid=this_rowid;
        commit;
        ret_code := 0;
        close Get_StnId;
        return;         -- can do Nothing just return
     end if;
     close Get_StnId;
*/
     c_stn_id := c_tel_no;

/************************************************
*
* Get the Area(City) where the Customer belong to
*
************************************************/
     forward_str := '';
     open Get_Local_Area(c_stn_id, to_number(c_page_no));
     FETCH Get_Local_Area 
       INTO local_city,local_area,local_province,forward_str;
     if Get_Local_Area%NOTFOUND then
        local_city := '未明';
        local_area := local_city;
        local_province := local_city;
     end if;
     close Get_Local_Area;

     -- Other Paging System then forward, add at 1999/05/27

     if forward_str <> '' or forward_str is not null then
        forward_str    := ltrim(rtrim(forward_str));
        forward_stnid  := substrb(forward_str,1,instrb(forward_str,'-')-1);
        forward_pageno := substrb(forward_str,instrb(forward_str,'-')+1,
                          lengthb(forward_str)-instrb(forward_str,'-'));

--        call_str := '0123456789012345678901234567890123456789' ||
--                    '0123456789012345678901234567890123456789';
--        sp_post_page(forward_stnid, forward_pageno, call_str, 'N',
--                     'N', 'A', 'NOWAIT', respcode, resptext);
--        forward_stnid='H',forward_pageno="288188'   广西
        sp_post_page(forward_stnid, forward_pageno, this_str, 'N',
                     'N', 'A', 'NOWAIT', respcode, resptext);
        insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,
                                   ROAMAREA,REQ_MSG,SUCCEED,REASON) 
           values (this_date,c_act_code,c_tel_no,
                c_page_no,local_city,roam_areas,this_str,'O',
                '其他系统的号码，已转往其他系统处理');
        delete from Roam_Req where rowid=this_rowid;
        commit;
        return;
     end if;
/**************************************************************
*
* Generate As_Pagerid,Reg_pag_sys depend on Stn_id and Page_no 
*
**************************************************************/

     sp_stnid(c_stn_id,c_page_no,as_pagerid,as_reg_pag_sys,
              as_post_sysid,as_stn_type,ai_respcode,as_resptext);
     if ai_respcode < 0 then
        insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,
                                   ROAMAREA,REQ_MSG,SUCCEED,REASON) 
           values (this_date,c_act_code,c_tel_no,
                c_page_no,local_city,roam_areas,this_str,'N',
                '错误: 不能生成容错对应台号，请与信息部联系。代码='
                ||to_char(ai_respcode));
        delete from Roam_Req where rowid=this_rowid;
        commit;
        if c_act_code = '+' then -- all serve as numeric pager 
           sp_post_page(c_stn_id, c_page_no, '5503', 'N',
                        'N', 'A', 'NOWAIT', respcode, resptext);
        else
           sp_post_page(c_stn_id, c_page_no, '5504', 'N',
                        'N', 'A', 'NOWAIT', respcode, resptext);
        end if;
        ret_code := 0;
        return;
     end if;

/***************************************
*
* Read Customer's file from Stratus 
*
***************************************/

     post_tran(as_post_sysid,'R',as_pagerid,'BMS',
               ' ',' ',ret_content,ret_respcode);

     if to_number(ret_respcode) <> 0 then
       insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,ROAMAREA,
              REQ_MSG,SUCCEED,REASON)
         values (this_date,c_act_code,c_tel_no,c_page_no,local_city,roam_areas,
                 this_str,'N','错误: 不能读取容错客户资料，代码='|| ret_respcode);
        delete from Roam_Req where rowid=this_rowid;
        commit;
        if c_act_code = '+' then -- all serve as numeric pager
           sp_post_page(c_stn_id, c_page_no, '5503', 'N',
                        'N', 'A', 'NOWAIT', respcode, resptext);
        else
           sp_post_page(c_stn_id, c_page_no, '5504', 'N',
                        'N', 'A', 'NOWAIT', respcode, resptext);
        end if;
        ret_code := 0;
        return;
     end if;

/*****************************************************
*
*  Analysis Customer's file-string,  get Pager Class
*  and Roam Region's Register Paging System
*
*****************************************************/

     pager_type  := lpad(ltrim(rtrim(substrb(ret_content,81,2))),2,'0');
     pag_class := '';
     open Get_Pager_Model(pager_type);
     fetch Get_Pager_Model into pag_class; -- not found serve as numeric pager 
     close Get_Pager_Model;

     reg_sys_str := substrb(ret_content,123,32);
     reg_sys_num := lengthb(rtrim(reg_sys_str))/4;
     in_system   := substrb(ret_content,155,8);
     out_system  := substrb(ret_content,163,8);
     reg_chl_str := substrb(ret_content,171,256);

     cont_part1  := substrb(ret_content,1,122);
     cont_part2  := substrb(ret_content,155,16);
     cont_part3  := substrb(ret_content,427,18);
     cont_part4  := substrb(ret_content,477,62);

     if c_act_code = '+' then
       loc_reg_sys := rtrim(substrb(ret_content,123,4)); -- Local Registe System
       loc_channel := substrb(ret_content,171,32);
       loc_channel_num := lengthb(rtrim(loc_channel))/4;

       /***************************************
       *
       * Check Customer's Roamming Authority 
       *
       ***************************************/
       
       cust_callword  := substrb(ret_content,1,40);
       if not Check_Authority(cust_callword, roam_areas) then
          if pag_class = 'C' then
             sp_post_page(c_stn_id, c_page_no, '对不起,您没有漫游该地的权限', 'N',
                          'N', 'A', 'NOWAIT', respcode, resptext);
          else
             sp_post_page(c_stn_id, c_page_no, '5501', 'N',
                          'N', 'A', 'NOWAIT', respcode, resptext);
          end if;
          insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,
             ROAMAREA,REQ_MSG,SUCCEED,REASON) values
             (this_date,c_act_code,c_tel_no,c_page_no,local_city,roam_areas,
             this_str,'N','错误: 此客户无漫游到该地的权限。');
          delete from Roam_Req where rowid=this_rowid;
          commit;
          ret_code := 0;
          return;
       end if; 
       

       /************************************************************
       *
       * Build the Roamming Channel depend on freq and reg_pag_sys 
       *
       ************************************************************/

       channel_temp1 := substr(loc_channel,1,4);
       c_freq := '';
       open Get_Freq(channel_temp1);
       fetch Get_Freq into c_freq;
       close Get_Freq;
       roam_channels := '';
       roam_area_desc := '';
       
       open Get_Roam_Channel(c_freq,roam_areas);
       j := 0;
       loop
          fetch Get_Roam_Channel into channel_temp2,roam_area_desc;
          exit when Get_Roam_Channel%notfound;
          j := j+1;
          if j > 8 then
             exit;
          end if;
          roam_channels:= roam_channels||channel_temp2;
       end loop;
       close Get_Roam_Channel;
       
       if (roam_channels = '') or (roam_channels is null) then
          if pag_class = 'C' then
             sp_post_page(c_stn_id, c_page_no, '对不起，该地尚未开通服务', 'N',
                          'N', 'A', 'NOWAIT', respcode, resptext);
          else
             sp_post_page(c_stn_id, c_page_no, '7788', 'N',
                          'N', 'A', 'NOWAIT', respcode, resptext);
          end if;
 	  this_str:=this_str||':'||channel_temp1;
          insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,
             ROAMAREA,REQ_MSG,SUCCEED,REASON) values 
             (this_date,c_act_code,c_tel_no,c_page_no,local_city,roam_areas,
             this_str,'N','错误: 该地尚未开通服务，或者漫游目的地有误。'); 
          delete from Roam_Req where rowid=this_rowid;
          commit;
          ret_code := 0;
          return;
       end if;
     end if;  -- end of c_act_code = '+' 

/*****************************************************************
*
* Rebuild customer's file string, and modify the customer's file
* write roamming time, then remind the customer 
*
*****************************************************************/

     if c_act_code = '+' then
       if instrb(reg_sys_str,'CMRM') > 0 then -- have ever register roamming
          roam_order := (instrb(rtrim(reg_sys_str),'CMRM')-1)/4+1;
       else    -- new register
          reg_sys_tmp := rtrim(reg_sys_str);
          if mod(lengthb(reg_sys_tmp),4) <> 0 then
             reg_sys_tmp := rpad(reg_sys_tmp,ceil(lengthb(reg_sys_tmp)/4)*4);
          end if;
          reg_sys_str := rpad(reg_sys_tmp||'CMRM',32);
          roam_order := reg_sys_num+1;
       end if;

      dbms_output.put_line('reg_sys_tmp:['||reg_sys_tmp||']');
      dbms_output.put_line('reg_sys_str:['||reg_sys_str||']');
      dbms_output.put_line('roam_order:['||roam_order||']');
      
/*
       reg_chl_str := substrb(reg_chl_str,1,32*(roam_order-1))||
                      rpad(roam_channels,32)||
                      substrb(reg_chl_str,32*roam_order+1,256-32*roam_order);
*/
       reg_chl_str := rpad('$',32*(roam_order-1),'$') ||
                      rpad(roam_channels,32) ||
                      rpad('$',256-32*roam_order,'$');

       in_system   := substrb(in_system,1,roam_order-1)||'Y'||
                      rpad('N',8-roam_order,'N');
       out_system  := substrb(out_system,1,roam_order-1)||'Y'||
                      rpad('N',8-roam_order,'N');

     else                            -- Cancel Roamming
       ret_content := '';
       post_tran(as_post_sysid,'A',as_pagerid,'BMS',
                 ' ','AA',ret_content,ret_respcode);
       if ret_respcode = '00' and length(ltrim(ret_content)) > 0 then
         reg_roam_sys   := substrb(ret_content,1,4);
         if (pre_engage = 'FALSE') and (reg_roam_sys = 'CMRM') then
            roam_order  := (instrb(rtrim(reg_sys_str),'CMRM')-1)/4+1;
/*
            reg_sys_str := rpad(substrb(reg_sys_str,1,(roam_order-1)*4),32);
            reg_chl_str := substrb(reg_chl_str,1,32*(roam_order-1))|| rpad(' ',
                   32)||substrb(reg_chl_str,32*roam_order+1,256-32*roam_order);
*/
            reg_sys_str := rpad(rpad('$',(roam_order-1)*4,'$')||'    ',32);
            reg_chl_str := rpad('$',32*(roam_order-1),'$') ||
                           rpad(' ', 32) ||
                           rpad('$',256-32*roam_order,'$');

            in_system  := substrb(in_system,1,roam_order-1)||'N'
                       || rpad('N',8-roam_order,'N');
            out_system := substrb(out_system,1,roam_order-1)||'N'
                       || rpad('N',8-roam_order,'N');
         else
            c_str_time := rpad(' ',16,' ');
            o_end_time := rpad(substrb(ret_content,22,13),16);
         end if;
       else
          insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,
                 ROAMAREA,REQ_MSG,SUCCEED,REASON) 
          values (this_date,c_act_code,c_tel_no,c_page_no,local_city,roam_areas
                 ,this_str,'N','警告: 此客户尚未登记漫游，不需取消漫游。');
          delete from Roam_Req where rowid=this_rowid;
          commit;
          ret_code := 0;
          return;
       end if;
     end if;

     cont_part2 := in_system||out_system;
     cont_part1 := rpad('$',122,'$');
     cont_part3 := rpad('$',18,'$');
     cont_part4 := rpad('$',62,'$');

     pre_roam_string := cont_part1||reg_sys_str||cont_part2||reg_chl_str||
                        cont_part3||c_str_time||c_end_time||cont_part4;


     if c_act_code = '+' then
        post_tran(as_post_sysid,'M',as_pagerid,'BMS',
                  pre_roam_string,'AA',ret_content,ret_respcode);

        if ret_respcode = '00' then  -- Update Customer's Materials OK
dbms_output.put_line('c_str_time:'||c_str_time);
dbms_output.put_line('c_end_time:'||c_end_time);
           roam_time := 'CMRM    '||substrb(c_str_time,1,13)
                      || substrb(c_end_time,1,13);
           post_tran(as_post_sysid,'a',as_pagerid,'BMS',
                     roam_time,'AA',ret_content,ret_respcode);
dbms_output.put_line('ret_respcode:'||ret_respcode);
           if ret_respcode = '00' then  -- Roamming Register OK
             succeed := 'Y';
             c_reason := '';
             resp_msg := '';
             if pag_class = 'C' then
               resp_msg := roam_areas || roam_area_desc || '漫游登记成功';
             else
               resp_msg := '7700';
             end if;
             sp_post_page(c_stn_id, c_page_no, resp_msg, 'N', 'N', 'A', 'NOWAIT',respcode, resptext);
           else   -- Write Roamming time fail
             succeed := 'N';
             c_reason := '错误: 不能写入漫游时间，代码=' || ret_respcode; 
           end if;
         else
           succeed := 'N';
           c_reason := '错误: 不能更改容错客户资料，代码=' || ret_respcode;
         end if;

     else   -- Cancel Roamming 

         if pre_engage = 'TRUE' then
            roam_time := reg_roam_sys || '    ' || rpad(' ',13,' ')
                      || rpad(' ',13,' ');   -- clear old register first 

            post_tran(as_post_sysid,'a',as_pagerid,'BMS',
                      roam_time,'AA',ret_content,ret_respcode);
         end if;

         roam_time := reg_roam_sys ||'    '||substrb(c_str_time,1,13)
                   || substrb(c_end_time,1,13); 

         post_tran(as_post_sysid,'a',as_pagerid,'BMS',
                   roam_time,'AA',ret_content,ret_respcode);

         if ret_respcode = '00' then  -- Remove/Modify Roam Time OK
           if pre_engage = 'FALSE' then
              if reg_roam_sys = 'CMRM' then               -- Remove 'CMRM'
                 post_tran(as_post_sysid,'M',as_pagerid,'BMS',
                           pre_roam_string,'AA',ret_content,ret_respcode);
              else
                 ret_respcode := '00';
              end if;
              if ret_respcode = '00' then 
                succeed := 'Y';
                c_reason := '';
                resp_msg := '';
                if pag_class = 'C' then
                  resp_msg := '取消漫游成功';
                else
                  resp_msg := '7777';
                end if;
                sp_post_page(c_stn_id, c_page_no, resp_msg,'N', 'N', 'A', 'NOWAIT',
                             respcode, resptext);
              else  -- Remove/Modify Roamming flag fail
                succeed := 'N';
                c_reason := '错误: 不能删除漫游标记，代码='||ret_respcode;
              end if;
           else               -- Cancel Roamming wright now !
              succeed := 'Y';
              c_reason := '';
              resp_msg := '';
              if pag_class = 'C' then
                resp_msg := '取消漫游成功';
              else
                resp_msg := '7777';
              end if;
              sp_post_page(c_stn_id, c_page_no, resp_msg, 'N', 'N', 'A', 'NOWAIT',respcode, resptext);
           end if;
         else    -- Remove or Modify Roam Time fail
           ret_respcode1 := ret_respcode;
           if pre_engage = 'TRUE' then   -- recover old register
              roam_time := reg_roam_sys || '    '||
                           rpad(' ',13,' ')||substrb(o_end_time,1,13);  
              post_tran(as_post_sysid,'a',as_pagerid,'BMS',
                        roam_time,'AA',ret_content,ret_respcode);
           end if;
           succeed := 'N';
           c_reason := '错误: 不能删除或更改漫游时间，代码=' || ret_respcode1;
         end if;
     end if;        -- end of Cancel Roamming 

     insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,ROAMAREA,
            STR_TIME,END_TIME,REQ_MSG,SUCCEED,REASON)
        values 
          (this_date,c_act_code,c_tel_no,c_page_no,local_city,roam_areas,
           rtrim(log_str_time),rtrim(log_end_time),this_str,succeed,c_reason);
     delete from Roam_Req where rowid=this_rowid;
     commit;

     if succeed = 'N' then
        if pag_class = 'C' then
           if c_act_code = '+' then
              sp_post_page(c_stn_id, c_page_no, '漫游登记不成功,请再登记',
                           'N', 'N', 'A', 'NOWAIT', respcode, resptext);
           else
              sp_post_page(c_stn_id, c_page_no, '取消漫游登记不成功,请再取消',
                           'N', 'N', 'A', 'NOWAIT', respcode, resptext);
           end if;
        else
           if c_act_code = '+' then
               sp_post_page(c_stn_id, c_page_no, '5503', 'N',
                            'N', 'A', 'NOWAIT', respcode, resptext);
           else
               sp_post_page(c_stn_id, c_page_no, '5504', 'N',
                            'N', 'A', 'NOWAIT', respcode, resptext);
           end if;
        end if;
     end if;

  -- end loop; modify by winny
  close Read_Input_String;
  ret_code := 0;
  return;

EXCEPTION
   WHEN OTHERS THEN
      insert into Roam_Req_Hsty (REQ_DATE,ACT_CODE,STN,PAGER_NO,LOCAL,
             ROAMAREA,REQ_MSG,SUCCEED,REASON)
      values (this_date,c_act_code,c_tel_no,c_page_no,local_city,roam_areas,
              this_str,'N','错误: 不能识别输入信息,或者发生不可预料错误。'); 
      delete from Roam_Req where rowid=this_rowid;
      commit;
      c_stn_id := c_tel_no;
      if pag_class = 'C' then
         sp_post_page(c_stn_id, c_page_no, '漫游登记/取消不成功,请再登记', 'N',
                      'N', 'A', 'NOWAIT', respcode, resptext);
      else
         sp_post_page(c_stn_id, c_page_no, '5503', 'N',
                      'N', 'A', 'NOWAIT', respcode, resptext);
      end if;
      ret_code := 0; 
      return;
end sp_roam;
/
show error;

