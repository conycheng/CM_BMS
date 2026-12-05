-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BROKERAGE
*    Created by:	Johnmen 2000.03.30
*    Last Updated:	Johnmen 2000.08.15
**********************************************/
CREATE OR REPLACE PROCEDURE sp_brokerage(
        v_b_date        IN      VARCHAR2,
        v_e_date        IN      VARCHAR2,
        v_site          IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	    VARCHAR2(100);
--ls_acc_pay_id       VARCHAR2(15);
ln_qty              NUMBER;
ln_amount           NUMBER(12,2);
ls_fee_type         VARCHAR2(15);
ls_stn_id           VARCHAR2(4);
ls_pager_class      VARCHAR2(1);
ld_date             DATE;
ln_percent          NUMBER(9,5);
ln_commission       NUMBER(7,2);

Cursor c_pager_commission is
    Select trunc(tran_date),fee_type,count(pd.pay_tran_id),sum(amount)
    from pager_commission,pay_det pd
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and
          pager_commission.pay_tran_id = pd.pay_tran_id
          group by trunc(tran_date),pd.fee_type;
    
Cursor c_gsm_commission is
    Select trunc(tran_date),fee_type,count(rd.receipt_no),sum(fee)
    from gsm_commission,receipt_det rd
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and
          gsm_commission.receipt_no = rd.receipt_no
          group by trunc(tran_date),fee_type;

Cursor c_acc_commission is
    Select trunc(tran_date),model_code,count(apd.acc_pay_id),sum(fee)
    from acc_commission,acc_pay_det apd
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and          
          acc_commission.acc_pay_id = apd.acc_pay_id and
          fee_type = '10'
          group by trunc(tran_date),model_code;
    
Cursor c_p_open is
    Select trunc(st.tran_date),psd.stn_id,pm.pager_class,count(psd.stn_id),sum(nvl(pay.amount1,0)+nvl(pay.amount2,0))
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
    group by trunc(st.tran_date),psd.stn_id,pm.pager_class;
    
Cursor c_m_open is
    Select trunc(tran_date),count(*)
    from gsm_tran
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_type = '12' and
          tran_site = v_site
    group by trunc(tran_date);
          
Cursor c_d_open is
    Select trunc(open_date),count(*),sum(all_amount)
    from gsm_agent_cust
    where open_date >= to_date(v_b_date,'yyyy.mm.dd') and
          open_date < to_date(v_e_date,'yyyy.mm.dd') and
          open_site = v_site
    group by trunc(open_date);          
          
Cursor c_d_receipt is
    Select trunc(tran_date),count(*),sum(amount)
    from gsm_agent_receipt
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site
    group by trunc(tran_date);          

BEGIN
   delete from acc_commission
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from pager_commission 
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from gsm_commission 
   where tran_date >= to_Date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from commission_date
   where commission_date >= to_date(v_b_date,'yyyy.mm.dd') and
         commission_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;

/*多种经营销售数据*/
   ls_debug := 'Insert into acc_commission False!';
   Insert into acc_commission
   (select * from acc_pay
    where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and
          flag = 'C');
   commit;

/*传呼机各种费用收费数据*/
   ls_debug := 'Insert into pager_commission False!';
   Insert into pager_commission
   (select * from pay 
    where tran_date>= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site );
   commit;
   
   delete from pager_commission
   where pay_tran_id in
   (select pay_tran_id from ser_tran 
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
          tran_date < to_date(v_e_date,'yyyy.mm.dd') and
          tran_site = v_site and 
          (tran_type = '21' or tran_type = '22') and
          flag = 'Y');
   commit;

/*自营手机各种费用收费数据*/
   ls_debug := 'Insert into gsm_commission False!';
   Insert into gsm_commission
   (select * from receipt 
   where tran_date>= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site and 
         flag = 'C');
   commit;
   
   delete from gsm_commission
   where receipt_no in
   (select drr.receipt_no from gsm_tran gt,debit_receipt_rel drr
   where gt.tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         gt.tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         gt.tran_site = v_site and
         gt.tran_type = '12' and
         gt.flag = 'Y' and
         gt.debit_id = drr.debit_id);
   commit;

   /*往佣金日报表里插入营业点的佣金详情commission_date*/
   
   --多元产品销售佣金
   ls_debug := 'Open c_acc_commission False!';
   open c_acc_commission;
   loop
      ls_fee_type := '';
      ln_qty := 0;
      ln_amount := 0;
      ls_debug := 'Fetch c_acc_commission False!';
      FETCH c_acc_commission into ld_date,ls_fee_type,ln_qty,ln_amount;
      EXIT WHEN c_acc_commission%NOTFOUND;
     
      begin
--         ls_debug := 'Select from commission False!'||ls_fee_type||'A';
         select nvl(percent,0) into ln_percent
         from commission
         where model_fee = ls_fee_type and
               flag = 'A' and
               min_qty <= ln_qty and
               max_qty >= ln_qty;
      exception when others then
         ln_percent := 0;
      end;  
            
      if ln_percent >= 1 then
         ln_commission := ln_qty * ln_percent;
      else
         ln_commission := ln_amount * ln_percent;
      end if;
            
      Insert into commission_date values
      (ld_date,ls_fee_type,'A',ln_qty,ln_amount,ln_percent,ln_commission,v_site);
      commit;
   end loop;
   close c_acc_commission; 
      
   --BB机费用佣金，不含入台佣金
   ls_debug := 'Open c_pager_commission False!';
   open c_pager_commission;
   loop
      ls_fee_type := '';
      ln_qty := 0;
      ln_amount := 0;
      ls_debug := 'Fetch c_pager_commission False!';
      FETCH c_pager_commission into ld_date,ls_fee_type,ln_qty,ln_amount;
      EXIT WHEN c_pager_commission%NOTFOUND;
     
      begin
--         ls_debug := 'Select from commission False!'||ls_fee_type||'P';
         select nvl(percent,0) into ln_percent
         from commission
         where model_fee = ls_fee_type and
               flag = 'P' and
               min_qty <= ln_qty and
               max_qty >= ln_qty;
      exception when others then
         ln_percent := 0;
      end ;
            
      if ln_percent >= 1 then
         ln_commission := ln_qty * ln_percent;
      else
         ln_commission := ln_amount * ln_percent;
      end if;
            
      Insert into commission_date values
      (ld_date,ls_fee_type,'P',ln_qty,ln_amount,ln_percent,ln_commission,v_site);
      commit;
   end loop;
   close c_pager_commission;      
   
   --BB机入台佣金
   ls_debug := 'Open c_p_open False!';	
   OPEN c_p_open;
   LOOP
     ls_stn_id := '';
     ls_pager_class := '';
     ls_fee_type := '';
     ln_qty := 0;
     ln_amount := 0;
     ln_commission := 0;
      
     ls_debug := 'Fetch c_p_open False!';	
     FETCH c_p_open into ld_date,ls_stn_id,ls_pager_class,ln_qty,ln_amount;
     EXIT WHEN c_p_open%NOTFOUND;
     ls_fee_type := ls_stn_id||ls_pager_class;
      
     begin 
--        ls_debug := 'Select from commission False!'||ls_fee_type;
        select nvl(percent,0) into ln_percent
        from commission
        where model_fee = ls_fee_type and
              flag = 'P' and
              min_qty <= ln_qty and
              max_qty >= ln_qty;
     exception when others then
        ln_percent := 0;
     end ;
            
      if ln_percent >= 1 then
         ln_commission := ln_qty * ln_percent;
      else
         ln_commission := ln_amount * ln_percent;
      end if;
   
      insert into commission_date values
      (ld_date,ls_fee_type,'P',ln_qty,ln_amount,ln_percent,ln_commission,v_site);
      commit;
    END LOOP;
    close c_p_open;
   
   -- 自营手机费用佣金，不含开台佣金
   ls_debug := 'Open c_gsm_commission False!';
   open c_gsm_commission;
   loop
      ls_fee_type := '';
      ln_qty := 0;
      ln_amount := 0;
      ls_debug := 'Fetch c_gsm_commission False!';
      FETCH c_gsm_commission into ld_date,ls_fee_type,ln_qty,ln_amount;
      EXIT WHEN c_gsm_commission%NOTFOUND;
     
      begin
--         ls_debug := 'Select from commission False!'||ls_fee_type;
         select nvl(percent,0) into ln_percent
         from commission
         where model_fee = ls_fee_type and
               flag = 'M' and
               min_qty <= ln_qty and
               max_qty >= ln_qty;
      exception when others then
         ln_percent := 0;
      end;
            
      if ln_percent >= 1 then
         ln_commission := ln_qty * ln_percent;
      else
         ln_commission := ln_amount * ln_percent;
      end if;
            
      Insert into commission_date values
      (ld_date,ls_fee_type,'M',ln_qty,ln_amount,ln_percent,ln_commission,v_site);
      commit;
   end loop;
   close c_gsm_commission;      
   
   -- 自营手机开台佣金
      ls_debug := 'Open c_m_open False!';
      open c_m_open;
      loop
         ln_qty := 0;
         ls_debug := 'Fetch c_m_open False!';
         FETCH c_m_open into ld_date,ln_qty;
         EXIT WHEN c_m_open%NOTFOUND;
     
         if ln_qty > 0 then
            ls_fee_type := 'M_OPEN';
     
            begin
--             ls_debug := 'Select from commission False!'||ls_fee_type;
               select nvl(percent,0) into ln_percent
               from commission
               where model_fee = ls_fee_type and
                     flag = 'M' and
                     min_qty <= ln_qty and
                     max_qty >= ln_qty;
            exception when others then
               ln_percent := 0;
            end;
            
            if ln_percent >= 1 then
               ln_commission := ln_qty * ln_percent;
            else
               ln_commission := ln_amount * ln_percent;
            end if;
            
            Insert into commission_date values
            (ld_date,ls_fee_type,'M',ln_qty,ln_amount,ln_percent,ln_commission,v_site);
            commit;
         end if;
      end loop;
      close c_m_open;
   
  -- 代销广信手机佣金
      ls_debug := 'Open c_d_open False!';
      open c_d_open;
      loop
         ln_qty := 0;
         ln_amount := 0;
         ls_debug := 'Fetch c_d_open False!';
         FETCH c_d_open into ld_date,ln_qty,ln_amount;
         EXIT WHEN c_d_open%NOTFOUND;
  
         if ln_qty > 0 then
            ls_fee_type := 'D_OPEN';
     
            begin
--            ls_debug := 'Select from commission False!'||ls_fee_type;
              select nvl(percent,0) into ln_percent
              from commission
              where model_fee = ls_fee_type and
                    flag = 'D' and
                    min_qty <= ln_qty and
                    max_qty >= ln_qty;
           exception when others then
              ln_percent := 0;
           end;
            
           if ln_percent >= 1 then
              ln_commission := ln_qty * ln_percent;
           else
              ln_commission := ln_amount * ln_percent;
           end if;
            
           Insert into commission_date values
           (ld_date,ls_fee_type,'D',ln_qty,ln_amount,ln_percent,ln_commission,v_site);
           commit;
        end if;
     end loop;
     close c_d_open;
   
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
      
            begin
--             ls_debug := 'Select from commission False!'||ls_fee_type;
               select nvl(percent,0) into ln_percent
               from commission
               where model_fee = ls_fee_type and
                     flag = 'D' and
                     min_qty <= ln_qty and
                     max_qty >= ln_qty;
           exception when others then
               ln_percent := 0;
           end;
            
           if ln_percent >= 1 then
              ln_commission := ln_qty * ln_percent;
           else
              ln_commission := ln_amount * ln_percent;
           end if;
            
           Insert into commission_date values
           (ld_date,ls_fee_type,'D',ln_qty,ln_amount,ln_percent,ln_commission,v_site);
           commit;
        end if;      
     end loop;
     close c_d_receipt;
     
   delete from acc_commission
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from pager_commission 
   where tran_date >= to_date(v_b_date,'yyyy.mm.dd') and
         tran_date < to_date(v_e_date,'yyyy.mm.dd') and
         tran_site = v_site;
   commit;
   
   delete from gsm_commission 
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