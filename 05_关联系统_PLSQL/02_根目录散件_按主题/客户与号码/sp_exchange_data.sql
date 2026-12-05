-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_input_data
(v_stnid       in varchar,
 v_pageno1     in number,
 v_pageno2     in number
 )
 IS 
   ls_custid     varchar2(12);
   ls_userid     varchar2(20);
   ls_stnid      varchar2(5);
   ln_pageno     number(10);
   ls_pass       varchar2(40);
   ls_status     varchar2(10);
   ls_name       varchar2(60);
   ls_sex        varchar2(10);
   ls_birth      varchar2(20);
   ls_career     varchar2(80);
   ls_title      varchar2(40);
   ls_addr       varchar2(90);
   ls_zip        varchar2(10);
   ls_tele       varchar2(20);
   ls_fax        varchar2(20);
   ls_reppass    varchar2(10);
   ls_temp       varchar2(30);
   ls_seq        varchar2(12);
   ln_code       number(5);
   ls_desc       varchar2(100);
   ls_errtext    varchar2(100);
   
   CURSOR C_CUST IS
     SELECT p.cust_id,page_no,d.status,repl_pass From pag_ser p,pag_ser_det d,
     pager pg,pager_model m
     WHERE d.stn_id=v_stnid and d.page_no>=v_pageno1
           and d.page_no<=v_pageno2 and 
        p.cust_id=d.cust_id and p.serial_no=pg.serial_no
        and pg.model_code=m.model_code and m.pager_class='C';
        
        
 BEGIN
     Open c_cust;
     loop
     Fetch c_cust into ls_custid,ln_pageno,ls_status,ls_reppass;
     EXIT WHEN C_CUST%NOTFOUND;
        Select name,sex,to_char(birthday,'yyyy.mm.dd'),career,
               title,address,zipcode,tele,fax
        Into ls_name,ls_sex,ls_birth,ls_career,ls_title,ls_addr,
               ls_zip,ls_tele,ls_fax
        From cust
        Where cust_id=ls_custid;
        select tmp_input_data_seq.NEXTVAL into ls_seq FROM DUAL;
        sp_stnid(v_stnid,ln_pageno,ls_userid,ls_temp,ls_temp,ls_temp,ln_code,ls_desc);
        
        INSERT INTO USERS values(ls_seq,ls_userid,ls_reppass,null,
            ls_status,substrb(ls_name,1,20),ls_sex,ls_birth,ls_career,ls_title,null,
            substrb(ls_addr,1,40),ls_zip,ls_tele,ls_fax,null,null,30);
        if sqlcode=0 then
           commit;
        else
           insert into tmp_cust values(ls_custid,v_stnid,ln_pageno,ls_status,ls_reppass);
           commit;
        end if;                                                  
     end loop;
     close c_cust;
 END;
/
 