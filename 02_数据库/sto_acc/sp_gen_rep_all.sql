-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GEN_REPORT_ALL
*    Created by:	Johnmen 2000.08.17
*    Last Updated:	Johnmen 2000.08.17
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gen_report_all(
        ai_respcode OUT NUMBER,
        as_resptext OUT VARCHAR2
) IS

ls_debug    VARCHAR2(100);
ls_b_date   VARCHAR2(10);
ls_e_date   VARCHAR2(10);
ls_site     VARCHAR2(3);
v_respcode  NUMBER;
v_resptext  VARCHAR2(100);
ln_qty              NUMBER;
ln_amount           NUMBER(12,2);
ls_tran_type        VARCHAR2(2);
ls_fee_type         VARCHAR2(15);
ld_date             DATE;
ls_sale_way         VARCHAR2(2);
ls_code_type        VARCHAR2(1);


Cursor c_report_site is
   Select tran_site 
   from tran_site
   where site_name like '连锁%'
   order by tran_site;

Cursor c_report_company is
    Select report_date,code,code_type,sale_way,sum(qty),sum(amount)
    from report_date
    where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
          report_date < to_date(ls_e_date,'yyyy.mm.dd')
    group by report_date,code,code_type,sale_way
    order by report_date,code,code_type,sale_way;

Cursor c_d_open_gmcc is
    Select trunc(open_date),count(*),sum(all_amount)
    from gsm_agent_cust
    where open_date >= to_date(ls_b_date,'yyyy.mm.dd') and
          open_date < to_date(ls_e_date,'yyyy.mm.dd') and
          (open_site not in (select tran_site from tran_site where site_name like '连锁%'))
    group by trunc(open_date);
       
BEGIN
   select to_char((sysdate - 1),'yyyy.mm.dd') into ls_b_date from dual;
   select to_char(sysdate ,'yyyy.mm.dd') into ls_e_date from dual;
   
   ls_debug := 'Open c_report_site Fales!';
   open c_report_site;
   loop
      ls_debug := 'Fetch c_report_site False!';
      Fetch c_report_site into ls_site;
      EXIT WHEN c_report_site%NOTFOUND;
      sp_gen_report(ls_b_date,ls_e_date,ls_site,v_respcode,v_resptext);
   end loop;
   close c_report_site;
   
   --其它营业点的代销中移通数据作为批发处理
   ls_debug := 'Open c_d_open_gmcc False!';
   open c_d_open_gmcc;
   loop
      ln_qty := 0;
      ln_amount := 0;
      ls_debug := 'Fetch c_d_open_gmcc False!';
      FETCH c_d_open_gmcc into ld_date,ln_qty,ln_amount;
      EXIT WHEN c_d_open_gmcc%NOTFOUND;
  
      if ln_qty > 0 then
         ls_fee_type := 'D_OPEN_G';
   
         Insert into report_date values
         (ld_date,ls_fee_type,'D',ln_qty,ln_amount,'50','ELS');
         commit;
      end if;
   end loop;
   close c_d_open_gmcc;

   delete from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         company = 'GZ';
   commit;

   --插入report_date_company表
   ls_debug := 'Open c_report_company False!';
   open c_report_company;
   loop
      ls_fee_type := '';
      ls_code_type := '';
      ls_tran_type := '';
      ln_qty := 0;
      ln_amount := 0;
      
      ls_debug := 'Fetch c_report_company False!';
      FETCH c_report_company into ld_date,ls_fee_type,ls_code_type,ls_tran_type,ln_qty,ln_amount;
      EXIT WHEN c_report_company%NOTFOUND;      
      
      if ls_fee_type != '' or ls_fee_type is not null then
         insert into report_date_company values
         (ld_date,ls_fee_type,ls_code_type,ln_qty,ln_amount,ls_tran_type,'GZ');
         commit;
      end if;
   end loop; 
   close c_report_company;
   
   delete from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         company = 'FS';
   commit;   

   --insert from fs server
   insert into report_date_company
   (select * from report_date_company@fs_link
    where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
          report_date < to_date(ls_e_date,'yyyy.mm.dd'));
   commit;

   ai_respcode := 0;
   as_resptext := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/
