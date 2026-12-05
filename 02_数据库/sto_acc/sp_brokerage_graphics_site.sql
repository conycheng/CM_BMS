-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BROKERAGE_GRAPHICS_SITE
*    Created by:	Johnmen 2000.03.30
*    Last Updated:	Johnmen 2000.03.30
**********************************************/
CREATE OR REPLACE PROCEDURE sp_brokerage_graphics_site(
        v_b_date        IN      VARCHAR2,
        v_e_date        IN      VARCHAR2,
        v_tran_site     IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	    VARCHAR2(100);
ld_tran_date        DATE;
ls_acc_pay_id       VARCHAR2(15);
ln_qty              NUMBER;
ln_amount           NUMBER;
ls_fee_type         VARCHAR2(15);

   Cursor c_m_data is 
   select trunc(r.tran_date),r.receipt_no,rd.fee_type,nvl(rd.qty,0),nvl(rd.fee,0)
   from receipt r,receipt_det rd
   where r.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         r.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         r.tran_site = v_tran_site and
         r.flag = 'C' and
         r.receipt_no = rd.receipt_no and
         (rd.fee_type in
         (select distinct model_fee from commission where flag = 'M'));
          
   Cursor c_p_open is
   Select trunc(tran_date),min(ser_tran_id),count(*)
   from ser_tran
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         (tran_type = '21' or tran_type = '22') and
         tran_site = v_tran_site
   group by trunc(tran_date);   
   
   Cursor c_m_open is
   Select trunc(tran_date),min(gsm_tran_id),count(*)
   from gsm_tran
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_type = '12' and
         tran_site = v_tran_site
   group by trunc(tran_date);   

   Cursor c_d_open is
   Select trunc(open_date),min(gsm_no),count(*)
   from gsm_agent_cust
   where open_date >= to_date(v_b_date,'yyyy.mm.dd') and
         open_date < to_date(v_e_date,'yyyy.mm.dd') and
         open_site = v_tran_site
   group by trunc(open_date);   
   
BEGIN

   delete acc_graphics_report_temp where tran_site = v_tran_site;
   commit;

/*多种经营销售数据*/
   ls_debug := 'Insert into acc_graphics_report_temp False!--acc';
   Insert into acc_graphics_report_temp 
   (select trunc(ap.tran_date),ap.acc_pay_id,apd.model_code,'A',apd.qty,apd.fee,' ',ap.tran_site
    from acc_pay ap,acc_pay_det apd
    where ap.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          ap.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          ap.tran_site = v_tran_site and
          ap.acc_pay_id = apd.acc_pay_id and
          apd.model_code in 
          (select distinct model_fee from commission where flag = 'A'));
   commit;

/*传呼机各种费用收费数据*/
   ls_debug := 'Insert into acc_graphics_report_temp False!--pager';
   Insert into acc_graphics_report_temp
   (select trunc(p.tran_date),p.pay_tran_id,pd.fee_type,'P',1,pd.amount,' ',p.tran_site
    from pay p,pay_det pd
    where p.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          p.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          p.tran_site = v_tran_site and
          p.pay_tran_id = pd.pay_tran_id and
          pd.fee_type in
          (select distinct model_fee from commission where flag = 'P'));
   commit;

   ls_debug := 'Delete acc_graphics_report_temp False!--pager';
   Delete from acc_graphics_report_temp
   where code_type = 'P' and
         tran_site = v_tran_site and
         acc_pay_id in
         (select pay_tran_id from ser_tran
          where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
                tran_date < to_date(v_e_date,'yyyy.mm.dd') and
                (tran_type = '21' or tran_type = '22') and
                flag = 'Y');
   commit;

/*移动电话各种费用收费数据*/
/*   ls_debug := 'Insert into acc_graphics_report_temp False!--mobile';
   Insert into acc_graphics_report_temp
   (select trunc(r.tran_date),r.receipt_no,rd.fee_type,'M',rd.qty,rd.fee,' ',r.tran_site
    from receipt r,receipt_det rd
    where r.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          r.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          r.tran_site = v_tran_site and
          r.receipt_no = rd.receipt_no and
          rd.fee_type in
          (select distinct model_fee from commission where flag = 'M'));
   commit;  */
   
   ls_debug := 'Open c_m_data False!';	
   OPEN c_m_data;
   LOOP
     ls_acc_pay_id := '';
     ln_qty := 0;
     ln_amount := 0;
      
     ls_debug := 'Fetch c_m_data False!';	
     FETCH c_m_data into ld_tran_date,ls_acc_pay_id,ls_fee_type,ln_qty,ln_amount;
     EXIT WHEN c_m_data%NOTFOUND;

     ls_debug := 'Insert into acc_graphics_report_temp False!';
     Insert into acc_graphics_report_temp
     values(ld_tran_date,ls_acc_pay_id,ls_fee_type,'M',ln_qty,ln_amount,' ',v_tran_site);
     commit;

   END LOOP;
   CLOSE c_m_data;
   
   Delete from acc_graphics_report_temp
   where code_type = 'M' and
         tran_site = v_tran_site and 
         acc_pay_id in
         (select drr.receipt_no from gsm_tran gt,debit_receipt_rel drr
          where gt.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
                gt.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
                gt.tran_site = v_tran_site and
                gt.tran_type = '12' and
                gt.flag = 'Y' and
                gt.debit_id = drr.debit_id);
   commit;  

/*往数据库里插入购机开台数*/
   open c_p_open;
   loop
      ls_debug := 'Fetch c_p_open False!';
      fetch c_p_open into ld_tran_date,ls_acc_pay_id,ln_qty;
      exit when c_p_open%notfound;
      INSERT INTO "ACC_GRAPHICS_REPORT_TEMP"
      ( "TRAN_DATE",
        "ACC_PAY_ID",
        "CODE",
        "CODE_TYPE",
        "QTY",
        "FEE",
        "OPR",
        "TRAN_SITE" )
      VALUES (ld_tran_date,ls_acc_pay_id,'P_OPEN','P',ln_qty,0,' ',v_tran_site);
      commit;
   end loop;
   close c_p_open;
   
/*往数据库里插入自营手机开台数*/
   open c_m_open;
   loop
      ls_debug := 'Fetch c_m_open False!';   
      fetch c_m_open into ld_tran_date,ls_acc_pay_id,ln_qty;
      exit when c_m_open%notfound;
      INSERT INTO "ACC_GRAPHICS_REPORT_TEMP"
      ( "TRAN_DATE",
        "ACC_PAY_ID",
        "CODE",
        "CODE_TYPE",
        "QTY",
        "FEE",
        "OPR",
        "TRAN_SITE" )
      VALUES (ld_tran_date,ls_acc_pay_id,'M_OPEN','M',ln_qty,0,' ',v_tran_site);
      commit;
   end loop;
   close c_m_open;

/*往数据库里插入代销广信手机开台数*/
   open c_d_open;
   loop
      ls_debug := 'Fetch c_d_open False!';   
      fetch c_d_open into ld_tran_date,ls_acc_pay_id,ln_qty;
      exit when c_d_open%notfound;
      INSERT INTO "ACC_GRAPHICS_REPORT_TEMP"
      ( "TRAN_DATE",
        "ACC_PAY_ID",
        "CODE",
        "CODE_TYPE",
        "QTY",
        "FEE",
        "OPR",
        "TRAN_SITE" )
      VALUES (ld_tran_date,ls_acc_pay_id,'D_OPEN','D',ln_qty,0,' ',v_tran_site);
      commit;
   end loop;
   close c_d_open;
   
    	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/