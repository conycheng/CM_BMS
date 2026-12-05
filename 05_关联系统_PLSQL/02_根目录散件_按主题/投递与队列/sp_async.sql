-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_ASYNC
*    Created by: Pony  96.3.28
*    argument: as_type: 'W' writing, 'M' Modify
*    W: Intro1 is space, M: Intro1 is $, not change

Notify Modification:
96.6.5 Table changed: channels table, change 279.31 registed to
        CMSZ, SZ2, SZ3;
96.6.6 Fixed the transfer problem of the first character of ActName
       cannot not be a Space char. I trim it, if length changed, then
       write back to cust table and sec_ser table if it is a Secretary Stn.
96.6.8 Fixed the Sectary call_word and repl_word is null, now check 
       it null first.
96.6.20 Fixed the overrun of repl_word, do not add the language hint
       when length of repl_word > 34.
96.6.28 Fixed the Instr1 content when the status is 'S' or 'L'
96.6.29 Added ls_orig_status, save it for use in Instr1
96.7.1  Found the ltrim&rtrim process is not working, then change to trim
        the call_word and repl_word in Select statement.
        Changed: if retransfer all content, change 25 '$' to 25 ' '
96.12.23 extented post fields, add RoamCH(C8), RoamStart(C16), RoamEnd(C16) 
        after DRAcct
96.12.28 when netplan is 'G', add in ActName1&ActName2
97.08.27 remark the 'SZ2 8532'
97.12.19 change format: +15
97.12.22 add 'CMHK' when netplan = 'J' 
97.12.29 extent Instr1 40->50
98.01.05 force to read stratus stn record in stn table depends on stn_type
98.06.11 when net_plan = 'N'(secretary no2), profile is '10'(not '09', '09' is for sw)
98.10.28 add roaming info at ActName1/ActName2
98.10.29 remove '全国频'
98.11.17 merge gz to sz's script
98.12.25 add '99021' (Ixx)
99.08.27 add IN_Pwd by lauhwa
00.07.24 Add channel for 16447,15915 by windy
***********************************************/

/* Stratus Account Record Detail
   	Asyncc Hook Info Maintenance
ActName (40) 	ActName2 (40)	Pager Type (2) 			=82   82
Capcode1 (10)	Capcode2 (10)	Capcode3 (10)			=30  112
Syst Pn IX (1)*8 	Format (2)				=10  122
Reg System (4)*8	In System (1)*8	Out System (1)*8	=48  170
Channel1 (4)*8 ................... Channel8 (4)*8		=256 426
Default CH (1)*8	Group Acct (1)	DR Acct (1)		=10  436
Roam CH (8)	Roam Start (16)		Roam End (16)		=40  476
OUT Pwd (8)	Status (1)		IPSProfNo (2)		=11  487
Instr1 (50)	Network Access	(1)				=51  538
IN Pwd (8)                                                      =8   546
*/

CREATE OR REPLACE PROCEDURE sp_build_async_data(
      as_stnid    IN  VARCHAR2,
      as_pageno   IN  VARCHAR2,
      as_type     IN  VARCHAR2,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

--stn_len          INTEGER;
--pageno_len       INTEGER;
repl_pass_len    INTEGER;

ls_cust_id       VARCHAR2(12);
ls_status        VARCHAR2(1);
ls_orig_status   VARCHAR2(1);
ls_net_plan      VARCHAR2(2);
ls_repl_pass     VARCHAR2(8);
ls_cust_name     VARCHAR2(40);
ls_stn_type      stn.stn_type%TYPE;
ls_sec_ser_type  sec_ser.sec_ser_type%TYPE;
ls_language      VARCHAR2(8);
ls_call_word     sec_ser.call_word%TYPE;
ls_repl_word     sec_ser.repl_word%TYPE;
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
li_actname1_len  NUMBER(3);
li_actname2_len  NUMBER(3);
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
async_Instr1     VARCHAR2(50); -- 97.12.19 25->40
async_network_access VARCHAR2(1);
async_INPwd      VARCHAR2(8);

/* NEW !!! */
ls_area_ctrl     VARCHAR2(32);
ls_net_map       VARCHAR2(64);
ls_net_access    VARCHAR2(1);
I                NUMBER;
li_area          NUMBER;
n                NUMBER;
ls_bms           VARCHAR2(2);
ls_sys           VARCHAR2(4);
ls_index         VARCHAR2(2);
ls_freq          freq.freq%TYPE;
ls_local_bms_code VARCHAR2(2);
li_area_num      NUMBER;
li_index         NUMBER;
ls_area          VARCHAR2(32);
ls_channel_group VARCHAR2(256);
ch               VARCHAR2(1);
ls_debug         VARCHAR2(50);
ls_temp          VARCHAR2(100);

ls_stnid	 VARCHAR2(4); --98.01.05+
ls_pageno        VARCHAR2(8); --98.01.05+
--li_len		 NUMBER(2);   --98.01.05+
--ls_stratus_stnid VARCHAR2(40);--98.01.05+
ls_stnid_resptext VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_sign          VARCHAR2(16);

CURSOR c_pag_sys IS
   SELECT reg_pag_sys
      FROM reg_pag_sys
      WHERE bms_code = ls_bms;
 
CURSOR c_channel IS
   SELECT DISTINCT channel
      FROM channel
      WHERE freq = ls_freq AND reg_pag_sys = ls_sys AND
            area = ls_area AND char_type = ls_char_type;

CURSOR get_sec_ser(this_stnid varchar2, this_pageno number) IS
   SELECT sec_ser_type, language, LTRIM(RTRIM(call_word)),
          LTRIM(RTRIM(repl_word))
      FROM sec_ser
      WHERE stn_id = this_stnid  AND
            page_no = this_pageno;
 
BEGIN

--98.01.05+
ls_stnid := as_stnid; 
ls_pageno := as_pageno;

--stn_len := Length(ls_stnid);
--pageno_len := Length(ls_pageno);

ls_debug := 'Select pag_ser_deg...';
SELECT cust_id, status, net_plan, repl_pass
    INTO  ls_cust_id,ls_status,ls_net_plan,ls_repl_pass
    FROM pag_ser_det
    WHERE ( stn_id = ls_stnid ) AND
          ( page_no = ls_pageno );
-- convert the status of BMS to the status of Paging System
ls_orig_status := ls_status; -- save it for use later
if ls_status <> 'A' then
   ls_status := 'S';  -- 'L','S','W' = 'S'uspend, 'A' = 'A' not changed
end if;

-- check the pager info
ls_serial_no := '';
ls_debug := 'Select pag_ser ...';
SELECT serial_no INTO ls_serial_no
   FROM pag_ser WHERE cust_id = ls_cust_id;
if ls_serial_no = '' then
   ai_respcode := -110;
   as_resptext := 'Pager not found';
   return;
end if;

-------- Read customer name -----------
ls_debug := 'Select cust...';
SELECT name
   INTO ls_cust_name
   FROM cust WHERE cust_id = ls_cust_id;
if ls_cust_name IS NULL or ls_cust_name = '' then
   ls_cust_name := '客户';
   ls_debug := 'Update cust where cust_id = ' || ls_cust_id;
   UPDATE cust
      SET name = ls_cust_name
      WHERE cust_id = ls_cust_id;
   COMMIT;
else
   li_actname1_len := Length(ls_cust_name);
   ls_cust_name := LTRIM(RTRIM(ls_cust_name));
   if li_actname1_len <> Length(ls_cust_name) then -- if original have left or right space
      ls_debug := 'Update cust where cust_id = ' || ls_cust_id;
      UPDATE cust
         SET name = ls_cust_name
         WHERE cust_id = ls_cust_id;
      COMMIT;
   end if;
end if;


--------- Read stn_type, RegPagSys and bms_code ------------
-- 98.01.05+
sp_stnid(ls_stnid, ls_pageno,
	 ls_temp, ls_reg_pag_sys, ls_temp, ls_stn_type,
	 ls_stnid_resptext, li_stnid_respcode);
--debug

if li_stnid_respcode <> 0 then
   ai_respcode := li_stnid_respcode;
   as_resptext := ls_stnid_resptext;
end if;

-- if the stn_type is '12'(secretary) then read the greeting word, reply
-- words, sectorary service type and language.

if ls_stn_type = '12' then
   ls_debug := 'Select sec_ser... ' || ls_stnid || ls_pageno;
/*
   SELECT sec_ser_type, language, LTRIM(RTRIM(call_word)), LTRIM(RTRIM(repl_word))
      INTO ls_sec_ser_type, ls_language, ls_call_word, ls_repl_word
      FROM sec_ser
      WHERE stn_id = ls_stnid  AND
              page_no = ls_pageno;
*/
   open get_sec_ser(ls_stnid,ls_pageno);  -- Change by Lauhwa 1999/01/19
   fetch get_sec_ser
      INTO ls_sec_ser_type, ls_language, ls_call_word, ls_repl_word;
   if get_sec_ser%notfound then
      ls_call_word := '请问哪位找?';
      ls_repl_word := '请问有何吩咐?';
      ls_language  := '1';
      ls_sec_ser_type := '';
      -- ls_debug := 'Select sec_ser ok';
   elsif ls_call_word IS NULL OR ls_repl_word IS NULL then
      ls_debug := 'Update sec_ser...';
      ls_call_word := '请问哪位找?';
      ls_repl_word := '请问有何吩咐?';
      UPDATE sec_ser
         SET call_word = ls_call_word, repl_word = ls_repl_word
         WHERE stn_id = ls_stnid AND page_no = ls_pageno;
      COMMIT; 
   /*
   else
      li_actname1_len := Length(ls_call_word);
      li_actname2_len := Length(ls_repl_word);
      ls_call_word := LTRIM(RTRIM(ls_call_word));
      ls_repl_word := LTRIM(RTRIM(ls_repl_word));
      if li_actname1_len <> Length(ls_call_word) OR
         li_actname2_len <> Length(ls_repl_word)  then -- if original have left or right space
         ls_debug := 'Update sec_ser where stn_id = ' || ls_stnid || 'and page_no = ' || ls_pageno;
         UPDATE sec_ser
            SET call_word = ls_call_word, repl_word = ls_repl_word
            WHERE stn_id = ls_stnid AND page_no = ls_pageno;
         COMMIT;
      end if;
   */
   close get_sec_ser;
   end if;
 
   /*async_ActName1 := ls_call_word;*/  /*Pony- 97.05.12*/
   if ls_language = '2' then
    --  ls_language := '粤语';
       ls_language := '粤';
   else
    --  ls_language := '国语';
       ls_language := '国';
   end if;
   /*pony+ 97.05.12*/
   if Length(ls_call_word) <= 34 then  -- 34_6 = 40, '(XXXX)' = 6
   --   async_ActName1 := '(' || ls_language || ')' || ls_call_word;
      async_ActName1 := ls_call_word;
   else
      async_ActName1 := ls_call_word;
   end if;

   if Length(ls_repl_word) <= 34 then  -- 34+6 = 40, '(XXXX)' = 6
    --  async_ActName2 := '(' || ls_language || ')' || ls_repl_word;
      async_ActName2 := ls_repl_word;
   else
      async_ActName2 := ls_repl_word;
   end if;

elsif ls_stnid = 'H' then -- '95800' add 'NNNNNNNN' 98.10.8 by pony+
   -- Changed by Lauhwa at 98/10/29
   if length(ls_pageno) < 7 then
      async_ActName1 := RPAD(ls_cust_name, 28) || 'NNNN';
   else
      async_ActName1 := RPAD(ls_cust_name, 40);
   end if;
   async_ActName2 := async_ActName1; 
else
   async_ActName1 := ls_cust_name;
   async_ActName2 := async_ActName1;
end if;

--Add on 1999/07/27 
ls_sign := '';
ls_debug := 'Select Identify...';
SELECT identify INTO ls_sign FROM net_plan WHERE net_plan=ls_net_plan;

async_ActName1:=RPAD(async_ActName1,40-LENGTHB(RTRIM(ls_sign)))||RTRIM(ls_sign);
async_ActName2:=RPAD(async_ActName2,40-LENGTHB(RTRIM(ls_sign)))||RTRIM(ls_sign);

--Add by windy on 1999/08/19
if ls_stnid = 'E' and ls_net_plan= 'L' then
   async_ActName1 := RPAD(async_ActName1,28) || 'NNNN' || '广东本地';
   async_ActName2 := RPAD(async_ActName2,28) || 'NNNN' || '广东本地'; 
end if;

if ls_sign = '' or ls_sign is null then
   if ls_net_plan = 'G' then
      if ls_stn_type = '11' then
         async_ActName1 := RPAD(async_ActName1, 32) || '广东全国';
         async_ActName2 := RPAD(async_ActName2, 32) || '广东全国';
      elsif ls_stn_type = '12' then
         async_ActName1 := RPAD(async_ActName1, 30) || '广东全国HK';
         async_ActName2 := RPAD(async_ActName2, 30) || '广东全国HK';
      end if;
   end if;
   if ls_net_plan = 'O' then
      if ls_stn_type = '11' then
         async_ActName1 := RPAD(async_ActName1, 32) || '广东中港';
         async_ActName2 := RPAD(async_ActName2, 32) || '广东中港';
      elsif ls_stn_type = '12' then
         async_ActName1 := RPAD(async_ActName1, 30) || '广东中港HK';
         async_ActName2 := RPAD(async_ActName2, 30) || '广东中港HK';
      end if;
   end if;
end if;

--  use serial_no to read pager's model_code, frequences and capcodes.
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

-- use model_code to read pager_class, pager_code and char_type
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

--- ****** New !!! ********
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

-- Fill async string for return
async_PagerType := ls_pager_type;
async_pano1 := LPAD(ls_capcode1, 10, '0');
if ls_capcode2 IS NULL then
   ls_capcode2 := ls_capcode1;
end if;
if ls_capcode3 IS NULL then
   ls_capcode3 := ls_capcode1;
end if;

async_pano2 := LPAD(ls_capcode2, 10, '0');
async_pano3 := LPAD(ls_capcode3, 10, '0');
if ls_stnid = 'A' and ls_pageno = '229138' then
   async_pano2 := '0009899900';
   async_pano3 := '0009899900';
end if;
async_Format := '01';
ls_net_map := RPAD(ls_net_map, 64);
--dbms_output.put_line('ls_net_map = ' || ls_net_map || '.');
async_RegSys    := '';
async_SystPnIx  := '';
async_InSystem  := '';
async_OutSystem := '';

/**************** Build Channels ******************************************
for i in 1..8 loop
   if bms_code is not empty then
      1. construct the RegPagSys, SystPnIx, InSystem and OutSystem strings;
      2. use area_ctrl to calculate all the available channels
         under this RegPagSys;
      BTW: remember when you calculate the channels, you should use the
           SystPnIx to decide to use which freq(there are max 3 freqs
           available).
      3. fill the channels into the accordingate strings CHANNELx depend
         on the RegPagSys.
   end if;
end loop;
now all the channel map is ready.
***************************************************************************/

for I in 1..8 loop
   n := 6 * (I - 1) + 1;   -- offset in ls_net_map

   /* first find out the reg_pag_sys */
   ls_bms := SubStr(ls_net_map, n, 2);

   /* skip the empty items, this means that the channels cannot
      filled under an empty bms_code. */
   if ls_bms is not null and ls_bms <> '  ' then -- ls_bms <> '  ' and ls_bms <> '' then
      /*
      if this bms_code is local bms_code, then
	 use the ls_reg_pag_sys which is fetched by the stn_id
      else
	 declare a cursor to fetch any (now I use the first one)
	 PagSys in that bms system.
      end if
      */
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

      /*---- step 2 -----
	   net_plan -> area \
		reg_pag_sys  \----> channel(s) -> pag_sys(if not local bms,
		       freq  /----> maybe fetch multiple pag_sys, just use anyone
		  char_type /
      */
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
         end if; -- end <> 'N'
      end loop; -- end of for li_area in 1..li_area_num

      if I = 1 then
         async_channel1 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 2 then
         async_channel2 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 3 then
         async_channel3 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 4 then
         -- pony+ 97.07.09 for adding roaming channel of Daqing
         --if ls_net_plan = 'G' then
         --   async_channel4 := RPAD('8532', 32);
         --else
            async_channel4 := NVL(ls_channel_group, RPAD(' ', 32));
         --end if;
      elsif I = 5 then
         async_channel5 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 6 then
         async_channel6 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 7 then
         async_channel7 := NVL(ls_channel_group, RPAD(' ', 32));
      elsif I = 8 then
         async_channel8 := NVL(ls_channel_group, RPAD(' ', 32));
      end if;
   end if; -- end of ls_bms <> '  ' and ls_bms <> ''
end loop;

-- Windy+ for 16447 2000.07.24
If ls_freq1='16447' and (ls_stnid in ('D6','D8','D9','9901')) Then
  async_channel2 := RPAD('9250',32);
  async_channel3 := RPAD('8510',32);
  async_channel4 := RPAD('8510',32);
End If;
If ls_freq1='15915' and (ls_net_plan in ('A','C','F','M','L','V')) Then
  async_channel2 := RPAD('8531',32);
  async_channel3 := RPAD('8511',32);
  async_channel4 := RPAD('8571',32);
end if;

/* checking, make sure the first channel is not empty! */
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
   -- 97.12.23+
   async_RoamCH := '$$$$$$$$'; -- 8 bytes
   async_RoamStart := '$$$$$$$$$$$$$$$$'; -- 16 bytes
   async_RoamEnd   := async_RoamStart;
else
   async_RoamCH := 'NNNNNNNN';
   async_RoamStart := RPAD(' ', 16);
   async_RoamEnd := RPAD(' ', 16);
end if;
async_OUTPwd := NVL(RPAD(ls_repl_pass, 8), '        ');
async_Status := ls_status;

-- pony+ 98.6.11
if ls_net_plan = 'N' then
   async_IPSPRofN := '10'; --'09';
else
   async_IPSPRofN := '01'; 
   if substr(ls_stnid,1,1) = 'I' or ls_stnid='5530' then  --kevin modify 2001/11/02 ls_stnid=5530 
      async_IPSPRofN := '09'; -- modify by lauhwa at 1999/01/04
   elsif substr(ls_stnid,1,1)='X' then
      async_IPSPRofN := '07';
      --'X' added by kooni for car security at 1999/6/4 
   elsif
      (ls_stnid = 'D5' or ls_stnid = 'D6' or ls_stnid = 'D7'
       or ls_stnid = 'D8' or ls_stnid = 'D9' 
       or ls_stnid='5548') then
      async_IPSPRofN := '02'; 
   end if;
end if;

-- test by lauhwa 1999/08/05

if ls_stnid = 'C' and ls_pageno = '886689' then
   async_IPSPRofN := '05';
end if;

if as_type = 'M' then
   -- 97.12.23+, 97.12.29+
   async_Instr1 := RPAD('$', 50, '$');
else
   if ls_orig_status = 'A' then -- Active
      async_Instr1 := RPAD(' ', 50); -- 97.12.19 25->40
   else
      if ls_orig_status = 'S' then
         async_Instr1 := '机主要求停机';
         async_Instr1 := RPAD(async_Instr1, 50); --97.12.19 25->40, 12.29 40->50
      elsif ls_orig_status = 'L' then
         async_Instr1 := '机主欠费停机';
         async_Instr1 := RPAD(async_Instr1, 50); --97.12.19 25->40, 12.29 40->50
      else         
         async_Instr1 := RPAD(' ', 50); -- 97.12.19 25->40, 12.29 40->50
      end if;
   end if;
end if;

async_network_access := ls_net_access;

post_content := '';

/* -----------------------------------------------------------------
-- All Noted by lauhwa 1999/07/28

   Note: The customer whose netplan is 'C' which means paid for CallIn in HK
   must add 'CMHK' in the ActName1 and ActName2. 
if ls_net_plan = 'C' or ls_net_plan = 'J'  then -- 97.12.22
   post_content := RPAD(async_ActName1, 36) || 'CMHK' ||
                   RPAD(async_ActName2, 36) || 'CMHK';

-- Noted by Lauhwa at 98/10/29
elsif ls_net_plan in ('G','I') and ls_freq1 = '28086' then 
   -- 96.12.28,96.12.31 +'I', + '28086'
   post_content := RPAD(async_ActName1, 34) || '全国频' ||
                   RPAD(async_ActName2, 34) || '全国频';

else
   post_content := RPAD(async_ActName1, 40) || RPAD(async_ActName2, 40);
end if;

if as_stnid = '3020' then
   post_content := RPAD(async_ActName1, 34) || '自动台' ||
                   RPAD(async_ActName2, 34) || '自动台';
end if;

if ls_stnid = 'H' and ls_freq1 = '15915' then  -- + 1999/01/19 by Lauhwa
  async_ActName1 := RPAD(async_ActName1, 32) || '广东区域';
  async_ActName2 := RPAD(async_ActName2, 32) || '广东区域';
  post_content := RPAD(async_ActName1, 40) || RPAD(async_ActName2, 40);
end if;
------------------------------------------------------------------
*/
--Add by Windy at 99/08/24
if ls_net_plan='G' and ls_freq1 = '28063' Then
  If ls_stn_type = '11' Then
    async_ActName1 := RPAD(async_ActName1,33) || '广东国2';
    async_ActName2 := RPAD(async_ActName2,33) || '广东国2';
  elsif ls_stn_type = '12' Then
    async_ActName1 := RPAD(async_ActName1,31) || '广东国2HK';
    async_ActName2 := RPAD(async_ActName2,31) || '广东国2HK';
  End if;
End if;
If ls_net_plan='P' and ls_freq1 = '28063' Then
   async_ActName1 :=RPAD(async_ActName1,31) || '广东国2HK';
   async_ActName2 :=RPAD(async_ActName2,31) || '广东国2HK';
End if;
--
post_content := RPAD(async_ActName1, 40) || RPAD(async_ActName2, 40);
post_content := post_content || async_PagerType;
post_content := post_content || async_PaNo1;
post_content := post_content || async_PaNo2;
post_content := post_content || async_PaNo3;
if ls_stnid = 'A' and ls_pageno = '229138' then
   post_content := post_content || '11113111';
else   
   post_content := post_content || RPAD(async_SystPnIx,  8, '1');
end if;
post_content := post_content || async_Format;
/*
--pony+ 97.07.08 roaming channel
if ls_net_plan = 'G' then
   async_RegSys := async_RegSys || 'SZ2';
   async_InSystem := async_InSystem || 'Y';
   async_OutSystem := async_OutSystem || 'Y';
end if;
*/
--Windy+ for 16447 2000.07.24
If ls_freq1='16447' and (ls_stnid in ('D6','D8','D9','9901')) Then
   async_RegSys := async_RegSys || RPAD('GD1',4)||RPAD('GD3',4)||RPAD('GD4',4);
   async_InSystem := async_InSystem ||'Y'||'Y'||'Y';
   async_OutSystem := async_OutSystem ||'Y'||'Y'||'Y';
End If;
If ls_freq1='15915' and (ls_net_plan in ('A','C','F','M','L','V')) Then
   async_RegSys := async_RegSys || RPAD('GD1',4)||RPAD('GD3',4)||RPAD('GD4',4);
   async_InSystem := async_InSystem ||'Y'||'Y'||'Y';
   async_OutSystem := async_OutSystem ||'Y'||'Y'||'Y';
end if;

if ls_stnid = 'A' and ls_pageno = '229138' then
   post_content := post_content || RPAD(async_RegSys, 16) || RPAD('SZ3', 16);
   post_content := post_content || 'YYYYYNNN';
   post_content := post_content || 'YYYYYNNN';
else
   post_content := post_content || RPAD(async_RegSys,   32);
   post_content := post_content || RPAD(async_InSystem,  8, 'N');
   post_content := post_content || RPAD(async_OutSystem, 8, 'N');
end if;
post_content := post_content || NVL(RPAD(async_Channel1, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel2, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel3, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel4, 32), '                                ');
if ls_stnid = 'A' and ls_pageno = '229138' then
   post_content := post_content || RPAD('9220', 32);
else 
   post_content := post_content || NVL(RPAD(async_Channel5, 32), '                                ');
end if;
post_content := post_content || NVL(RPAD(async_Channel6, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel7, 32), '                                ');
post_content := post_content || NVL(RPAD(async_Channel8, 32), '                                ');
if ls_stnid = 'A' and ls_pageno = '229138' then
   post_content := post_content || 'YYYYYNNN';
else
   post_content := post_content || RPAD(async_DefaultCH, 8, 'N');
end if;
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
/*
-- add by lauhwa 1999/08/27
async_INPwd := ' ';
if ls_stnid = 'H' and ls_pageno = '1238341' then
   async_INPwd := '1438';
end if;
post_content := post_content || rpad(async_INPwd,8);
*/
if post_content IS NULL or length(post_content) = 0 then
   ai_respcode := -200;
   as_resptext := 'post_content is null or length is 0!';
   return;
else  -- successful!
   ai_respcode := 0;
   as_resptext := post_content;
end if;
/* debug 
insert into debug values(sysdate, post_content);
insert into debug values(sysdate, async_Channel1);
insert into debug values(sysdate, async_Channel2);
insert into debug values(sysdate, async_Channel3);
insert into debug values(sysdate, async_Channel4);
insert into debug values(sysdate, async_Channel5);
insert into debug values(sysdate, async_Channel6);
insert into debug values(sysdate, async_Channel7);
insert into debug values(sysdate, async_Channel8);
commit;
*/
EXCEPTION
   WHEN OTHERS THEN
      ROLLBACK;
      ai_respcode := SQLCODE;
      as_resptext := ls_debug;
END;

/
show errors;

@sp_postm
@sp_postw
alter procedure sp_post_write_silent compile;
alter procedure reco_pager compile;
alter procedure service_stop compile;
alter procedure stop_pager compile;
alter procedure clear_pageno compile;
alter procedure send_fina_call compile;
alter procedure send_fina_stop compile;


