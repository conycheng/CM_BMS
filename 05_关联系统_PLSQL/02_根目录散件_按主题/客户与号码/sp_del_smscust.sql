-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_del_smscust

(
  as_gsm_no    in  varchar2,
  as_code      out number,
  as_text      out varchar2
)IS


sd_open_date    sms_cust.open_date%type;
ls_com_id       sms_cust.com_id%type;
ld_open_date    date;
ld_sysdate      date;
ld_startdate_1  date;
ld_startdate_2  date;
ln_days         number;
ln_count        number;
ld_feemonth     date;
ls_pagerid   varchar2(11);
ls_temp     varchar2(1);
c_msg    varchar2(100);

BEGIN

   BEGIN
	   SELECT open_date,com_id
      INTO sd_open_date,ls_com_id
      FROM sms_cust
      WHERE gsm_no = as_gsm_no;
   EXCEPTION
      WHEN OTHERS THEN
         as_code := -100;
         as_text := 'select sms_cust error';
   END;
  
   /* kevin++ 2000/09/15 call cust when delete sms */
      c_msg :='全球通秘书服务月租费已下调至10元/月，国内接收短信息免费，呼叫转移至1258的移动通话费为0.10元/分钟。';
      ls_temp :=substr(as_gsm_no,4,1);
      if length(as_gsm_no) = 11 then
    		if ls_temp <> '0'	then
      		ls_pagerid := substr(as_gsm_no, 2, 3)||substr(as_gsm_no, 5, 7);
    		else
      		ls_pagerid := substr(as_gsm_no, 1, 3)||substr(as_gsm_no, 5, 7);
    		end if;
      else
         	ls_pagerid := as_gsm_no;
      end if;
      --ls_pagerid := substr(as_gsm_no, 1, 3)||substr(as_gsm_no, 5, 7);
       	post_tran('C','L',ls_pagerid, 'NOWAIT', c_msg, ' ', as_text, as_code);

   --end

   SELECT (ADD_MONTHS(TRUNC(SYSDATE,'MON'),-1) + 10),
          trunc(sysdate,'MON') + 10,
          trunc(sysdate,'MON') + 20,
          sysdate
   INTO  ld_startdate_1,
         ld_startdate_2,
         ld_feemonth,
         ld_sysdate
   FROM dual;
   if ld_sysdate < ld_feemonth then
      if sd_open_date < ld_startdate_1 then
         ld_open_date := ld_startdate_1;
      else
         ld_open_date := sd_open_date;
      end if;
   else
      if sd_open_date < ld_startdate_2 then
         ld_open_date := ld_startdate_2;
      else
        ld_open_date := sd_open_date;
      end if;
   end if;

   SELECT trunc(ld_sysdate,'DD') - trunc(ld_open_date,'DD') + 1
   INTO   ln_days
   FROM   dual;

   SELECT count(*)
   INTO   ln_count
   FROM sms_cust_cancel
   WHERE gsm_no = as_gsm_no;
   if ln_count > 0 then
      BEGIN
         UPDATE sms_cust_cancel
         SET start_date = ld_open_date,
             end_date = sysdate,
             sms_days = sms_days + ln_days,
             com_id = ls_com_id
         WHERE gsm_no = as_gsm_no;
      EXCEPTION
         when others then
            as_code := -2;
            as_text := 'Update Failure';
            return;
      END;
   elsif ln_count = 0 then
      BEGIN
         INSERT INTO sms_cust_cancel(gsm_no,start_date,end_date,sms_days,com_id)
         VALUES(as_gsm_no,ld_open_date,sysdate,ln_days,ls_com_id);
      EXCEPTION
         when others then
            as_code := -1;
            as_text := 'Insert Failure';
            return;
      END;
   end if;

   as_code := 0;
   as_text := 'OK';
END;
