-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--GSM营业点营业日报表
--1998.2.15

CREATE OR REPLACE PROCEDURE sp_daily (
   v_site      IN VARCHAR2,
   v_b_date    IN VARCHAR2,
   v_e_date    IN VARCHAR2
 )

IS
  u_date           DATE;
  ls_fee_type      VARCHAR2(20);
  ls_fee_desc      VARCHAR2(40);
  ls_report_sort   VARCHAR2(3);
  report_type      VARCHAR2(2);
  report_flag      VARCHAR2(2) :='0';
  ls_report_desc   VARCHAR2(40);
  ls_model_desc    VARCHAR2(60);
  ls_model_code    VARCHAR2(15);
  ls_sim_code      VARCHAR2(9);
  i                NUMBER;
  li_qty1          NUMBER;
  li_qty2          NUMBER;
  li_qty3          NUMBER;
  ld_fee1          NUMBER(12,2);
  ld_fee2          NUMBER(12,2);
  ld_fee3          NUMBER(12,2);
  ld_unit_fee1     NUMBER(12,2);
  ll_row           NUMBER;
  l_con            NUMBER;
  item_no         NUMBER :=1; 

CURSOR C_FEE_TYPE IS
        Select code,descript,report_sort From data_dict Where type='GSM_F_TYPE'
        ORDER BY report_sort;
CURSOR C_MOBILE_PRICE IS
        Select descript,model_code From model Where model_type='M' and 
        report_sort IS NOT NULL;
CURSOR C_MODEL_CODE IS
       Select model_code From sim GROUP BY model_code;
CURSOR C_MONTH_FEE IS
       Select sum(fee),sum(disc_fee),receipt_date From gsm_report_temp r,receipt_det d
       Where r.receipt_no=d.receipt_no and receipt_date is not null
       GROUP BY receipt_date ORDER BY receipt_date ASC;
 
BEGIN

begin
Select count(*) into ll_row from gsm_report_temp where tran_site=v_site ;
If (ll_row<>0) Then
   Delete from gsm_report_temp;
   Commit;
end if;
Delete from gsm_report_daily where tran_site=v_site;
commit;
EXCEPTION WHEN OTHERS THEN
        i :=1;
end;

Insert into gsm_report_temp
       select receipt_no,cust_id,amount,tran_date,tran_site From receipt
       where tran_site=v_site
             and pay_type<>'A'
             and flag='C'
             and tran_date>=to_date(v_b_date,'yyyy.mm.dd')
             and tran_date<=to_date(v_e_date,'yyyy.mm.dd hh:mi_ss');
COMMIT;

OPEN C_FEE_TYPE;
LOOP
 
   FETCH C_FEE_TYPE INTO ls_fee_type,ls_fee_desc,ls_report_sort;
   EXIT WHEN C_FEE_TYPE%NOTFOUND;
   report_type :=SUBSTR(ls_report_sort,1,1);
   If report_type != report_flag Then
      Select descript Into ls_report_desc From data_dict
      Where type='GSM_R_SORT' and code=report_type;

      INSERT INTO gsm_report_daily(item,flag,tran_site,item_no)
         VALUES(ls_report_desc,report_type,v_site,item_no) ;
         report_flag :=report_type;
         item_no := item_no + 1;
   End if;
   IF ls_fee_type='01' THEN
      OPEN C_MOBILE_PRICE;
      LOOP
      BEGIN
         FETCH C_MOBILE_PRICE INTO ls_model_desc,ls_model_code;
         EXIT WHEN C_MOBILE_PRICE%NOTFOUND;

         Select count(r.receipt_no),d.unit_fee,sum(fee)
         Into   li_qty1,ld_unit_fee1,ld_fee1
         From   gsm_report_temp r,receipt_det d,gsm_cust g,mobile m
         Where  r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and g.serial_no=m.serial_no
                and d.fee_type=ls_fee_type
                and m.model_code = ls_model_code
                and r.tran_date >= to_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date <= to_date(v_e_date,'yyyy.mm.dd hh:mi:ss')
         GROUP BY d.unit_fee;

         if li_qty1 != 0 then
            Select count(r.receipt_no),sum(disc_fee)
            Into   li_qty2,ld_fee2
            From   gsm_report_temp r,receipt_det d,gsm_cust g,mobile m
            Where  r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and g.serial_no=m.serial_no
                and d.fee_type=ls_fee_type
                and m.model_code = ls_model_code
                and d.disc_fee>0 and d.fee > d.disc_fee
                and r.tran_date >= to_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date <= to_date(v_e_date,'yyyy.mm.dd hh:mi:ss') ;

        
            Select count(r.receipt_no),sum(disc_fee)
            Into   li_qty2,ld_fee2
            From   gsm_report_temp r,receipt_det d,gsm_cust g,mobile m
            Where  r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and g.serial_no=m.serial_no
                and d.fee_type=ls_fee_type
                and m.model_code = ls_model_code
                and d.disc_fee>0 and d.fee = 0
                and r.tran_date >= to_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date <= to_date(v_e_date,'yyyy.mm.dd hh:mi:ss') ;
       
           INSERT INTO gsm_report_daily(item,unit_fee,qty,amount,sub_qty,sub_fee,free_qty,
                  free_fee,flag,tran_site,item_no)
           VALUES (ls_model_desc,ld_unit_fee1,li_qty1,ld_fee1,li_qty2,ld_fee2,li_qty3,
                   ld_fee3,report_type,v_site,item_no);
           li_qty1 := 0;          
           item_no := item_no + 1;
         
         end if;
	EXCEPTION WHEN NO_DATA_FOUND THEN
               l_con :=1;
       END; 
      END LOOP;
      CLOSE C_MOBILE_PRICE;    
   END IF;
 END LOOP; -- 最外层LOOP完
CLOSE C_FEE_TYPE;

COMMIT;

EXCEPTION
      WHEN OTHERS THEN
           ROLLBACK;
insert into debug values(sysdate,'rollback'+v_e_date);
commit;
END;
/

