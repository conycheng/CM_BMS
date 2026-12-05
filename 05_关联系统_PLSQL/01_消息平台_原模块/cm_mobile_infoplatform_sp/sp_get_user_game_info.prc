-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_get_user_game_info
( v_gsmno		IN	VARCHAR2,
  --用户出入手机号码，例如13809866606
  v_actcode		IN	VARCHAR2,
  --用户输入操作编码，例如广东心动百分百游戏，用户输入AI或AQD；AI为别名，AQD为游戏代码；
  v_destno		IN	VARCHAR2,
  --用户输入短信号码，例如广东09580；
  v_user_status		OUT	VARCHAR2,
  --用户状态，含义见说明；
  v_serviceid		OUT	VARCHAR2,
  --用户输入业务的业务代码，在运营商理解和计费代码是同一含义；
  v_servicetype		OUT	VARCHAR2,
  --用户输入内容业务代码，也是游戏代码，例如AQD；也是润迅内部的业务代码；
  v_servicetype_desc	OUT	VARCHAR2,
  --用户输入内容业务代码也是游戏代码含义，例如AQD表示“心动百分百游戏”；
  v_feetype		OUT	VARCHAR2,
  --用户业务的费用类型，即用户业务是如何计费的，01为免费；02为按条计费；03为包月计费；
  v_feecode		OUT	VARCHAR2,
  --用户的业务费用单位，例如系统记录为500，即5元，返回内容为5元；
  v_feecode_desc	OUT	VARCHAR2,
  --用户的业务费用，例如系统记录为500，即500；
  v_respcode		OUT	VARCHAR2
  --存储过程返回代码，“0”表示成功，非“0”见程序说明；
 )
 IS
    ls_gsmno		varchar2(15);
    ls_destno		varchar2(10);
    ls_actioncode	varchar2(20);
    ls_service_descript varchar2(50);
    ls_cust_status	varchar2(2);
    ls_servicetype	varchar2(20);
    ls_service_id	varchar2(20);--用户服务移动运营商业务代码，即计费代码
    ls_ser_type		varchar2(20);
    ls_feetype		varchar2(2);
    ls_fee_flag		varchar2(2);
    ln_num 		number;
    ln_delivery		number;
    ls_respcode		varchar2(2);
    ls_debittype	varchar2(2);
    ls_feevalue		varchar2(20);
    ls_m_servicetype_flag	varchar2(2);
    ls_status_temp varchar2(2);
 BEGIN
    ls_gsmno := v_gsmno;--用户输入手机号码
    ls_destno:= v_destno;--用户手机短信号码
    ls_actioncode :=Upper(v_actcode);--用户操作码
    
    if ls_actioncode = '520' then
       ls_actioncode := 'AQD';
    END IF;
        
    --判断用户输入的内容是否新用户注册
    begin --业务条件判断,目前业务的需求是广东联通的8018，联通总部的9518号码；游戏为心动、帝国、豆王、倩女；
    	if	( NOT (ls_destno in ( '8018','9581','09580','09580606','9580','9580606')) ) or
    		( NOT (ls_actioncode in ( 'AI','DW','DG','QN','AQD','TZD','TZE','BYB' )) )
    		then
    		v_user_status := '-1';
        v_respcode :='-1';
        v_serviceid := ls_actioncode;
        v_servicetype := '0';
        v_servicetype_desc := '';
        v_feetype := '0';
        v_feecode := '0';
        v_feecode_desc := '0';
        return;
    	end if;
      
      --IF ls_destno like '09580%' and ls_actioncode in ('AI','AQD','QN','BYB')
      --THEN
      -- v_user_status := '1';
      --  v_respcode :='-100';
      --  v_serviceid := ls_actioncode;
      --  v_servicetype := '0';
      --  v_servicetype_desc := '';
      --  v_feetype := '0';
      --  v_feecode := '0';
      --  v_feecode_desc := '0';
      --  return;
    	--end if;
      --单/多计费端口情况查询用户输入的内容是否为业务，多业务端口计费必须有数据存在
    	select	service_type,ser_type,fee_flag,descript
    	into ls_servicetype,ls_ser_type,ls_fee_flag,ls_service_descript
      From g_service where service_type = ls_actioncode or alias = ls_actioncode;
      exception when NO_DATA_FOUND then
     	--用户输入内容非法，用户输入内容为由其他程序处理
        v_user_status := '-1';
        v_respcode := '0';
       	v_serviceid := ls_actioncode;
       	v_servicetype := '0';
       	v_servicetype_desc := '';
       	v_feetype := '0';
       	v_feecode := '0';
       	v_feecode_desc := '0';
       	return;
    end;
    --select service_type,ser_type,fee_flag
    --into ls_servicetype,ls_ser_type,ls_fee_flag
    --From g_service where service_type = ls_actioncode or alias = ls_actioncode;
    --用户操作码存在，检查用户是否注册--用户没有注册，可以给用户发费用信息
    begin
    	SELECT "M_ACTION_LOG"."SERVICE_ID"
    	INTO ls_service_id
    	FROM "M_ACTION_LOG"
    	WHERE  "M_ACTION_LOG"."SERVICE_TYPE" =  ls_servicetype
    	AND "M_ACTION_LOG"."GSM_NO" =  ls_gsmno
    	AND ( "M_ACTION_LOG"."PORT_ID" = ls_destno or "M_ACTION_LOG"."PORT_ID" like 'ls_destno%' )
    	AND "M_ACTION_LOG"."STATUS" = 'A';

	--系统中记录有该用户的注册信息，但不需要给该用户系统返回费用信息；系统返回默认信息；
	    v_user_status := '0';
      v_respcode := '1';
      --v_respcode表示不需要给用户费用信息
      v_serviceid := ls_actioncode;
      v_servicetype := '0';
      v_servicetype_desc := '';
      v_feetype := '0';
      v_feecode := '0';
      v_feecode_desc := '0';
      return;
	exception when NO_DATA_FOUND then
     	--用户没有在该端口注册该游戏（PORT_ID,例如09580，8018，仅仅是端口号，长号与短号均支持）
     		v_user_status :='1';
     		v_respcode :='0';
     		--状态为返回成功，需要给用户返回费用信息
    if	( ls_destno in ( '09580','09580606','9580','9580606' ) )  
      AND  ( ls_actioncode in ( 'AI','AQD') )
    		then
    		v_user_status := '1';
        BEGIN
             v_respcode :='-200';
             SELECT STATUS into ls_status_temp FROM CHINAGAME WHERE GSM_NO = ls_gsmno;
        exception when NO_DATA_FOUND then
             v_respcode :='-100';
        end;
        v_serviceid := ls_actioncode;
        v_servicetype := '0';
        v_servicetype_desc := '';
       	v_feetype := '0';
       	v_feecode := '0';
        v_feecode_desc := '0';
       	return;
    elsif
        ( ls_destno in ( '09580','09580606','9580','9580606' ) ) then
          v_user_status := '1';
          v_respcode :='-200';
          v_serviceid := ls_actioncode;
          v_servicetype := '0';
          v_servicetype_desc := '';
       	  v_feetype := '0';
       	  v_feecode := '0';
          v_feecode_desc := '0';
          return; 
    end if;
    end;
    if ls_fee_flag = 'S' then
        --单计费代码业务费用信息
        begin
        	SELECT	"G_SERVICE"."DESCRIPT",
         		"G_SERVICE"."SER_TYPE" --业务计费代码，即移动运营商的业务代码；
        	INTO	ls_service_descript,
             		ls_service_id
    		FROM "G_SERVICE"
   		WHERE "G_SERVICE"."FEE_FLAG" = 'S' AND
   		(service_type = ls_actioncode or alias = ls_actioncode);
   		v_serviceid := 	ls_service_id;--用户输入业务的业务代码，在运营商理解和计费代码是同一含义；
  		v_servicetype := ls_servicetype;--用户输入内容业务代码，也是游戏代码，例如AQD；也是润迅内部的业务代码；
  		v_servicetype_desc := ls_service_descript;
  		--用户输入业务内容说明
  		select	debit_type,
  			to_char(fee),
  			flag
  		into	ls_debittype,
  			ls_feevalue,
  			ls_m_servicetype_flag
  		from	m_servicetype
          	where	service_id = ls_service_id;
          	if	ls_m_servicetype_flag='Y' then  --需要按端口费率不同
            		Select	debit_type,
            			to_char(fee)
            		into	ls_debittype,
            			ls_feevalue
            		From	m_servicetype_det
            		Where	service_id = ls_service_id
            		and	port_id = ls_destno;
          	end if;
          	if	ls_debittype='D' then  --包月
             		ls_feetype	:='03';
          	elsif	ls_debittype='F' then --免费
             		ls_feetype :='01';
          	else
             		ls_feetype :='02';
             		--按条计费
          	end if;
  		v_feetype := ls_feetype;
  		--用户业务的费用类型，即用户业务是如何计费的，01为免费；02为按条计费；03为包月计费；
  		v_feecode := ls_feevalue/100||'元,';
  		--用户的业务费用单位，例如系统记录为500，即5元，返回内容为5元；
  		v_feecode_desc := ls_feevalue;
  		v_respcode := '0';
  		--存储过程返回代码，“0”表示成功，非“0”见程序说明；
        	return;
        	exception when NO_DATA_FOUND then
     		--该业务单计费代码，费用信息系统记录错误
     		v_user_status :='1';
        	v_respcode :='-1';
                v_serviceid := ls_actioncode;
        	v_servicetype := '0';
        	v_servicetype_desc := '';
        	v_feetype := '0';
        	v_feecode := '0';
        	v_feecode_desc := '0';
                return;
    end;
    elsif ls_fee_flag = 'M' then
    	--多计费代码业务费用信息
    	begin
    		SELECT "G_SERVICE_MULT"."SERVICE_ID"
    		INTO  ls_service_id
    		FROM "G_SERVICE_MULT"
    		WHERE "G_SERVICE_MULT"."SERVICE_TYPE" = ls_servicetype
    	      	AND "G_SERVICE_MULT"."PORT_ID" =  ls_destno;
    	      	--上面为多计费类型代码的计算用户业务的业务代码，即移动运营的业务代码
    	      	select	debit_type,
  			to_char(fee),
  			flag
  		into	ls_debittype,
  			ls_feevalue,
  			ls_m_servicetype_flag
  		from	m_servicetype
          	where	service_id=ls_service_id;
          	if	ls_m_servicetype_flag='Y' then  --需要按端口费率不同
            		Select	debit_type,
            			to_char(fee)
            		into	ls_debittype,
            			ls_feevalue
            		From	m_servicetype_det
            		Where	service_id = ls_service_id
            		and	port_id = ls_destno;
          	end if;
          	if	ls_debittype='D' then  --包月
             		ls_feetype	:='03';
          	elsif	ls_debittype='F' then --免费
             		ls_feetype :='01';
          	else
             		ls_feetype :='02';
             		--按条计费
          	end if;
  		v_servicetype := ls_servicetype;
  		--用户输入内容业务代码，也是游戏代码，例如AQD；也是润迅内部的业务代码；
  		v_servicetype_desc := ls_service_descript;
  		--用户输入业务内容说明
  		v_serviceid := 	ls_service_id;
  		--用户输入业务的业务代码，在运营商理解和计费代码是同一含义；
  		v_feetype := ls_feetype;
  		--用户业务的费用类型，即用户业务是如何计费的，01为免费；02为按条计费；03为包月计费；
  		v_feecode := ls_feevalue/100||'元,';
  		--用户的业务费用单位，例如系统记录为500，即5元，返回内容为5元；
  		v_feecode_desc := ls_feevalue;
  		v_respcode := '0';
  		--存储过程返回代码，“0”表示成功，非“0”见程序说明；
        	return;
    	exception when NO_DATA_FOUND then
     	--该业务多计费代码，费用信息系统记录错误
     		v_user_status :='1';
        	v_respcode :='-1';
                v_serviceid := ls_actioncode;
        	v_servicetype := '0';
        	v_servicetype_desc := '';

        	v_feetype := '0';
        	v_feecode := '0';
        	v_feecode_desc := '0';
                return;
    end;
    end if;
 EXCEPTION WHEN OTHERS THEN
        v_user_status := '-1';
        v_respcode :='-1';
        v_serviceid := ls_actioncode;
        v_servicetype := '0';
        v_servicetype_desc := '';
        v_feetype := '0';
        v_feecode := '0';
        v_feecode_desc := '0';
        return;
 END;
/
