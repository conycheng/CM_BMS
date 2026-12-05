-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--GSM应退保证金
--create by kevin 98.11.04
--last modify 11.5 if guarant_amount=0 then guarant_amount=3000
--98.11.30 modify guarant_amount's rate=ld_r_fee - ld_c_fee ..

CREATE OR REPLACE PROCEDURE sp_calu_guarant
(v_gsm_no        IN  VARCHAR2,
 v_rate          IN  VARCHAR2,
 v_b_date        IN  VARCHAR2,
 v_r_fee         OUT NUMBER,
 v_c_fee         OUT NUMBER,
 v_code          OUT NUMBER,
 v_desc          OUT VARCHAR2)
IS 
  ls_location_type    VARCHAR2(1);
  ls_idd              VARCHAR2(1);
  ld_rate             NUMBER;
  ld_r_fee            NUMBER(6,2);
  ld_c_fee            NUMBER(6,2);
  ld_fee              NUMBER(6,2);
  ld_y_fee            NUMBER;
  ln_day              NUMBER(6);
  ls_desc             VARCHAR2(100);
BEGIN
  ld_rate :=to_number(v_rate);
  ls_desc :='select location_type,idd from gsm_cust fail!';
  Select location_type,idd,NVL(guarant_amount,0)
   Into ls_location_type,ls_idd,ld_r_fee
  From gsm_cust Where gsm_no=v_gsm_no;   --应该返回的

  if ld_r_fee=0 then
     ld_r_fee :=3000;
  end if;

  ls_desc :='select to_number(parm_val) Into ld_c_fee From sys_parm fail!';
  Select to_number(parm_val) Into ld_c_fee From sys_parm
   where parm_seg='GSM_GUARANT' and parm_name=ls_idd;
  IF ld_r_fee<=ld_c_fee Then
     v_code :=1;
     v_desc :='该客户保证金为：'||to_char(ld_r_fee);
     Return;
  End if;
  ld_y_fee :=ld_r_fee - ld_c_fee;   --98.11.30
  ln_day :=ROUND(sysdate - to_date(v_b_date,'yyyy.mm.dd'));
  ld_fee :=ld_y_fee+(ld_y_fee*ld_rate/360 *ln_day);

  v_r_fee :=ld_fee;
  v_c_fee :=ld_c_fee;    --应该交的
  v_code :=0;
  v_desc :='OK';
EXCEPTION WHEN OTHERS THEN
  v_code :=1;
  v_desc :=ls_desc||SQLERRM;
END;
/