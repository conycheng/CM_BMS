-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GEN_REPORT
*    Created by:	Johnmen 2000.09.01
*    Last Updated:	Johnmen 2000.09.01
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gen_report(
        v_b_date        IN      VARCHAR2,
        v_e_date        IN      VARCHAR2,
        v_site          IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	    VARCHAR2(100);
ln_qty              NUMBER;
ln_amount           NUMBER(12,2);
ls_tran_type        VARCHAR2(2);
ls_fee_type         VARCHAR2(15);
ld_date             DATE;

Cursor c_pager_report is
    Select trunc(tran_date),fee_type,count(pd.pay_tran_id),sum(amount)
    from pager_report,pay_det pd
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and
          pager_report.pay_tran_id = pd.pay_tran_id
          group by trunc(tran_date),pd.fee_type;
    
Cursor c_gsm_report is
    Select trunc(tran_date),fee_type,count(rd.receipt_no),sum(fee)
    from gsm_report,receipt_det rd
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and
          gsm_report.receipt_no = rd.receipt_no
          group by trunc(tran_date),fee_type;

Cursor c_acc_report is
    Select trunc(a.tran_date),apd.model_code,s.sub_tran_type,sum(s.qty),sum(a.amount)
    from acc_report a,acc_pay_det apd,sto_acc_tran s
    where a.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          a.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          a.tran_site = v_site and          
          a.acc_pay_id = apd.acc_pay_id and
          a.acc_pay_id = s.acc_pay_id 
--          fee_type = '10' and
--          apd.model_code != 'FHL-022-S130'
          group by trunc(a.tran_date),apd.model_code,s.sub_tran_type;
    
Cursor c_p_open is
    Select trunc(st.tran_date),tran_type,count(*),sum(nvl(pay.amount1,0)+nvl(pay.amount2,0))
    from ser_tran st,pay
    where st.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          st.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          (st.tran_type = '21' or st.tran_type = '22') and
          st.tran_site = v_site and
          st.pay_tran_id=pay.pay_tran_id
    group by trunc(st.tran_date),tran_type;
    
    
Cursor c_m_open is
    Select trunc(gt.tran_date),count(gt.gsm_tran_id),sum(amount)
    from gsm_tran gt,debit_note d
    where gt.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          gt.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_type = '12' and
          gt.tran_site = v_site and
          gt.debit_id = d.debit_id
    group by trunc(gt.tran_date);
          
Cursor c_d_open_gmcc is
    Select trunc(open_date),count(*),sum(all_amount)
    from gsm_agent_cust
    where open_date >= to_date(v_b_date,'yyyy.mm.dd') and
          open_date < to_date(v_e_date,'yyyy.mm.dd') and
          open_site = v_site
    group by trunc(open_date);          
    
/* Cursor c_d_open_union is
    Select trunc(ap.tran_date),s.sub_tran_type,sum(s.qty),sum(ap.amount)
    from acc_pay ap,acc_pay_det apd,sto_acc_tran s
    where ap.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          ap.tran_date < to_date(v_e_date,'yyyy.mm.dd') and    
          ap.tran_site = v_site and
          ap.acc_pay_id = apd.acc_pay_id and
          ap.acc_pay_id = s.acc_pay_id and
          apd.fee_type = '10' and
          apd.model_code = 'FHL-022-S130'
    group by trunc(ap.tran_date),s.sub_tran_type; */
          
Cursor c_d_receipt is
    Select trunc(tran_date),count(*),sum(amount)
    from gsm_agent_receipt
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site
    group by trunc(tran_date);          

BEGIN
   delete from acc_report
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from pager_report
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from gsm_report
   where tran_date >= to_Date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from report_date
   where report_date >= to_date(v_b_date,'yyyy.mm.dd') and
         report_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
/*多种经营销售数据*/
   ls_debug := 'Insert into acc_report False!';
   Insert into acc_report
   (select * from acc_pay
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and
          flag = 'C');
   commit;

/*传呼机各种费用收费数据*/
   ls_debug := 'Insert into pager_report False!';
   Insert into pager_report
   (select * from pay 
    where tran_date>= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site );
   commit;
   
   delete from pager_report
   where pay_tran_id in
   (select pay_tran_id from ser_tran 
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and 
          (tran_type = '21' or tran_type = '22') and
          flag = 'Y');
   commit;

/*自营手机各种费用收费数据*/
   ls_debug := 'Insert into gsm_report False!';
   Insert into gsm_report
   (select * from receipt 
   where tran_date>= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site and 
         flag = 'C');
   commit;
   
   delete from gsm_report
   where receipt_no in
   (select drr.receipt_no from gsm_tran gt,debit_receipt_rel drr
   where gt.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         gt.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         gt.tran_site = v_site and
         gt.tran_type = '12' and
         gt.flag = 'Y' and
         gt.debit_id = drr.debit_id);
   commit;

   /*往日报表里插入营业点的详情report_date*/
   
   --多元产品销售
   ls_debug := 'Open c_acc_report False!';
   open c_acc_report;
   loop
      ls_fee_type := '';
      ls_tran_type := '';
      ln_qty := 0;
      ln_amount := 0;
      ls_debug := 'Fetch c_acc_report False!';
      FETCH c_acc_report into ld_date,ls_fee_type,ls_tran_type,ln_qty,ln_amount;
      EXIT WHEN c_acc_report%NOTFOUND;
     
      if ls_fee_type = 'FHL-022-S130' then
         ls_fee_type := 'D_OPEN_U';
         Insert into report_date values
         (ld_date,ls_fee_type,'D',ln_qty,ln_amount,ls_tran_type,v_site);
         commit;    
      else   
         Insert into report_date values
         (ld_date,ls_fee_type,'A',ln_qty,ln_amount,ls_tran_type,v_site);
         commit;
      end if;
      
   end loop;
   close c_acc_report; 
      
   --BB机费用，不含入台
   ls_debug := 'Open c_pager_report False!';
   open c_pager_report;
   loop
      ls_fee_type := '';
      ln_qty := 0;
      ln_amount := 0;
      ls_debug := 'Fetch c_pager_report False!';
      FETCH c_pager_report into ld_date,ls_fee_type,ln_qty,ln_amount;
      EXIT WHEN c_pager_report%NOTFOUND;
     
      Insert into report_date values
      (ld_date,ls_fee_type,'P',ln_qty,ln_amount,'41',v_site);
      commit;
   end loop;
   close c_pager_report;      
   
   --BB机入台佣金
   ls_debug := 'Open c_p_open False!';	
   OPEN c_p_open;
   LOOP
     ls_tran_type := '';
     ln_qty := 0;
     ln_amount := 0;
      
     ls_debug := 'Fetch c_p_open False!';	
     FETCH c_p_open into ld_date,ls_tran_type,ln_qty,ln_amount;
     EXIT WHEN c_p_open%NOTFOUND;
      

     if ls_tran_type = '21' then
        ls_fee_type := 'P_OPEN';
     else
        ls_fee_type := 'W_OPEN';
     end if;
     
     insert into report_date values
     (ld_date,ls_fee_type,'P',ln_qty,ln_amount,'41',v_site);
     commit;
    END LOOP;
    close c_p_open;
   
   -- 自营手机费用费用，不含开台费用
   ls_debug := 'Open c_gsm_report False!';
   open c_gsm_report;
   loop
      ls_fee_type := '';
      ln_qty := 0;
      ln_amount := 0;
      ls_debug := 'Fetch c_gsm_report False!';
      FETCH c_gsm_report into ld_date,ls_fee_type,ln_qty,ln_amount;
      EXIT WHEN c_gsm_report%NOTFOUND;
     
      Insert into report_date values
      (ld_date,ls_fee_type,'M',ln_qty,ln_amount,'41',v_site);
      commit;
   end loop;
   close c_gsm_report;      
   
   -- 自营手机开台费用
      ls_debug := 'Open c_m_open False!';
      open c_m_open;
      loop
         ln_qty := 0;
         ln_amount := 0;
         ls_debug := 'Fetch c_m_open False!';
         FETCH c_m_open into ld_date,ln_qty,ln_amount;
         EXIT WHEN c_m_open%NOTFOUND;
     
         if ln_qty > 0 then
            ls_fee_type := 'M_OPEN';

            Insert into report_date values
            (ld_date,ls_fee_type,'M',ln_qty,ln_amount,'41',v_site);
            commit;
         end if;
      end loop;
      close c_m_open;
   
  -- 代销广信手机、联通手机开台费用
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
           (ld_date,ls_fee_type,'D',ln_qty,ln_amount,'41',v_site);
           commit;
        end if;
     end loop;
     close c_d_open_gmcc;
     
/*      ls_debug := 'Open c_d_open_union False!';
      open c_d_open_union;
      loop
         ls_tran_type := '';
         ln_qty := 0;
         ln_amount := 0;
         ls_debug := 'Fetch c_d_open_union False!';
         FETCH c_d_open_union into ld_date,ls_tran_type,ln_qty,ln_amount;
         EXIT WHEN c_d_open_union%NOTFOUND;
  
         if ln_qty > 0 then
            ls_fee_type := 'D_OPEN_U';
     
           Insert into report_date values
           (ld_date,ls_fee_type,'D',ln_qty,ln_amount,ls_tran_type,v_site);
           commit;
        end if;
     end loop;
     close c_d_open_union; */
   
   --代收省移动话费佣金
      ls_debug := 'Open c_d_receipt False!';
      open c_d_receipt;
      loop
         ln_qty := 0;
         ln_amount := 0;
         ls_debug := 'Fetch c_d_receipt False!';
         FETCH c_d_receipt into ld_date,ln_qty,ln_amount;
         EXIT WHEN c_d_receipt%NOTFOUND;
   
         if ln_amount > 0 then
            ls_fee_type := 'D_RECEIPT';
      
           Insert into report_date values
           (ld_date,ls_fee_type,'D',ln_qty,ln_amount,'41',v_site);
           commit;
        end if;      
     end loop;
     close c_d_receipt;
     
   delete from acc_report
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from pager_report 
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from gsm_report 
   where tran_date >= to_Date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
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