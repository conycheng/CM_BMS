-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_szhtautocar_broadcast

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
  
  m_cust   mlogic_szhtautocar%rowtype;
  ls_smscenterid varchar2(21);
  
  cursor c_msg is select * from mlogic_szhtautocar_0701;

  m_msg c_msg%rowtype;
     
begin
  open c_msg;
  loop
    fetch c_msg into m_msg;
    exit when c_msg%notfound;
    ls_gsm_no := m_msg.gsm_no;
    if (substr(ls_gsm_no,1,3) in ('130','131','132','133')) then
      ls_dst_no := '801868';
      ls_smscenterid := '8018';    
    else
      ls_dst_no := '0958068';
      ls_smscenterid := '09580';    
    end if;    

    if (m_msg.car_type like('8%') or m_msg.car_type like '%赛欧%') then
      ls_out_content := '感谢您参与“经济型轿车猜猜猜”，回答正确。请7月4日15~16点到罗湖宝安北路华南汽车交易中心红彤汽车展厅抽取现金大奖。电话25920000';      
    else
      ls_out_content := '感谢您参与6月24日晚报“经济型轿车猜猜猜”活动，正确答案为8赛欧。';   
    end if;          
      ls_fee_type := '02';
      ln_fee_code := 10;
      ls_servicetype := 'ZXDX';
    
      ls_fee_user_type := '0';--对目的终端MSISDN计费

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
 
  end loop;
  commit;
  close c_msg;
  
end ;
/
show errors;

