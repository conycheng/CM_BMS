-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_ay_tt_win

is
  ls_gsm_no        	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_out_content	  varchar2(140);

  ls_dst_no      	varchar2(21);

  ls_temp      varchar2(140);
  ls_temp_str	      varchar2(140);

  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);

  ls_resp_code varchar2(200);

  ls_smscenterid varchar2(21);

  m_ay   mlogic_ay_tt%rowtype;

  ln_id number(5);
  ln_temp number(5);
  cursor c_ay is select * from mlogic_ay_tt where flag = 'Y' 
    and tran_date >= trunc(sysdate-1) and tran_date < trunc(sysdate);
  exception1 exception;

begin

  if (substr(ls_gsm_no,1,3) in ('130','131','132','133')) then 
    ls_smscenterid := '8018';
    ls_dst_no := '80181';
  else 
    ls_smscenterid := '09580';
    ls_dst_no := '095801';
  end if;
  
  delete from mlogic_ay_temp;
  ln_id := 1;
  open c_ay;
  loop
    fetch c_ay into m_ay;
    exit when c_ay%notfound;
    insert into mlogic_ay_temp values(ln_id,m_ay.gsm_no);      
    ln_id := ln_id + 1;
  end loop;
  commit;
  close c_ay;
  ln_temp := trunc(dbms_random.value(1,ln_id));
  select gsm_no into ls_gsm_no from mlogic_ay_temp where id=ln_temp;
  insert into mlogic_ay_tt_win values(trunc(sysdate),ls_gsm_no);
--  commit;
  
--  select gsm_no into ls_gsm_no from mlogic_ay_tt_win where trunc(tran_date) =trunc(sysdate);

    ls_out_content := '恭喜您被抽中'||to_char(sysdate-1,'mm')||'月'||to_char(sysdate-1,'dd')||'日新快报奥运知识问答的幸运用户！您可以得到有新快报送出的神秘精美礼品一份哦！再接再厉哟！详情询95803322';

    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费

/*  ls_fee_type := '02';
  ln_fee_code := 50;
  ls_servicetype := 'YXZB';
  ls_fee_user_type := '0';--对目的终端MSISDN计费*/


    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
  
end ;
/
