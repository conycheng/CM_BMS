-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/***********************************************
* Created by Windy 2001.04.30
* Paging and Mobile call at the same time
***********************************************/
/*
Paging Field and Channel contrast table:
  create table smsc_channel( 
    stn_id	varchar2(4),
    pg_no1	varchar2(7),
    pg_no2	varchar2(7),
    reg_pag_sys	varchar2(4),
    channel	varchar2(4));
  alter table smsc_channel add (constraint smsc_channel_no_pk primary key (stn_id,pg_no1,pg_no2)
  using index tablespace indexes2 
  storage(initial 20K next 10K minextents 1 maxextents 121 pctincrease 0));
*/
CREATE OR REPLACE PROCEDURE sp_build_smsc_paging(
      as_stnid    IN  VARCHAR2,
      as_pageno   IN  VARCHAR2,
      as_type     IN  VARCHAR2,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

ls_cust_id       VARCHAR2(12);
ls_status        VARCHAR2(1);
ls_orig_status   VARCHAR2(1);
ls_net_plan      VARCHAR2(2);
ls_repl_pass     VARCHAR2(8);
ls_cust_name     VARCHAR2(40);
ls_stn_type      stn.stn_type%TYPE;

ls_serial_no     pager.serial_no%TYPE;
ls_model_code    model.model_code%TYPE;
ls_pager_class   pager_model.pager_class%TYPE;
ls_char_type     pager_model.char_type%TYPE;
ls_pager_type    VARCHAR2(2);
ls_freq1         freq.freq%TYPE;
ls_capcode1      VARCHAR2(10);
ls_freq2         freq.freq%TYPE;
ls_capcode2      VARCHAR2(10);
ls_freq3         freq.freq%TYPE;
ls_capcode3      VARCHAR2(10);
ls_bms_code      bms_code.bms_code%TYPE;
ls_reg_pag_sys   reg_pag_sys.reg_pag_sys%TYPE;
ls_channel       channel.channel%TYPE;

post_content     VARCHAR2(600);

async_ActName1   VARCHAR2(40);
async_ActName2   VARCHAR2(40); 
async_PagerType  VARCHAR2(2);
async_PaNo1      VARCHAR2(10);
async_PaNo2      VARCHAR2(10);
async_PaNo3      VARCHAR2(10);
async_SystPnIx   VARCHAR2(8);
async_Format     VARCHAR2(2);
async_RegSys     VARCHAR2(32);
async_Insystem   VARCHAR2(8);
async_OutSystem  VARCHAR2(8);
async_Channel1   VARCHAR2(32);
async_Channel2   VARCHAR2(32);
async_Channel3   VARCHAR2(32);
async_Channel4   VARCHAR2(32);
async_Channel5   VARCHAR2(32);
async_Channel6   VARCHAR2(32);
async_Channel7   VARCHAR2(32);
async_Channel8   VARCHAR2(32);
async_DefaultCH  VARCHAR2(8);
async_GroupAcct  VARCHAR2(2);
async_DRAcct     VARCHAR2(2);
async_RoamCH     VARCHAR2(8);
async_RoamStart  VARCHAR2(16);
async_RoamEnd    VARCHAR2(16);
async_OUTPwd     VARCHAR2(8);
async_Status     VARCHAR2(2);
async_IPSPRofN   VARCHAR2(2);
async_Instr1     VARCHAR2(50);
async_network_access VARCHAR2(1);

ls_area_ctrl     VARCHAR2(32);
ls_net_map       VARCHAR2(64);
ls_net_access    VARCHAR2(1);
I                NUMBER;
li_area          NUMBER;
n                NUMBER;
ls_bms           VARCHAR2(2);
ls_sys           VARCHAR2(4);

ls_freq          freq.freq%TYPE;
ls_local_bms_code VARCHAR2(2);
li_area_num      NUMBER;
li_index         NUMBER;
ls_area          VARCHAR2(32);
ls_channel_group VARCHAR2(256);
ch               VARCHAR2(1);
ls_debug         VARCHAR2(50);
ls_temp          VARCHAR2(100);

ls_stnid	 VARCHAR2(4); 
ls_pageno        VARCHAR2(8); 

ls_stnid_resptext VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_gsmno	 VARCHAR2(15);
ls_passwd	 VARCHAR2(8);
ls_pagtype       varchar2(2);
ls_call_word     varchar2(40);
ls_repl_word	 varchar2(40);

CURSOR c_pag_sys IS
   SELECT reg_pag_sys
      FROM reg_pag_sys
      WHERE bms_code = ls_bms;
 
CURSOR c_channel IS
   SELECT DISTINCT channel
      FROM channel
      WHERE freq = ls_freq AND reg_pag_sys = ls_sys AND
            area = ls_area AND char_type = ls_char_type;

CURSOR c_get_cust(this_stnid varchar2, this_pageno varchar2) IS
   SELECT gsm_no,status,repl_pass,gsm_type,call_word,repl_word,name
      FROM smsc_cust
       WHERE stn_id = this_stnid  AND  page_no = this_pageno;
/*CURSOR c_gsm_channel IS
  SELECT channel FROM smsc_channel
  WHERE stn_id=ls_stnid and substr(ls_pageno,1,3)>=pg_no1 and substr(ls_pageno,1,3)<=pg_no2;
*/

BEGIN

ls_stnid := as_stnid; 
ls_pageno := as_pageno;

ls_debug := 'Select pag_ser_deg...';
SELECT cust_id, status, net_plan, repl_pass
    INTO  ls_cust_id,ls_status,ls_net_plan,ls_repl_pass
    FROM pag_ser_det
    WHERE ( stn_id = ls_stnid ) AND
          ( page_no = ls_pageno );

ls_orig_status := ls_status; 
if ls_status <> 'A' then
   ls_status := 'S'; 
end if;

ls_serial_no := '';
ls_debug := 'Select pag_ser ...';
SELECT serial_no INTO ls_serial_no
   FROM pag_ser WHERE cust_id = ls_cust_id;
if ls_serial_no = '' then
   ai_respcode := -110;
   as_resptext := 'Pager not found';
   return;
end if;

sp_stnid(ls_stnid, ls_pageno,
	 ls_temp, ls_reg_pag_sys, ls_temp, ls_stn_type,
	 ls_stnid_resptext, li_stnid_respcode);

if li_stnid_respcode <> 0 then
   ai_respcode := li_stnid_respcode;
   as_resptext := ls_stnid_resptext;
end if;

ls_debug := 'Select pager...';
SELECT model_code, freq1, capcode1, freq2, capcode2, freq3, capcode3
   INTO ls_model_code, ls_freq1, ls_capcode1,
        ls_freq2, ls_capcode2, ls_freq3, ls_capcode3
   FROM pager
   WHERE serial_no = ls_serial_no ;
if ls_model_code = '' then
   ai_respcode := -130;
   as_resptext := 'read model_code from PAGER is null!';
   return;
end if;

ls_debug := 'Select pager_model...';
SELECT pager_class, pager_code, char_type
   INTO ls_pager_class, ls_pager_type, ls_char_type
   FROM pager_model
   WHERE model_code = ls_model_code ;
if ls_pager_class = '' OR ls_pager_type = '' OR ls_char_type = '' then
   ai_respcode := -140;
   as_resptext := 'ls_pager_class = ' || ls_pager_class ||
                  'ls_pager_type = '  || ls_pager_type  ||
                  'ls_char_type = '   || ls_char_type;
   return;
end if;

ls_debug := 'Select net_plan...';
SELECT area_ctrl, net_map, net_access
   INTO ls_area_ctrl, ls_net_map, ls_net_access
   FROM net_plan
   WHERE net_plan = ls_net_plan;
if ls_area_ctrl = '' OR ls_net_map = '' OR ls_net_access = '' then
   ai_respcode := -150;
   as_resptext := 'area_ctrl = ' || ls_area_ctrl ||
                  'net_map = '   || ls_net_map   ||
                  'net_access = '|| ls_net_access;
   return;
end if;

async_pano1 := LPAD(ls_capcode1, 10, '0');

async_Format := '02';
ls_net_map := RPAD(ls_net_map, 64);

async_RegSys    := '';
async_SystPnIx  := '';
async_InSystem  := '';
async_OutSystem := '';

for I in 1..8 loop
   n := 6 * (I - 1) + 1;   
   ls_bms := SubStr(ls_net_map, n, 2);
   if ls_bms is not null and ls_bms <> '  ' then 
      ls_debug := 'Select sys_parm...';
      SELECT parm_val
	 INTO ls_local_bms_code
	 FROM sys_parm
	 WHERE parm_name = 'BMS_CODE';
      if ls_local_bms_code is null or Length(ls_local_bms_code) <> 2 then
         ai_respcode := -145;
         as_resptext := 'Invalid local bms_code:' || ls_local_bms_code;
         return;
      end if;
      if ls_bms = ls_local_bms_code then
	 ls_sys := ls_reg_pag_sys;
      else
	 ls_debug := 'Open cursor c_pag_sys...';
	 OPEN c_pag_sys;
	 ls_debug := 'Fetch cursor c_pag_sys...';
	 FETCH c_pag_sys INTO ls_sys;
	 if c_pag_sys%NOTFOUND or ls_sys = '' then
	    CLOSE c_pag_sys;
	    ai_respcode := -150;
            ls_temp := 'Fetch cursor to SELECT reg_pag_sys FROM reg_pag_sys WHERE bms_code = ' || ls_bms;
            as_resptext := ls_temp;
	    return;
	 end if;
	 CLOSE c_pag_sys;
      end if;
      async_RegSys := async_RegSys || RPAD(ls_sys, 4);

      ch := SubStr(ls_net_map, n+2, 1);

      if ch < '1' or ch > '8' then
         ai_respcode := -151;
         as_resptext := 'SystPnIx in netplan is invalid! must be 1 to 8';
         return;
      end if;
      async_SystPnIx  := async_SystPnIx  || ch;

      ch := SubStr(ls_net_map, n+3, 1);
      if ch <> 'Y' and ch <> 'N' then
         ai_respcode := -152;
         as_resptext := 'InSystem in netplan is invalid! must be Y or N';
         return;
      end if;
      async_InSystem  := async_InSystem  || ch;

      ch := SubStr(ls_net_map, n+4, 1);
      if ch <> 'Y' and ch <> 'N' then
         ai_respcode := -153;
         as_resptext := 'OutSystem in netplan is invalid! must be Y or N';
         return;
      end if;
      async_OutSystem := async_OutSystem || ch;

      ch := SubStr(ls_net_map, n+5, 1);
      if ch <> 'Y' and ch <> 'N' then
         ai_respcode := -154;
         as_resptext := 'DefaultCH in netplan is invalid! must be Y or N';
         return;
      end if;
      async_DefaultCH := async_DefaultCH || ch;

      li_area_num := Length(ls_area_ctrl);
      li_index := to_number(SubStr(async_SystPnIx, i, 1));
      ls_channel_group := '';  -- clean up
      for li_area in 1..li_area_num loop
         if SubStr(ls_area_ctrl, li_area, 1) <> 'N' then
            if li_index = 1 then
	       ls_freq := ls_freq1;
	    elsif li_index = 2 then
	       ls_freq := ls_freq2;
	    elsif li_index = 3 then
	       ls_freq := ls_freq3;
	    else
	       ai_respcode := -160;
	       as_resptext := 'PagSys Index must be 1, 2 or 3.';
	       return;
	    end if;
            ls_area := to_char(li_area);
	    OPEN c_channel;
	    loop
               ls_channel := '';
	       FETCH c_channel INTO ls_channel;
	       EXIT WHEN c_channel%NOTFOUND;
	       if Length(ls_channel) <> 4 then
		  CLOSE c_channel;
		  ai_respcode := -170;
		  as_resptext := 'Invalid channel length: ' ||
				 to_char(Length(ls_channel));
		  return;
	       end if;
               ls_channel_group := ls_channel_group || NVL(ls_channel, '    ');
            end loop;
	    CLOSE c_channel;
         end if; 
      end loop; 

      if I = 1 then
         async_channel1 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 2 then
         async_channel2 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 3 then
         async_channel3 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 4 then
         async_channel4 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 5 then
         async_channel5 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 6 then
         async_channel6 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 7 then
         async_channel7 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 8 then
         async_channel8 := NVL(ls_channel_group, RPAD(' ', 32));
      end if;
   end if; 
end loop;

if async_channel1 IS NULL then
   ai_respcode := -175;
   as_resptext := 'Channel empty! freq=' || ls_freq ||
                  ' char_type=' || ls_char_type ||
                  ' net_plan=' || ls_net_plan ||
                  ' area_ctrl=' || ls_area_ctrl;
   return;
end if;
if SubStr(async_channel1, 1, 4) = '    ' then
   ai_respcode := -180;
   as_resptext := 'Invalid first channel!';
   return;
end if;

async_GroupAcct := 'N';
async_DRAcct := 'N';
if as_type = 'M' then
   async_RoamCH := '$$$$$$$$'; -- 8 bytes
   async_RoamStart := '$$$$$$$$$$$$$$$$'; -- 16 bytes
   async_RoamEnd   := async_RoamStart;
else
   async_RoamCH := 'NNNNNNNN';
   async_RoamStart := RPAD(' ', 16);
   async_RoamEnd := RPAD(' ', 16);
end if;
async_OUTPwd := NVL(RPAD(ls_repl_pass, 8), '        ');

async_network_access := ls_net_access;

post_content := '';

open c_get_cust(ls_stnid, ls_pageno);
fetch c_get_cust into ls_gsmno,ls_status,ls_passwd,ls_pagtype,
      ls_call_word,ls_repl_word,ls_cust_name;
if c_get_cust%notfound then
   ai_respcode := -100;
   as_resptext := 'Not Found GSM NO';
   return;
end if;
close c_get_cust;
async_Status := ls_status;

async_IPSPRofN := '02'; 

if as_type = 'M' then
   async_Instr1 := RPAD('$', 50, '$');
else
   if ls_status = 'A' then 
      async_Instr1 := RPAD(' ', 50); 
   else
      if ls_status = 'S' then
         async_Instr1 := '机主要求停机';
         async_Instr1 := RPAD(async_Instr1, 50); 
      elsif ls_status = 'L' then
         async_Instr1 := '机主欠费停机';
         async_Instr1 := RPAD(async_Instr1, 50); 
      else         
         async_Instr1 := RPAD(' ', 50); 
      end if;
   end if;
end if;
If ls_orig_status<>'A' Then
 async_ActName1 := RPAD(ls_cust_name,12) || ls_gsmno||'呼机停 '|| '广东全球呼';
else
 async_ActName1 := RPAD(ltrim(rtrim(ls_cust_name)),18) || ls_gsmno || '广东全球呼';
end if;

async_ActName2 := RPAD(ltrim(rtrim(ls_cust_name)),30) || '广东全球呼';
If ls_pager_class = 'C' Then
  async_PagerType := '9'||SUBSTR(ls_gsmno,4,1);
Else 
  async_PagerType := '4'||SUBSTR(ls_gsmno,4,1);
End If;

async_pano2 := LPAD(SUBSTRB(ls_gsmno, 5,7), 10, '0');
async_pano3 := LPAD(SUBSTRB(ls_gsmno, 5,7), 10, '0');
/*
OPEN c_gsm_channel;
FETCH c_gsm_channel INTO ls_channel;
if c_gsm_channel%notfound then
   ai_respcode := -100;
   as_resptext := 'Not Found Channel';
   return;
end if;
CLOSE c_gsm_channel;

async_channel2 := ls_channel||SUBSTR(ls_gsmno,3,1);
*/
async_channel2 := '857'||SUBSTR(ls_gsmno,3,1);

IF Rtrim(substr(async_RegSys,1,4))='SZ3' THEN
  async_RegSys := RPAD(SUBSTR(async_RegSys,1,4),4)||'SZ4';
ELSE
  async_RegSys := RPAD(SUBSTR(async_RegSys,1,4),4)||'SZ3';
END IF;
async_InSystem := 'YY';
async_OutSystem := 'YY';
async_DefaultCH := 'YY';

post_content := RPAD(async_ActName1, 40) || RPAD(async_ActName2, 40);
post_content := post_content || async_PagerType;
post_content := post_content || async_PaNo1;
post_content := post_content || async_PaNo2;
post_content := post_content || async_PaNo3;
post_content := post_content || RPAD(async_SystPnIx,  8, '1');

post_content := post_content || async_Format;

post_content := post_content || RPAD(async_RegSys,   32);
post_content := post_content || RPAD(async_InSystem,  8, 'N');
post_content := post_content || RPAD(async_OutSystem, 8, 'N');

post_content := post_content || NVL(RPAD(async_Channel1, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel2, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel3, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel4, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel5, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel6, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel7, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel8, 32), '                                ');
post_content := post_content || RPAD(async_DefaultCH, 8, 'N');
post_content := post_content || async_GroupAcct;
post_content := post_content || async_DRAcct;
post_content := post_content || async_RoamCH;
post_content := post_content || async_RoamStart;
post_content := post_content || async_RoamEnd;
post_content := post_content || async_OUTPwd;
post_content := post_content || async_Status;
post_content := post_content || async_IPSPRofN;
post_content := post_content || async_Instr1;
post_content := post_content || 'Y';

if post_content IS NULL or length(post_content) = 0 then
   ai_respcode := -200;
   as_resptext := 'post_content is null or length is 0!';
   return;
else  -- successful!
   ai_respcode := 0;
   as_resptext := post_content;
end if;

EXCEPTION
   WHEN OTHERS THEN
      ROLLBACK;
      ai_respcode := SQLCODE;
      as_resptext := ls_debug;
END;
/
show errors
alter procedure sp_smsc_write_silent compile;
alter procedure sp_smsc_write compile;

