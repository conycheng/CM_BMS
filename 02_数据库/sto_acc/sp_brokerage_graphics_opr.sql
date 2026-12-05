-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BROKERAGE_GRAPHICS_OPR
*    Created by:	Johnmen 2000.03.30
*    Last Updated:	Johnmen 2000.03.30
**********************************************/
CREATE OR REPLACE PROCEDURE sp_brokerage_graphics_opr(
        v_b_date        IN      VARCHAR2,
        v_e_date        IN      VARCHAR2,
        v_opr           IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	    VARCHAR2(100);
ld_tran_date        DATE;
ls_acc_pay_id       VARCHAR2(15);
ln_qty              NUMBER;

   Cursor c_p_open is
   Select trunc(tran_date),min(ser_tran_id),count(*)
   from ser_tran
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         (tran_type = '21' or tran_type = '22') and
         opr = v_opr
   group by trunc(tran_date);   
   
   Cursor c_m_open is
   Select trunc(tran_date),min(gsm_tran_id),count(*)
   from gsm_tran
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_type = '12' and
         opr = v_opr
   group by trunc(tran_date);   

   Cursor c_d_open is
   Select trunc(open_date),min(gsm_no),count(*)
   from gsm_agent_cust
   where open_date >= to_date(v_b_date,'yyyy.mm.dd') and
         open_date < to_date(v_e_date,'yyyy.mm.dd') and
         open_opr = v_opr
   group by trunc(open_date);   
   
BEGIN

   delete acc_graphics_report_temp where opr = v_opr;
   commit;

/*多种经营销售数据*/
   ls_debug := 'Insert into acc_graphics_report_temp False!--acc';
   Insert into acc_graphics_report_temp 
   (select trunc(ap.tran_date),ap.acc_pay_id,apd.model_code,'A',apd.qty,apd.fee,ap.opr,' '
    from acc_pay ap,acc_pay_det apd
    where ap.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          ap.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          ap.opr = v_opr and
          ap.acc_pay_id = apd.acc_pay_id and
          apd.model_code in 
          (select distinct model_fee from commission where flag = 'A'));
   commit;

/*传呼机各种费用收费数据*/
   ls_debug := 'Insert into acc_graphics_report_temp False!--pager';
   Insert into acc_graphics_report_temp
   (select trunc(p.tran_date),p.pay_tran_id,pd.fee_type,'P',1,pd.amount,p.opr,' '
    from pay p,pay_det pd
    where p.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          p.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          p.opr = v_opr and
          p.pay_tran_id = pd.pay_tran_id and
          pd.fee_type in
          (select distinct model_fee from commission where flag = 'P'));
   commit;

   ls_debug := 'Delete acc_graphics_report_temp False!--pager';
   Delete from acc_graphics_report_temp
   where code_type = 'P' and
         opr = v_opr and
         acc_pay_id in
         (select pay_tran_id from ser_tran
          where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
                tran_date < to_date(v_e_date,'yyyy.mm.dd') and
                (tran_type = '21' or tran_type = '22') and
                flag = 'Y');
   commit;

/*移动电话各种费用收费数据*/
   ls_debug := 'Insert into acc_graphics_report_temp False!--mobile';
   Insert into acc_graphics_report_temp
   (select trunc(r.tran_date),r.receipt_no,rd.fee_type,'M',rd.qty,rd.fee,r.opr,' '
    from receipt r,receipt_det rd
    where r.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          r.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          r.opr = v_opr and
          r.receipt_no = rd.receipt_no and
          rd.fee_type in
          (select distinct model_fee from commission where flag = 'M'));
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
      VALUES (ld_tran_date,ls_acc_pay_id,'P_OPEN','P',ln_qty,0,v_opr,' ');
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
      VALUES (ld_tran_date,ls_acc_pay_id,'M_OPEN','M',ln_qty,0,v_opr,' ');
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
      VALUES (ld_tran_date,ls_acc_pay_id,'D_OPEN','D',ln_qty,0,v_opr,' ');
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