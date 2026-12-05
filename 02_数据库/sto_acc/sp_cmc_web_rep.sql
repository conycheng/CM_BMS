-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_CMC_WEB_REPORT
*    Created by:	Johnmen 2000.09.01
*    Last Updated:	Johnmen 2000.09.01
**********************************************/
CREATE OR REPLACE PROCEDURE sp_cmc_web_report(
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	    VARCHAR2(100);
ls_b_date           VARCHAR2(20);
ls_e_date           VARCHAR2(20);
ln_qty_date_fh      NUMBER;
ln_qty_date_xs      NUMBER;
ln_qty_date_xs_pf   NUMBER;
ln_qty_date_xs_ls   NUMBER;
ln_qty_company_date_xs_pf  NUMBER;
ln_qty_company_date_xs_ls  NUMBER;
ln_pager_open_amount       NUMBER;
ln_pager_tf_amount         NUMBER;
ln_pager_other_amount      NUMBER;
ln_gsm_open_amount         NUMBER;
ln_gsm_hf_amount           NUMBER;
ln_gsm_other_amount        NUMBER;
ln_amount_ch        NUMBER;
ln_amount_kl_pf     NUMBER;
ln_amount_kl_ls     NUMBER;
ln_amount_pj_pf     NUMBER;
ln_amount_pj_ls     NUMBER;
ln_amount_qt_pf     NUMBER;
ln_amount_qt_ls     NUMBER;
ln_amount_sj_pf     NUMBER;
ln_amount_sj_ls     NUMBER;
ln_amount_ch_mon    NUMBER;
ln_amount_yd_mon    NUMBER;
ln_amount_kl_pf_mon NUMBER;
ln_amount_kl_ls_mon NUMBER;
ln_amount_pj_pf_mon NUMBER;
ln_amount_pj_ls_mon NUMBER;
ln_amount_qt_pf_mon NUMBER;
ln_amount_qt_ls_mon NUMBER;
ln_amount_sj_pf_mon NUMBER;
ln_amount_sj_ls_mon NUMBER;
ln_amount_wx        NUMBER;
ln_amount_yd        NUMBER;
ln_amount_yd_pf     NUMBER;
ln_amount_yd_ls     NUMBER;
ln_amount_yd_pf_mon NUMBER;
ln_amount_yd_ls_mon NUMBER;
ln_qty_mon_fh       NUMBER;
ln_qty_mon_xs       NUMBER;
ln_qty_year_fh      NUMBER;
ln_qty_year_xs      NUMBER;
ln_qty_mon_xs_pf    NUMBER;
ln_qty_mon_xs_ls    NUMBER;
ln_amount_date_pf   NUMBER(12,2);
ln_amount_date_ls   NUMBER(12,2);
ln_amount_date_all  NUMBER(12,2);
ln_amount_mon_pf    NUMBER(12,2);
ln_amount_mon_ls    NUMBER(12,2);
ln_amount_mon_all   NUMBER(12,2);
ln_amount_year_pf   NUMBER(12,2);
ln_amount_year_ls   NUMBER(12,2);
ln_amount_year_all  NUMBER(12,2);
ln_amount_car_cz    NUMBER(12,2);
ln_amount_car_sw    NUMBER(12,2);
ln_amount_car_dh    NUMBER(12,2);
ln_amount_car_qt    NUMBER(12,2);
ln_shop_qty         NUMBER;
ld_date             DATE;
ls_company          VARCHAR2(2);
ls_company_name     VARCHAR2(50);
ls_code             VARCHAR2(15);
ln_sim_qty          NUMBER;
ln_sim_zy           NUMBER;
ln_sim_lt           NUMBER;
ln_sim_yd           NUMBER;
ln_temp             NUMBER;
ls_flag             VARCHAR2(1);

Cursor c_sim_detail is
   select company,code,sum(qty) from report_date_company
   where code in ('M_OPEN','D_OPEN_G','D_OPEN_U') and
   report_date>=to_date(ls_b_date,'yyyy.mm.dd') and
   report_date<to_date(ls_e_date,'yyyy.mm.dd') 
   GROUP by company,code;
   
Cursor c_company is
   select company,descript from report_company
   order by company;

BEGIN
   select to_char((sysdate - 1),'yyyy.mm.dd') into ls_b_date from dual;
   select to_char(sysdate ,'yyyy.mm.dd') into ls_e_date from dual;
   
   delete from conc_vol_mon
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');
         
   delete from conc_vol_date
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');
         
   delete from conc_all_gather
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');
         
   delete from conc_fee_date
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');
         
   delete from conc_fee_prod_card
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');
         
   delete from conc_fee_prod_gsm
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');                                             
   
   delete from conc_fee_prod_pager
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');
         
   delete from conc_sales_mobile_date
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');            
   
   delete from conc_sales_mobile_mode
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');     
         
   delete from conc_sales_sim_date
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');             
   
   delete from conc_sales_sim_com
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd');    
             
   --日报汇总表conc_vol_date
   --手机代放号量 
   ls_debug := 'select sum(qty) into ln_qty_date_fh false!';
   select sum(qty) into ln_qty_date_fh
   from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         (code = 'D_OPEN_G' or code = 'D_OPEN_U' or code = 'M_OPEN');
   
   ls_debug := 'select sum(qty) into ln_qty_mon_fh false!';      
   select sum(qty) into ln_qty_mon_fh
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and
         (code = 'D_OPEN_G' or code = 'D_OPEN_U' or code = 'M_OPEN');      

   ls_debug := 'select sum(qty) into ln_qty_year_fh false!';         
   select sum(qty) into ln_qty_year_fh
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'yyyy') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'yyyy'),12) and
         (code = 'D_OPEN_G' or code = 'D_OPEN_U' or code = 'M_OPEN');     
   
         
   --手机销售量 
   ls_debug := 'select sum(qty) into ln_qty_date_xs false!';
   select sum(qty) into ln_qty_date_xs
   from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         substr(code,1,3) = 'MBL';     

   ls_debug := 'select sum(qty) into ln_qty_mon_xs false!';         
   select sum(qty) into ln_qty_mon_xs
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and
         substr(code,1,3) = 'MBL';             

   ls_debug := 'select sum(qty) into ln_qty_year_xs false!';         
   select sum(qty) into ln_qty_year_xs
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'yyyy') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'yyyy'),12) and
         substr(code,1,3) = 'MBL';                
    
   --批发营业额 
   ls_debug := 'select sum(amount) into ln_amount_date_pf false!';   
   select nvl(sum(amount),0) into ln_amount_date_pf
   from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         sale_way != '41';
 
   ls_debug := 'select sum(amount) into ln_amount_mon_pf false!';          
   select nvl(sum(amount),0) into ln_amount_mon_pf
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and
         sale_way != '41';

   ls_debug := 'select sum(amount) into ln_amount_year_pf false!';          
   select nvl(sum(amount),0) into ln_amount_year_pf
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'yyyy') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'yyyy'),12) and
         sale_way != '41';                  
         
   --零售营业额 
   ls_debug := 'select report_date,sum(amount) into ld_date,ln_amount_date_ls false!';    
   select report_date,sum(amount) into ld_date,ln_amount_date_ls
   from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         sale_way = '41'
   group by report_date;
         
   select sum(amount) into ln_amount_mon_ls
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and
         sale_way = '41';
         
   select sum(amount) into ln_amount_year_ls
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'yyyy') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'yyyy'),12) and
         sale_way = '41';
         
   ln_amount_date_all := ln_amount_date_pf + ln_amount_date_ls;
   ln_amount_mon_all := ln_amount_mon_pf + ln_amount_mon_ls;
   ln_amount_year_all := ln_amount_year_pf + ln_amount_year_ls;      

   ls_debug := 'insert into conc_vol_date false!-fh';
   insert into conc_vol_date values
   (ld_date,'手机代放号量',ln_qty_date_fh,ln_qty_mon_fh,ln_qty_year_fh);
   commit;

   ls_debug := 'insert into conc_vol_date false!-xs';          
   insert into conc_vol_date values
   (ld_date,'手机销售量',ln_qty_date_xs,ln_qty_mon_xs,ln_qty_year_xs);
   commit;
   
   ls_debug := 'insert into conc_vol_date false!-pf';
   insert into conc_vol_date values
   (ld_date,'批发营业额 ',ln_amount_date_pf,ln_amount_mon_pf,ln_amount_year_pf);
   commit;           
   
   ls_debug := 'insert into conc_vol_date false!-ls';
   insert into conc_vol_date values
   (ld_date,'零售营业额 ',ln_amount_date_ls,ln_amount_mon_ls,ln_amount_year_ls);
   commit;             
   
   ls_debug := 'insert into conc_vol_date false!-all';
   insert into conc_vol_date values
   (ld_date,'营业额 ',ln_amount_date_all,ln_amount_mon_all,ln_amount_year_all);
   commit;
   
   --门市数目
   select sum(qty) into ln_shop_qty
   from cm_shop;
   
   --日报表首页数据conc_all_gather
   ls_debug := 'insert into conc_all_gather false!';   
   insert into conc_all_gather values
   (ld_date,ln_amount_date_all,ln_qty_date_xs,ln_qty_date_fh,ln_shop_qty);
   commit;
 
   --日报手机销售量conc_sales_mobile_date
   ls_debug := 'select sum(qty) into ln_qty_date_xs_pf false!';
   select nvl(sum(qty),0) into ln_qty_date_xs_pf
   from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         substr(code,1,3) = 'MBL' and
         sale_way != '41';
         
   ls_debug := 'select sum(qty) into ln_qty_date_xs_ls false!';
   select nvl(sum(qty),0) into ln_qty_date_xs_ls
   from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         substr(code,1,3) = 'MBL' and
         sale_way = '41';
                  
   ls_debug := 'select sum(qty) into ln_qty_mon_xs_pf false!';
   select nvl(sum(qty),0) into ln_qty_mon_xs_pf
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and
         substr(code,1,3) = 'MBL' and
         sale_way != '41';
         
   ls_debug := 'select sum(qty) into ln_qty_mon_xs_ls false!';
   select nvl(sum(qty),0) into ln_qty_mon_xs_ls
   from report_date_company
   where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
         report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and
         substr(code,1,3) = 'MBL' and
         sale_way = '41';                  
                  
   ls_debug := 'insert into conc_sales_mobile_date false!';
   insert into conc_sales_mobile_date values
   (ld_date,'批发',ln_qty_date_xs_pf,ln_qty_mon_xs_pf);
   commit;
   
   insert into conc_sales_mobile_date values
   (ld_date,'零售',ln_qty_date_xs_ls,ln_qty_mon_xs_ls);    
   commit;
   
   --销售渠道按区域统计conc_sales_mobile_mode
   ls_debug := 'Open c_company False!';
   open c_company;
   loop
      ls_company := '';
      ls_debug := 'Fetch c_company False!';
      FETCH c_company into ls_company,ls_company_name;
      EXIT WHEN c_company%NOTFOUND;   
      ls_debug := 'select sum(qty) into ln_qty_company_date_xs_pf false!';
      select nvl(sum(qty),0) into ln_qty_company_date_xs_pf
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            substr(code,1,3) = 'MBL' and
            sale_way != '41' and
            company = ls_company;
         
      ls_debug := 'select sum(qty) into ln_qty_company_date_gs_xs_ls false!';
      select nvl(sum(qty),0) into ln_qty_company_date_xs_ls
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            substr(code,1,3) = 'MBL' and
            sale_way = '41' and
            company = ls_company; 
            
      ls_debug := 'insert into conc_sales_mobile_mode False!';
      insert into conc_sales_mobile_mode values
      (ld_date,ls_company_name,ln_qty_company_date_xs_ls,ln_qty_company_date_xs_pf,0);
      commit;  
   end loop; 
   close c_company;   
   
   --日报移动代放号量conc_sales_sim_date
   ls_debug := 'insert into conc_sales_sim_date false!';
   insert into conc_sales_sim_date values
   (ld_date,ln_qty_date_fh,ln_qty_mon_fh);
   commit;
   
   --网络商按区域统计conc_sales_sim_com
   ls_debug := 'Open c_sim_detail False!';
   open c_sim_detail;
   loop
      ls_company := '';
      ls_code := '';
      ln_sim_qty := 0;
      ln_sim_zy := 0;
      ln_sim_lt := 0;
      ln_sim_yd := 0;            
      ls_debug := 'Fetch c_sim_detail False!';
      FETCH c_sim_detail into ls_company,ls_code,ln_sim_qty;
      EXIT WHEN c_sim_detail%NOTFOUND;
      if ls_code = 'M_OPEN' then
         ln_sim_zy := ln_sim_qty;
      elsif ls_code = 'D_OPEN_G' then
         ln_sim_yd := ln_sim_qty;
      elsif ls_code = 'D_OPEN_U' then
         ln_sim_lt := ln_sim_qty;
      end if;
      
      begin
        select mobile into ln_temp
        from conc_sales_sim_com
        where report_date = ld_date and
              area = ls_company;
        ls_flag := 'Y';
      exception when others then
        ls_flag := 'N';
      end;
      
      if ls_flag = 'N' then
         ls_debug := 'Insert into conc_sales_sim_com False!';
         insert into conc_sales_sim_com values
         (ld_date,ls_company,ln_sim_yd,ln_sim_lt,ln_sim_zy);
         commit;
      else
         if ls_code = 'M_OPEN' then
            update conc_sales_sim_com
            set cm = ln_sim_zy
            where report_date = ld_date and
                  area = ls_company;
            commit;
         elsif ls_code = 'D_OPEN_G' then
            update conc_sales_sim_com
            set mobile = ln_sim_yd
            where report_date = ld_date and
                  area = ls_company;
            commit;            
         elsif ls_code = 'D_OPEN_U' then
            update conc_sales_sim_com
            set unicom = ln_sim_lt
            where report_date = ld_date and
                  area = ls_company;
            commit;            
         end if;                
      end if;
   end loop; 
   close c_sim_detail;
   
   update conc_sales_sim_com
   set area = '东莞公司'
   where area = 'DG';
   commit;
   
   update conc_sales_sim_com
   set area = '广州公司'
   where area = 'GZ';
   commit;
   
   update conc_sales_sim_com
   set area = '深圳公司'
   where area = 'SZ';
   commit;
   
   update conc_sales_sim_com
   set area = '中山公司'
   where area = 'ZS';
   commit;
   
   update conc_sales_sim_com
   set area = '珠海公司'
   where area = 'ZH';
   commit;
   
   update conc_sales_sim_com
   set area = '惠州公司'
   where area = 'HZ';
   commit;   
   
   update conc_sales_sim_com
   set area = '佛山公司'
   where area = 'FS';
   commit;   
   
   update conc_sales_sim_com
   set area = '顺德公司'
   where area = 'SD';
   commit;         
   
   --传呼业务按区域统计conc_fee_prod_pager
   ls_debug := 'Open c_company False!';
   open c_company;
   loop
      ls_company := '';
      ls_debug := 'Fetch c_company False!';
      FETCH c_company into ls_company,ls_company_name;
      EXIT WHEN c_company%NOTFOUND;   
      ls_debug := 'select sum(amount) into ln_pager_open_amount false!';
      select nvl(sum(amount),0) into ln_pager_open_amount
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            (code = 'P_OPEN' or code = 'W_OPEN') and
            company = ls_company;
         
      ls_debug := 'select sum(qty) into ln_pager_tf_amount false!';
      select nvl(sum(amount),0) into ln_pager_tf_amount
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code = '12' and
            code_type = 'P' and
            company = ls_company; 
            
      ls_debug := 'select sum(qty) into ln_pager_other_amount false!';
      select nvl(sum(amount),0) into ln_pager_other_amount
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            (code <> 'P_OPEN' and code <> 'W_OPEN' and code <> '12') and
            code_type = 'P' and
            company = ls_company; 
            
      ls_debug := 'insert into conc_fee_prod_pager False!';
      insert into conc_fee_prod_pager values
      (ld_date,ls_company_name,ln_pager_open_amount,ln_pager_tf_amount,ln_pager_other_amount);
      commit;  
   end loop; 
   close c_company;   
   
   --卡类产品按区域统计conc_fee_prod_card
   ls_debug := 'Open c_company False!';
   open c_company;
   loop
      ls_company := '';
      ls_debug := 'Fetch c_company False!';
      FETCH c_company into ls_company,ls_company_name;
      EXIT WHEN c_company%NOTFOUND;   
      ls_debug := 'select sum(amount) into ln_amount_car_cz false!';
      select nvl(sum(amount),0) into ln_amount_car_cz
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            substr(code,1,3) in ('CML','C07','SIM') and
            company = ls_company;
         
      ls_debug := 'select sum(amount) into ln_amount_car_sw false!';
      select nvl(sum(amount),0) into ln_amount_car_sw
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            substr(code,1,3) = 'CIW' and
            company = ls_company; 
            
      ls_debug := 'select sum(amount) into ln_amount_car_dh false!';
      select nvl(sum(amount),0) into ln_amount_car_dh
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            substr(code,1,3) in ('CIC','C20','C30','CIP') and
            company = ls_company; 
            
      ls_debug := 'select sum(amount) into ln_amount_car_qt false!';
      select nvl(sum(amount),0) into ln_amount_car_qt
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            substr(code,1,3) in ('') and
            company = ls_company;            
            
      ls_debug := 'insert into conc_fee_prod_card False!';
      insert into conc_fee_prod_card values
      (ld_date,ls_company_name,ln_amount_car_cz,ln_amount_car_sw,ln_amount_car_dh,ln_amount_car_qt);
      commit;  
   end loop; 
   close c_company;   
   
   --移动业务按区域统计conc_fee_prod_gsm
   ls_debug := 'Open c_company False!';
   open c_company;
   loop
      ls_company := '';
      ls_debug := 'Fetch c_company False!';
      FETCH c_company into ls_company,ls_company_name;
      EXIT WHEN c_company%NOTFOUND;   
      ls_debug := 'select sum(amount) into ln_gsm_open_amount false!';
      select nvl(sum(amount),0) into ln_gsm_open_amount
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            (code = 'D_OPEN_G' or code = 'M_OPEN' or code = 'D_OPEN_U') and
            company = ls_company;
         
      ls_debug := 'select sum(qty) into ln_gsm_hf_amount false!';
      select nvl(sum(amount),0) into ln_gsm_hf_amount
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
--            code != 'M_OPEN' and
            code_type = 'M' and
            company = ls_company; 
            
      ln_gsm_other_amount := 0;
            
      ls_debug := 'insert into conc_fee_prod_gsm False!';
      insert into conc_fee_prod_gsm values
      (ld_date,ls_company_name,ln_gsm_open_amount,ln_gsm_hf_amount,ln_gsm_other_amount);
      commit;  
   end loop; 
   close c_company;   
      
   --按日期、区域、销售渠道及产口统计conc_fee_date
   ls_debug := 'Open c_company False!';
   open c_company;
   loop
      ls_company := '';
      ls_debug := 'Fetch c_company False!';
      FETCH c_company into ls_company,ls_company_name;
      EXIT WHEN c_company%NOTFOUND;   
      ls_debug := 'select sum(amount) into ln_amount_ch false!';
      select nvl(sum(amount),0) into ln_amount_ch
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'P' and
            company = ls_company;
            
      ls_debug := 'select sum(amount) into ln_amount_ch_mon false!';
      select nvl(sum(amount),0) into ln_amount_ch_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and     
            code_type = 'P' and
            company = ls_company;            
            
      ls_debug := 'select sum(amount) into ln_amount_yd_ls false!';
      select nvl(sum(amount),0) into ln_amount_yd_ls
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            (code_type = 'M' or (code_type = 'D' and sale_way = '41')) and
            company = ls_company;           
            
      ls_debug := 'select sum(amount) into ln_amount_yd_pf false!';
      select nvl(sum(amount),0) into ln_amount_yd_pf
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            (code_type = 'D' and sale_way != '41') and
            company = ls_company;                       
            
      ls_debug := 'select sum(amount) into ln_amount_yd_ls_mon false!';
      select nvl(sum(amount),0) into ln_amount_yd_ls_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            (code_type = 'M' or (code_type = 'D' and sale_way = '41')) and
            company = ls_company;   
            
      ls_debug := 'select sum(amount) into ln_amount_yd_pf_mon false!';
      select nvl(sum(amount),0) into ln_amount_yd_pf_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            (code_type = 'D' and sale_way != '41') and
            company = ls_company;                                                     
         
      ls_debug := 'select sum(amount) into ln_amount_kl_pf false!';
      select nvl(sum(amount),0) into ln_amount_kl_pf
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way != '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'CAR') and
            company = ls_company;
            
      ls_debug := 'select sum(amount) into ln_amount_kl_pf_mon false!';
      select nvl(sum(amount),0) into ln_amount_kl_pf_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way != '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'CAR') and
            company = ls_company;            
            
      ls_debug := 'select sum(amount) into ln_amount_kl_ls false!';
      select nvl(sum(amount),0) into ln_amount_kl_ls
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way = '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'CAR') and
            company = ls_company;     
            
      ls_debug := 'select sum(amount) into ln_amount_kl_ls_mon false!';
      select nvl(sum(amount),0) into ln_amount_kl_ls_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way = '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'CAR') and
            company = ls_company;                               
            
      ls_debug := 'select sum(amount) into ln_amount_pj_pf false!';
      select nvl(sum(amount),0) into ln_amount_pj_pf
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way != '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'FIT') and
            company = ls_company;
            
      ls_debug := 'select sum(amount) into ln_amount_pj_pf_mon false!';
      select nvl(sum(amount),0) into ln_amount_pj_pf_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way != '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'FIT') and
            company = ls_company;            
            
      ls_debug := 'select sum(amount) into ln_amount_pj_ls false!';
      select nvl(sum(amount),0) into ln_amount_pj_ls
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way = '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'FIT') and
            company = ls_company;   
            
      ls_debug := 'select sum(amount) into ln_amount_pj_ls_mon false!';
      select nvl(sum(amount),0) into ln_amount_pj_ls_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way = '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'FIT') and
            company = ls_company;                                 
            
      ls_debug := 'select sum(amount) into ln_amount_qt_pf false!';
      select nvl(sum(amount),0) into ln_amount_qt_pf
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way != '41' and            
            (substr(code,1,3) in (select prod_id from report_acc_product where included = 'ELS') 
            or substr(code,1,3) not in (select prod_id from report_acc_product)) and
            company = ls_company;  
            
      ls_debug := 'select sum(amount) into ln_amount_qt_pf_mon false!';
      select nvl(sum(amount),0) into ln_amount_qt_pf_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way != '41' and
            (substr(code,1,3) in (select prod_id from report_acc_product where included = 'ELS')
            or substr(code,1,3) not in (select prod_id from report_acc_product)) and
            company = ls_company;                        
            
      ls_debug := 'select sum(amount) into ln_amount_qt_ls false!';
      select nvl(sum(amount),0) into ln_amount_qt_ls
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way = '41' and            
            (substr(code,1,3) in (select prod_id from report_acc_product where included = 'ELS')
            or substr(code,1,3) not in (select prod_id from report_acc_product)) and
            company = ls_company;   
            
      ls_debug := 'select sum(amount) into ln_amount_qt_ls_mon false!';
      select nvl(sum(amount),0) into ln_amount_qt_ls_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way = '41' and
            (substr(code,1,3) in (select prod_id from report_acc_product where included = 'ELS') 
            or substr(code,1,3) not in (select prod_id from report_acc_product)) and
            company = ls_company;                                   
                      
      ls_debug := 'select sum(amount) into ln_amount_sj_pf false!';
      select nvl(sum(amount),0) into ln_amount_sj_pf
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way != '41' and             
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'MBL') and
            company = ls_company;  
            
      ls_debug := 'select sum(amount) into ln_amount_sj_pf_mon false!';
      select nvl(sum(amount),0) into ln_amount_sj_pf_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way != '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'MBL') and
            company = ls_company;                          
            
      ls_debug := 'select sum(amount) into ln_amount_sj_ls false!';
      select nvl(sum(amount),0) into ln_amount_sj_ls
      from report_date_company
      where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
            report_date < to_date(ls_e_date,'yyyy.mm.dd') and
            code_type = 'A' and
            sale_way = '41' and             
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'MBL') and
            company = ls_company;  
            
      ls_debug := 'select sum(amount) into ln_amount_sj_ls_mon false!';
      select nvl(sum(amount),0) into ln_amount_sj_ls_mon
      from report_date_company
      where report_date >= trunc(to_date(ls_b_date,'yyyy.mm.dd'),'mm') and
            report_date < add_months(trunc(to_date(ls_e_date,'yyyy.mm.dd'),'mm'),1) and   
            code_type = 'A' and
            sale_way = '41' and
            substr(code,1,3) in (select prod_id from report_acc_product where included = 'MBL') and
            company = ls_company;                                                       
            
      ls_debug := 'insert into conc_fee_date False!';
      insert into conc_fee_date values
      (ld_date,ls_company_name,'零售','传呼',ln_amount_ch,ln_amount_ch_mon);
      insert into conc_fee_date values
      (ld_date,ls_company_name,'零售','移动',ln_amount_yd_ls,ln_amount_yd_ls_mon);  
            insert into conc_fee_date values
      (ld_date,ls_company_name,'批发','移动',ln_amount_yd_pf,ln_amount_yd_pf_mon);  
      insert into conc_fee_date values    
      (ld_date,ls_company_name,'零售','卡类',ln_amount_kl_ls,ln_amount_kl_ls_mon);
      insert into conc_fee_date values
      (ld_date,ls_company_name,'批发','卡类',ln_amount_kl_pf,ln_amount_kl_pf_mon);
      insert into conc_fee_date values
      (ld_date,ls_company_name,'零售','配件',ln_amount_pj_ls,ln_amount_pj_ls_mon);      
      insert into conc_fee_date values
      (ld_date,ls_company_name,'批发','配件',ln_amount_pj_pf,ln_amount_pj_pf_mon);
      insert into conc_fee_date values
      (ld_date,ls_company_name,'零售','其它',ln_amount_qt_ls,ln_amount_qt_ls_mon);      
      insert into conc_fee_date values
      (ld_date,ls_company_name,'批发','其它',ln_amount_qt_pf,ln_amount_qt_pf_mon);
      insert into conc_fee_date values
      (ld_date,ls_company_name,'零售','手机',ln_amount_sj_ls,ln_amount_sj_ls_mon);      
      insert into conc_fee_date values
      (ld_date,ls_company_name,'批发','手机',ln_amount_sj_pf,ln_amount_sj_pf_mon);      
      commit;  
   end loop; 
   close c_company;   
        
   ai_respcode := 0;
   as_resptext := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/