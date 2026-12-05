-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    Created by: Pony  96.12.31
* 98.04.06 copied by Jonson 
* Edit by Lauhwa 
***********************************************/

CREATE OR REPLACE PROCEDURE bat_call(
      this_stnid   in varchar2,
      this_pagerno in varchar2  ) IS

ls_stnid   VARCHAR2(4);
ls_pageno  VARCHAR2(7);
ls_rowid   varchar2(20);

ls_class   varchar2(1);
ls_duedate varchar2(20);
call_string varchar2(40);

ls_result  varchar2(1);

ls_sec_ser_type varchar2(2);
ls_language     VARCHAR2(8);

ls_debug   VARCHAR2(150);
ls_temp    VARCHAR2(150);

ln_curr	   NUMBER(6);
ln_success NUMBER(6);
ln_fail    NUMBER(6);
ln_begin_page_no NUMBER(6);

ln_respcode NUMBER(4);
ls_resptext VARCHAR2(20);

  as_pagerid     varchar2(10);
  as_reg_pag_sys varchar2(4);
  as_post_sysid  varchar2(2);
  as_stn_type    varchar2(4);
  ai_respcode    number(4);
  as_resptext    varchar2(200);

post_string varchar2(600);
ret_content  varchar2(600);
ret_respcode varchar2(2);


cursor c2 (this_id varchar2, this_no number) is
   select pager_class from pager_model
     where model_code = (select model_code from pager where serial_no =
       (select serial_no from pag_ser where cust_id =
       (select cust_id from pag_ser_det
          where stn_id = this_id and page_no = this_no)));

cursor c3 (this_id varchar2, this_no number) is
   select to_char(due_date, 'yyyymmdd') from gen_ser 
       where cust_id =
       (select cust_id from pag_ser_det
          where stn_id = this_id and page_no = this_no);

begin
   sp_stnid(this_stnid,this_pagerno,as_pagerid,as_reg_pag_sys,
              as_post_sysid,as_stn_type,ai_respcode,as_resptext);

   open c3(this_stnid, to_number(this_pagerno));
   fetch c3 into ls_duedate;
   close c3;

   open c2(this_stnid, to_number(this_pagerno));
   fetch c2 into ls_class;
   if c2%found then
      if ls_class = 'C' then
         ls_duedate := substr(ls_duedate,1,4)||'年'||
                       substr(ls_duedate,5,2)||'月'||
                       substr(ls_duedate,7,2)||'日';
         call_string := '您的台费有效期为 '||ls_duedate;
      else
         call_string := '3388 '||ls_duedate; 
      end if;

      sp_post_page(this_stnid,this_pagerno,call_string,'N','N','A',
                   'NOWAIT',ai_respcode,as_resptext);

   end if;
   close c2;

   insert into bat_call_log (calldate,stnid,pageno)
      values (sysdate,this_stnid,this_pagerno);
   commit;

exception
   when others then
     ln_respcode := SQLCODE;
     ls_resptext := SQLERRM;
end;
/
show error;

