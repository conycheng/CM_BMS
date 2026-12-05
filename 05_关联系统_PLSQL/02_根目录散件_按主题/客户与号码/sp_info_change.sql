-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/************************************************************
CREATE BY WINDY 2000/09/11
输入参数：台号、传呼号、(汇讯CP866)信息商、(快译通)操作、操作人
快译通: OS -- 开台并修改服务；S -- 修改服务; C -- 关机; O -- 开机。
*************************************************************/
create or replace procedure sp_info_change(
	as_stnid	IN	VARCHAR2,
	as_pageno	IN	VARCHAR2,
	as_sertype	IN	VARCHAR2,
	as_actcode	IN	VARCHAR2,
	as_opr		IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
v_service	varchar2(30);
s_custid	varchar2(12);
s_freq		varchar2(5);
s_capcode	varchar2(9);
s_modelcode	varchar2(15);
s_content	varchar2(600);
s_cap1		varchar2(9);
s_cap2		varchar2(9);
s_pn2		varchar2(7);
s_pn3		varchar2(7);
s_sn		varchar2(7);
l_sn		Number;
l_temp		Number;
s_temp		varchar2(7);
ls_temp		varchar2(7);
l_capcode	Number;
i		number;
l_init		number;
s_actcode	VARCHAR2(4);
v_sertype	varchar2(4);
v_channel	VARCHAR2(4);
v_loc		NUMBER;
s_type		varchar2(3);
d_currdate	date;
d_duedate	date;
d_maxdate	date;
s_stnid		varchar2(4);
v_pageno	number;

/*CURSOR c_channel(c_custid varchar2) IS
  SELECT a.ser_type,c.channel 
  FROM infor_ser_det a,infor_id_desc c
  WHERE a.infor_id=c.infor_id AND
        a.cust_id=c_custid
  ORDER BY c.channel;
*/
CURSOR c_channel(c_custid varchar2) IS
  SELECT a.ser_type,b.sertype_pos FROM infor_ser a,ser_type_desc b
  WHERE a.ser_type=b.ser_type AND a.cust_id=c_custid AND b.encrypt='Y'
  ORDER BY b.sertype_pos;
CURSOR c_page IS
  SELECT stn_id,page_no FROM paging_no;

BEGIN
  select sysdate INTO d_currdate FROM DUAL;

  SELECT cust_id INTO s_custid FROM pag_ser_det
    WHERE stn_id=as_stnid AND page_no=as_pageno;
  SELECT a.freq1,a.capcode1,a.model_code INTO s_freq,s_capcode,s_modelcode
    FROM pager a,pag_ser b WHERE a.serial_no=b.serial_no AND b.cust_id=s_custid;
  SELECT model_type INTO s_type FROM model_restrict WHERE model_code=s_modelcode;

  If s_type='HX' THEN			--CP866
    If as_actcode = 'O' or as_actcode='OS' Then		--开机
      SELECT capcode1,capcode2 INTO s_cap1,s_cap2 FROM sertype_capcode
	WHERE ser_type=as_sertype;
    ElsIf as_actcode ='C' Then		--关机
      SELECT capcode1,capcode2 INTO s_cap1,s_cap2 FROM sertype_capcode
	WHERE ser_type='SPACE';
    Else
       ai_respcode := -1;
       as_resptext := '参数错误，无法识别的操作';
       return;
    End If;
     -- get PN2 code
     s_pn2 := '';
     l_capcode := mod(to_number(s_capcode),8);
     FOR i IN to_number(s_cap1)..to_number(s_cap2) LOOP
	if mod(i,8) = l_capcode Then
	   s_pn2 := to_char(i);
	end if;
     END LOOP;
     IF s_pn2 = '' THEN
        ai_respcode := -1;
        as_resptext := '没有可用的PN2码,不能为该客户空中改码';
        return;
     END IF;
     -- get PN3 code
     IF substr(s_capcode,1,2)<>'03' Then
        ai_respcode := -1;
        as_resptext := '该地址码不能改码';
        return;
     END IF;
     l_init := 370016;
     s_pn3 := to_char(l_init + to_number(substr(s_capcode,3,1))*8);
     -- get SN
     s_sn := '';
     l_sn := to_number(s_capcode) - 300000 + 1;
     LOOP
       l_temp := mod(l_sn,16);
       s_temp := to_char(l_temp);
       SELECT DECODE(s_temp,'10','A','11','B','12','C','13','D','14','E','15','F',s_temp)
       INTO ls_temp FROM dual;
       s_sn := ls_temp || s_sn;
       exit when l_temp=0;
     End LOOP;
       
     s_content := LPAD(s_pn3,7,'0') || 'A' || '4' || 
     		  LPAD(s_sn,6,'0') || LPAD(s_pn2,7,'0');
     sp_post_page_capcode(s_freq,s_capcode,s_content,'C','BMS',ai_respcode,as_resptext);
     If ai_respcode is null or ai_respcode='' Then
       ai_respcode := 0;
     end if;
  ELSIF s_type = 'KYT' THEN
    v_service := 'NNNNNNNNNNNNNNNNNNNNNNNNNNNN';
    SELECT MAX(due_date) INTO d_maxdate FROM infor_ser
    WHERE cust_id=s_custid;
    If d_maxdate='' or (d_maxdate is null) Then
       ai_respcode := -100;
       as_resptext := '操作错误！请先定制再开通';
       return;
    End If;
    OPEN c_channel(s_custid);
    LOOP 
      FETCH c_channel INTO v_sertype,v_channel;
      EXIT WHEN c_channel%NOTFOUND;
      v_loc := to_number(v_channel);
      IF v_loc>1 and v_loc<28 Then
        v_service := substr(v_service,1,v_loc-1)||'Y'||substr(v_service,v_loc+1);
      ELSIF v_loc=28 THEN
        v_service := substr(v_service,1,27)||'Y';
      Elsif v_loc=1 THEN
        v_service := 'Y'||substr(v_service,2);
      End IF;
    END LOOP;
    CLOSE c_channel;
    s_content := '';
    IF as_actcode='OS' Then
        If v_service='' Then
     	  ai_respcode := -1;
     	  as_resptext := '参数错误，无法修改服务';
     	  return;
        End if;
        s_content := s_capcode||'1'||substr(s_capcode,2)||
        	     to_char(d_maxdate,'DDMMYY');
    
        s_content := s_content||'NYYYYYYYNNNNNNNN'||'YYYYYYYYYYYYYYYYY'||SubStr(v_service,18);
     	s_actcode := as_actcode;
    ElsIF as_actcode='O' Then
        s_content := s_capcode||'1'||substr(s_capcode,2)||
        	     to_char(d_maxdate,'DDMMYY');
      	s_actcode := as_actcode;
    ElsIf as_actcode='S' Then
    	s_content := s_capcode||'1'||substr(s_capcode,2)||
    		     to_char(d_maxdate,'DDMMYY');
    	s_content := s_content||'NYYYYYYYNNNNNNNN'||'YYYYYYYYYYYYYYYYY'||SubStr(v_service,18);
    	s_actcode := as_actcode;
    ElsIF as_actcode='C' Then
        s_content := s_capcode||'1'||substr(s_capcode,2)||
        	     to_char(d_currdate-1,'DDMMYY');
        s_actcode := 'O';
    End if;
    INSERT INTO infor_postdata(actcode,trantime,operator,content,dueflag,com_id)
     VALUES (s_actcode,sysdate,as_opr,s_content,'N','SZ');
    commit;
    ai_respcode := 0;
    as_resptext := 'OK';
  ElsIf s_type='968' Then
    If as_actcode='O' or as_actcode='OS' Then
      sp_stock(as_stnid,as_pageno,'2',ai_respcode,as_resptext);
    ElsIf as_actcode='C' Then
      sp_stock(as_stnid,as_pageno,'3',ai_respcode,as_resptext);
    Else
      ai_respcode := -1;
      as_resptext := '参数错误，无法识别的操作';
      return;
    End If;
    ai_respcode := 0;
    as_resptext := 'OK';
  ElsIf s_type='BD' or s_type='ZN' Then
    s_content := '开发部：'||as_stnid||' --- '||as_pageno;
    If as_actcode='O' or as_actcode='OS' Then
      s_content := s_content||' 开台';
    Elsif as_actcode='C' Then
      s_content := s_content||' 停机';
    End If;
    OPEN c_page;
    LOOP 
      FETCH c_page INTO s_stnid,v_pageno;
      EXIT WHEN c_page%NOTFOUND;
      sp_post_page(s_stnid,to_char(v_pageno), s_content, 'N', 'N', 'A','BMS',
      		   ai_respcode,as_resptext);
    End Loop;
    close c_page;
  End IF;
Exception
  WHEN others THEN
    ai_respcode := SQLCODE;
    as_resptext := SQLERRM;
END;
/