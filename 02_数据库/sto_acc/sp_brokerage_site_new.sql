-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BROKERAGE_SITE
*    Created by:	Johnmen 2000.03.30
*    Last Updated:	Johnmen 2000.03.30
**********************************************/
CREATE OR REPLACE PROCEDURE sp_brokerage_site(
        v_b_date        IN      VARCHAR2,
        v_e_date        IN      VARCHAR2,
        v_site          IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	    VARCHAR2(100);
ls_acc_pay_id       VARCHAR2(15);
ln_qty              NUMBER;
ln_amount           NUMBER(12,2);
ls_fee_type         VARCHAR2(15);
ls_stn_id            VARCHAR2(4);
ls_pager_class      VARCHAR2(1);

Cursor c_m_data is 
    select r.receipt_no,rd.fee_type,nvl(rd.qty,0),nvl(rd.fee,0)
    from receipt r,receipt_det rd
    where r.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          r.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          r.tran_site = v_site and
          r.flag = 'C' and
          r.receipt_no = rd.receipt_no and
          (rd.fee_type in
          (select distinct model_fee from commission where flag = 'M'));
          
Cursor c_p_open is
    Select psd.stn_id,pm.pager_class,min(st.ser_tran_id),count(psd.stn_id),sum(nvl(pay.amount1,0)+nvl(pay.amount2,0))
    from ser_tran st,pay,pag_ser_det psd,pag_ser ps,pager p,pager_model pm
    where st.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          st.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          (tran_type = '21' or tran_type = '22') and
          st.tran_site = v_site and
          st.cust_id=psd.cust_id and
          st.cust_id=ps.cust_id and
          ps.serial_no=p.serial_no and
          p.model_code=pm.model_code and
          st.pay_tran_id=pay.pay_tran_id
    group by psd.stn_id,pm.pager_class;          

BEGIN

   delete brokerage_acc_report_temp where tran_site = v_site;
   commit;

/*多种经营销售数据*/
   ls_debug := 'Insert into brokerage_acc_report_temp False!--acc';
   Insert into brokerage_acc_report_temp 
   (select ap.acc_pay_id,apd.model_code,'A',nvl(apd.qty,0),nvl(apd.fee,0),' ',ap.tran_site
    from acc_pay ap,acc_pay_det apd
    where ap.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          ap.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          ap.tran_site = v_site and
          ap.flag = 'C' and
          ap.acc_pay_id = apd.acc_pay_id and
          apd.model_code in 
          (select distinct model_fee from commission where flag = 'A'));
   commit;

/*传呼机各种费用收费数据*/
   ls_debug := 'Insert into brokerage_acc_report_temp False!--pager';
   Insert into brokerage_acc_report_temp
   (select p.pay_tran_id,pd.fee_type,'P',1,nvl(pd.amount,0),' ',p.tran_site
    from pay p,pay_det pd
    where p.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          p.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          p.tran_site = v_site and
          p.pay_tran_id = pd.pay_tran_id and
          pd.fee_type in
          (select distinct model_fee from commission where flag = 'P'));
   commit;

   Delete from brokerage_acc_report_temp
--   where code = '12' and
where    code_type = 'P' and
         tran_site = v_site and
         acc_pay_id in
         (select pay_tran_id from ser_tran
          where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
                tran_date < to_date(v_e_date,'yyyy.mm.dd') and
                tran_site = v_site and 
                (tran_type = '21' or tran_type = '22') and
                flag = 'Y');
   commit;
   
/*移动电话各种费用收费数据*/
/*   ls_debug := 'Insert into brokerage_acc_report_temp False!--mobile';
   Insert into brokerage_acc_report_temp
   (select r.receipt_no,rd.fee_type,'M',nvl(rd.qty,0),nvl(rd.fee,0),' ',r.tran_site
    from receipt r,receipt_det rd
    where r.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          r.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          r.tran_site = v_site and
          r.flag = 'C' and
          r.receipt_no = rd.receipt_no and
          (rd.fee_type in
          (select distinct model_fee from commission where flag = 'M')));
   commit;  */
   
   ls_debug := 'Open c_m_data False!';	
   OPEN c_m_data;
   LOOP
     ls_acc_pay_id := '';
     ln_qty := 0;
     ln_amount := 0;
      
     ls_debug := 'Fetch c_m_data False!';	
     FETCH c_m_data into ls_acc_pay_id,ls_fee_type,ln_qty,ln_amount;
     EXIT WHEN c_m_data%NOTFOUND;

     ls_debug := 'Insert into brokerage_acc_report_temp False!';
     Insert into brokerage_acc_report_temp
     values(ls_acc_pay_id,ls_fee_type,'M',ln_qty,ln_amount,' ',v_site);
     commit;

   END LOOP;
   CLOSE c_m_data;
   
   Delete from brokerage_acc_report_temp
   where code_type = 'M' and
         tran_site = v_site and 
         acc_pay_id in
         (select drr.receipt_no from gsm_tran gt,debit_receipt_rel drr
          where gt.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
                gt.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
                gt.tran_site = v_site and
                gt.tran_type = '12' and
                gt.flag = 'Y' and
                gt.debit_id = drr.debit_id);
   commit;  

/*往数据库里插入购机开台数*/
   begin 
/*      Select min(ser_tran_id),count(*) into ls_acc_pay_id,ln_qty
      from ser_tran
      where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
            tran_date < to_date(v_e_date,'yyyy.mm.dd') and
            (tran_type = '21' or tran_type = '22') and
            tran_site = v_site;
            
      select sum(nvl(p.amount1,0)+nvl(p.amount2,0))
      into ln_amount
      from ser_tran st,pay p
      where st.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
            st.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
            (st.tran_type = '21' or st.tran_type = '22') and
            st.tran_site = v_site and
            st.pay_tran_id = p.pay_tran_id;*/
            
   ls_debug := 'Open c_p_open False!';	
   OPEN c_p_open;
   LOOP
     ls_stn_id := '';
     ls_pager_class := '';
     ls_acc_pay_id := '';
     ln_qty := 0;
     ln_amount := 0;
      
     ls_debug := 'Fetch c_p_open False!';	
     FETCH c_p_open into ls_stn_id,ls_pager_class,ls_acc_pay_id,ln_qty,ln_amount;
     EXIT WHEN c_p_open%NOTFOUND;

     ls_debug := 'Insert into brokerage_acc_report_temp False!';
     Insert into brokerage_acc_report_temp
     values(ls_acc_pay_id,ls_stn_id||ls_pager_class,'P',ln_qty,ln_amount,' ',v_site);
     commit;

   END LOOP;
   CLOSE c_p_open;            
            
   exception 
      when others then
      ls_stn_id := '';
      ls_pager_class := '';
      ls_acc_pay_id := '';
      ln_qty := 0;
      ln_amount := 0;
   end;

   if ln_qty > 0 then
      ls_debug := 'Insert into brokerage_acc_report_temp False!-P_OPEN';
      INSERT INTO "BROKERAGE_ACC_REPORT_TEMP"
      ( "ACC_PAY_ID",
        "CODE",
        "CODE_TYPE",
        "QTY",
        "FEE",
        "OPR",
        "TRAN_SITE" )
      VALUES (ls_acc_pay_id,'P_OPEN','P',ln_qty,ln_amount,' ',v_site);
      commit;
   end if;
   
/*往数据库里插入自营手机开台数*/
   begin
      Select min(gsm_tran_id),count(*) into ls_acc_pay_id,ln_qty
      from gsm_tran
      where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
            tran_date < to_date(v_e_date,'yyyy.mm.dd') and
            tran_type = '12' and
            tran_site = v_site;   
            
      select sum(nvl(r.amount,0)) into ln_amount
      from gsm_tran gt,debit_receipt_rel drr,receipt r
      where gt.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
            gt.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
            gt.tran_type = '12' and
            gt.tran_site = v_site and
            gt.debit_id = drr.debit_id and
            drr.receipt_no = r.receipt_no;
   exception 
      when others then
      ls_acc_pay_id := '';
      ln_amount := 0;
      ln_qty := 0;
   end;   

   if ln_qty > 0 then
      ls_debug := 'Insert into brokerage_acc_report_temp False!-M_OPEN';
      INSERT INTO "BROKERAGE_ACC_REPORT_TEMP"
      ( "ACC_PAY_ID",
        "CODE",
        "CODE_TYPE",
        "QTY",
        "FEE",
        "OPR",
        "TRAN_SITE" )
      VALUES (ls_acc_pay_id,'M_OPEN','M',ln_qty,ln_amount,' ',v_site);
      commit;
   end if;
   
/*往数据库里插入代销广信手机开台数*/
   begin
      Select min(gsm_no),count(*) into ls_acc_pay_id,ln_qty
      from gsm_agent_cust
      where open_date >= to_date(v_b_date,'yyyy.mm.dd') and
            open_date < to_date(v_e_date,'yyyy.mm.dd') and
            open_site = v_site;
   exception 
      when others then
      ls_acc_pay_id := '';
      ln_qty := 0;
   end;   

   if ln_qty > 0 then
      ls_debug := 'Insert into brokerage_acc_report_temp False!-D_OPEN';         
      INSERT INTO "BROKERAGE_ACC_REPORT_TEMP"
      ( "ACC_PAY_ID",
        "CODE",
        "CODE_TYPE",
        "QTY",
        "FEE",
        "OPR",
        "TRAN_SITE" )
      VALUES (ls_acc_pay_id,'D_OPEN','D',ln_qty,0,' ',v_site);
      commit;
   end if;
   
/*往数据库里插入代收省移动话费费用*/
   begin
      Select min(gsm_no),sum(amount) into ls_acc_pay_id,ln_amount
      from gsm_agent_receipt
      where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
            tran_date < to_date(v_e_date,'yyyy.mm.dd') and
            tran_site = v_site;
   exception 
      when others then
      ls_acc_pay_id := '';
      ln_amount := 0;
   end;   

   if ln_amount > 0 then
      ls_debug := 'Insert into brokerage_acc_report_temp False!-D_OPEN';         
      INSERT INTO "BROKERAGE_ACC_REPORT_TEMP"
      ( "ACC_PAY_ID",
        "CODE",
        "CODE_TYPE",
        "QTY",
        "FEE",
        "OPR",
        "TRAN_SITE" )
      VALUES (ls_acc_pay_id,'D_RECEIPT','D',0,ln_amount,' ',v_site);
      commit;
   end if;   
    
    	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/