-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_build_bpgsm_data
(
	as_stnid    IN  VARCHAR2,
	as_pageno   IN  VARCHAR2,
	as_type     IN  VARCHAR2,
	as_actcode  IN  VARCHAR2,
	ai_respcode OUT NUMBER,
	as_resptext OUT VARCHAR2
) IS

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
post_content     VARCHAR2(550);
li_actname1_len  NUMBER(3);
li_actname2_len  NUMBER(3);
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
/* NEW !!! */
ls_area_ctrl     	VARCHAR2(32);
ls_net_map       	VARCHAR2(64);
ls_net_access    	VARCHAR2(1);
I                	NUMBER;
li_area          	NUMBER;
n                	NUMBER;
ls_bms           	VARCHAR2(2);
ls_sys           	VARCHAR2(4);
ls_index         	VARCHAR2(2);
ls_freq          	freq.freq%TYPE;
ls_local_bms_code VARCHAR2(2);
li_area_num      	NUMBER;
li_index         	NUMBER;
ls_area          	VARCHAR2(32);
ls_channel_group 	VARCHAR2(256);
ch               	VARCHAR2(1);
ls_debug         	VARCHAR2(50);
ls_temp           VARCHAR2(100);
ls_stnid  			VARCHAR2(4); --98.01.05+
ls_pageno        	VARCHAR2(15); --98.01.05+
--li_len   NUMBER(2);   --98.01.05+
--ls_stratus_stnid VARCHAR2(40);--98.01.05+
ls_stnid_resptext VARCHAR2(100);
li_stnid_respcode NUMBER;
ls_rowid         	varchar2(20);
as_gsmno         	varchar2(20);
ls_pagtype       	varchar2(20);
pager_regsys_num 	number(2);
pager_channel    	varchar2(256);
default_channel  	varchar2(8);
ls_pagerid       	VARCHAR2(15);
ls_passwd        	VARCHAR2(8);
ls_capcode       	VARCHAR2(10);
ls_format        	VARCHAR2(2);
ls_actcode       	varchar2(1);
use_capcode      	varchar2(10);
channel_num      	number(2);
channel_temp     	varchar2(256);
channel_new      	varchar2(256);
str1 					varchar2(4);
ls_comid		varchar2(10);
ls_desc			varchar2(10);
---------------------------------------------------------------
CURSOR c_pag_sys IS
   SELECT reg_pag_sys FROM reg_pag_sys
      WHERE bms_code = ls_bms;

CURSOR c_channel IS
   SELECT DISTINCT channel FROM channel
      WHERE freq = ls_freq AND reg_pag_sys = ls_sys AND
            area = ls_area AND char_type = ls_char_type;

CURSOR c_get_cust(this_stnid varchar2, this_pageno varchar2) IS
   SELECT cust_id, status, net_plan, repl_pass
      FROM pag_ser_det
       WHERE stn_id = this_stnid  AND  page_no = this_pageno;

cursor c_change_sz4_channel(this_channel varchar2) is
   select sz3_channel from channel_contrast
      where sz4_channel = this_channel;

cursor c_change_sz2_channel(this_channel varchar2) is
   select sz3_channel from channel_contrast
      where sz2_channel = this_channel;
----------------------------------------------------------------
BEGIN
	ls_stnid   := as_stnid;
	ls_pageno  := as_pageno;
	ls_actcode := as_actcode;
/*
	SELECT cust_id, rowid
    INTO  ls_cust_id,ls_rowid
    FROM pag_ser_det
    WHERE ( stn_id = ls_stnid ) AND
          ( page_no = ls_pageno );   -- get virtual GSM Number such as '138'
	select stn_id, page_no
    into ls_stnid,ls_pageno
    from pag_ser_det
    where cust_id = ls_cust_id and rowid <> ls_rowid; -- get the Actual Account
	SELECT cust_id, status, net_plan, repl_pass
    INTO  ls_cust_id,ls_status,ls_net_plan,ls_repl_pass
    FROM pag_ser_det
    WHERE ( stn_id = ls_stnid ) AND
          ( page_no = ls_pageno );
*/
	open c_get_cust(ls_stnid, ls_pageno);
	fetch c_get_cust into ls_cust_id,ls_status,ls_net_plan,ls_repl_pass;
	if c_get_cust%notfound then
   	
   	   ls_actcode:= '-';
	end if;
	close c_get_cust;
--------- Read stn_type, RegPagSys and bms_code ------------
-- 98.01.05+
	if ls_actcode = '+' then   -- + lauhwa 1999/05/20
   	   sp_stnid(ls_stnid, ls_pageno,ls_temp, ls_reg_pag_sys, ls_temp, ls_stn_type,
           ls_stnid_resptext, li_stnid_respcode);
	   if li_stnid_respcode <> 0 then
   	      ai_respcode := li_stnid_respcode;
      	      as_resptext := ls_stnid_resptext;
   	   end if;
	end if;
	as_gsmno := as_stnid || as_pageno;

	SELECT STATUS, CALL_NO, RPAD(PASSWD, 8), MOBILE_TYPE,
       SUBSTRB(RPAD(NVL(CALL_WORD,' '), 40),1,40),
       SUBSTRB(RPAD(NVL(REPL_WORD,' '), 40),1,40),com_id
 	INTO ls_status, ls_pagerid, ls_passwd, ls_pagtype,
        ls_call_word, ls_repl_word,ls_comid
	FROM SMS_CUST
	WHERE GSM_NO = as_gsmno ;
	if ls_status <> 'A' then
   	ls_status := 'S';
	end if;
	ls_pagerid := as_gsmno;
	ls_format := ' 1';
	ls_capcode := SUBSTRB(as_gsmno, 5,7);
	if ls_pagtype='C' then
   	ls_pagtype := ' 9';
	else
   	ls_pagtype := '21';
	end if;
	-- modified 2002.04.15
	if substr(ls_comid,1,2)='SZ' then
	   SELECT substrb(descript,1,8) INTO ls_desc
	   FROM sms_company WHERE com_id=ls_comid;
	   ls_repl_word := substrb(RPAD(nvl(ls_repl_word,' '),40),1,32) || ls_desc;
	end if;
	--kevin+ 02/09/02
	if as_type='M' then
	   async_Instr1 :=RPAD('$',50,'$');
	else
	   async_Instr1 :=RPAD(' ',50,' ');
	end if;
	--end+
-------------------------------------------------------------------
-------------------------------------------------------------------
-- build the GSM string first
	post_content := ls_call_word || ls_repl_word;
	post_content := post_content || ls_pagtype;
	post_content := post_content || lpad(ls_capcode,10);
	post_content := post_content || lpad(ls_capcode,10);
	post_content := post_content || lpad(ls_capcode,10);
	post_content := post_content || RPAD('1',  8, '1');
	post_content := post_content || ls_format;
	post_content := post_content || RPAD('SZ3', 32);
	post_content := post_content || RPAD('Y', 8, 'N');
	post_content := post_content || 'YNNNNNNN';
	post_content := post_content || RPAD('9221', 32);
	post_content := post_content || RPAD(' ', 224, ' ');
	post_content := post_content || RPAD('Y', 18, 'N');
	post_content := post_content || RPAD(' ',32, ' ');
	post_content := post_content || ls_passwd;
	post_content := post_content || ls_status;
	post_content := post_content || '01';
	post_content := post_content || async_Instr1;
	post_content := post_content || 'Y';
	
-------------------------------------------------------------------
-------------------------------------------------------------------
	if ls_actcode = '+' then   -- + lauhwa 1999/05/20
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
	async_pano2     := LPAD(ls_capcode2, 10, '0');
	async_pano3     := LPAD(ls_capcode3, 10, '0');
	async_Format    := '01';
	ls_net_map      := RPAD(ls_net_map, 64);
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
	/* checking, make sure the first channel is not empty! */
		if async_channel1 IS NULL then
   		ai_respcode := -175;
   		as_resptext := 'Channel empty! freq=' || ls_freq ||
                  ' char_type=' || ls_char_type ||
                  ' net_plan=' || ls_net_plan ||
                  ' area_ctrl=' || ls_area_ctrl;
		   return;
		end if;
----------------------------------------------------
----------------------------------------------------
		if ls_reg_pag_sys = 'SZ4' then
   		channel_num := nvl(length(rtrim(async_channel1))/4,0);
		   channel_new := '';
		   for i in 1 .. channel_num loop
		     	channel_temp := '';
		     	open c_change_sz4_channel(substr(async_channel1,4*(i-1)+1,4));
		     	fetch c_change_sz4_channel into channel_temp;
		     	channel_new := channel_new || channel_temp;
		     	close c_change_sz4_channel;
			end loop;
			async_channel1 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel2))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz4_channel(substr(async_channel2,4*(i-1)+1,4));
				fetch c_change_sz4_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz4_channel;
			end loop;
			async_channel2 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel3))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz4_channel(substr(async_channel3,4*(i-1)+1,4));
				fetch c_change_sz4_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz4_channel;
			end loop;
			async_channel3 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel4))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz4_channel(substr(async_channel4,4*(i-1)+1,4));
				fetch c_change_sz4_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz4_channel;
			end loop;
			async_channel4 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel5))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz4_channel(substr(async_channel5,4*(i-1)+1,4));
				fetch c_change_sz4_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz4_channel;
			end loop;
			async_channel5 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel6))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz4_channel(substr(async_channel6,4*(i-1)+1,4));
				fetch c_change_sz4_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz4_channel;
			end loop;
			async_channel6 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel7))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz4_channel(substr(async_channel7,4*(i-1)+1,4));
				fetch c_change_sz4_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz4_channel;
			end loop;
			async_channel7 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel8))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz4_channel(substr(async_channel8,4*(i-1)+1,4));
				fetch c_change_sz4_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz4_channel;
			end loop;
			async_channel8 := rpad(channel_new, 32);
		elsif ls_reg_pag_sys = 'SZ3' then
			channel_num := nvl(length(rtrim(async_channel1))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz2_channel(substr(async_channel1,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
			async_channel1 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel2))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz2_channel(substr(async_channel2,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
			async_channel2 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel3))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz2_channel(substr(async_channel3,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
			async_channel3 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel4))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
 				open c_change_sz2_channel(substr(async_channel4,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
			async_channel4 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel5))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz2_channel(substr(async_channel5,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
			async_channel5 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel6))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz2_channel(substr(async_channel6,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
			async_channel6 := rpad(channel_new, 32);
			channel_num := nvl(length(rtrim(async_channel7))/4,0);
			channel_new := '';
			for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz2_channel(substr(async_channel7,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
			async_channel7 := rpad(channel_new, 32);
 			channel_num := nvl(length(rtrim(async_channel8))/4,0);
			channel_new := '';
   		for i in 1 .. channel_num loop
				channel_temp := '';
				open c_change_sz2_channel(substr(async_channel8,4*(i-1)+1,4));
				fetch c_change_sz2_channel into channel_temp;
				channel_new := channel_new || channel_temp;
				close c_change_sz2_channel;
			end loop;
   		async_channel8 := rpad(channel_new, 32);
		end if;
----------------------------------------------------
----------------------------------------------------
		if SubStr(async_channel1, 1, 4) = '    ' then
   		ai_respcode := -180;
   		as_resptext := 'Invalid first channel!';
   		return;
		end if;
/*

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
*/
		async_network_access := ls_net_access;
---------------------------------------------------------------------
		pager_regsys_num := lengthb(rtrim(async_RegSys))/4;
		pager_channel :=
              NVL(RPAD(async_Channel1, 32), '                                ')
           || NVL(RPAD(async_Channel2, 32), '                                ')
           || NVL(RPAD(async_Channel3, 32), '                                ')
           || NVL(RPAD(async_Channel4, 32), '                                ')
           || NVL(RPAD(async_Channel5, 32), '                                ')
           || NVL(RPAD(async_Channel6, 32), '                                ')
           || NVL(RPAD(async_Channel7, 32), '                                ')
           || NVL(RPAD(async_Channel8, 32), '                                ');
		use_capcode := '1' || rpad('2', pager_regsys_num, '2')
               || rpad('1', 8-pager_regsys_num-1, '1');
		default_channel := rpad('Y', pager_regsys_num+1, 'Y')
                || rpad('N', 8-pager_regsys_num-1, 'N');
		if async_PagerType <> '76' then  -- add by lauhwa 1999/06/15
   		async_PagerType := ' 9';
		end if;
		post_content := substrb(post_content, 1, 80)
          || async_PagerType
          || substrb(post_content, 83, 10)
          || async_pano1
          || substrb(post_content, 103, 10)
          || use_capcode
          || substrb(post_content, 121, 6)
          || rpad(async_RegSys, 28)
          || rpad('Y', pager_regsys_num+1, 'Y')
          || rpad('N', 8-pager_regsys_num-1, 'N')
          || rpad('Y', pager_regsys_num+1, 'Y')
          || rpad('N', 8-pager_regsys_num-1, 'N')
          || substrb(post_content, 171, 32)
          || substrb(pager_channel, 1, 224)
          || rpad('Y', pager_regsys_num+1, 'Y')
          || rpad('N', 8-pager_regsys_num-1, 'N')
          || substrb(post_content, 435, 104);
          || substrb(post_content, 435, 53)
          || RPAD('$',50,'$')
          || 'Y';
	end if;  -- + lauhwa 1999/05/20
	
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