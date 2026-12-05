-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace trigger tr_dg_password
   after insert on mlogic_dg_mobilepwd
   for each row
     
declare
  ls_gsm_no  varchar2(21);
  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);
  ls_out_content varchar2(140);

  ls_dst_no varchar2(21);

  ls_smscenterid varchar2(21);
 
begin
    if substr(:new.mobile,1,3) in ('130','131','132','133') then
      ls_dst_no := '80183';
      ls_smscenterid := '8018';
    else
      ls_dst_no := '095803';
      ls_smscenterid := '09580';      
    end if;
    
   ls_gsm_no := :new.mobile;  
    
      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费

/*        ls_fee_type := '02';
        ln_fee_code := 100;
        ls_servicetype := 'SHSAS';
        ls_fee_user_type := '0';--对目的终端MSISDN计费*/
      

      ls_out_content := '你的点歌密码为'||:new.passwd;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

end;   
/
show errors;
  