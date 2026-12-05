-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--gsm深圳营业日报总表
--create by kevin    1998.03.11
--last modify by kevi 98.06.17
--v_site  :tran_site  v_b_date   :report begin date v_e_date :report end date
--心得  PB中传日期类型过来，SP往往出错不运行，办法为传VARCHAR2过来，TO_date转换

CREATE OR REPLACE PROCEDURE sp_gsm_daily_all (
   v_site      IN VARCHAR2,                             --default '1ZL'
   v_b_date    IN VARCHAR2,
   v_e_date    IN VARCHAR2)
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
  ll_row_c         NUMBER;
  l_con            NUMBER;
  item_flag        BOOLEAN;
  del_row_flag     VARCHAR2(1) :='N';
  item_no          NUMBER :=1;
  item_flag_no     NUMBER :=1;
  ls_err_msg       VARCHAR2(100);
  li_row           NUMBER;

CURSOR C_FEE_TYPE IS
        Select code,descript,report_sort From data_dict Where type='GSM_F_TYPE'
        ORDER BY report_sort;
CURSOR C_MOBILE_PRICE IS
        Select descript,model_code From model Where model_type='M' and
        report_sort IS NOT NULL;
CURSOR C_MODEL_CODE IS
       Select model_code From sim GROUP BY model_code;
CURSOR C_MONTH_FEE IS
       Select count(r.receipt_no),sum(fee),sum(disc_fee),receipt_date from gsm_report_temp r,receipt_det d
       Where r.receipt_no=d.receipt_no and r.tran_site is null
       and receipt_date is not null and fee_type NOT IN ('98','05','06','14')
       GROUP BY RECEIPT_DATE ORDER BY receipt_date ASC;
BEGIN
   begin
      select count(*) into li_row from gsm_report_temp;
      if li_row>0 then
         delete from gsm_report_temp;
         commit;
      end if;
   exception when NO_DATA_FOUND THEN
      li_row:=0;
   end;
   
   ls_err_msg :='Insert into gsm_report_temp select receipt_no,cust_id fail';
   Insert into gsm_report_temp (receipt_no,cust_id,amount,tran_date)
       select receipt_no,cust_id,amount,tran_date From receipt
       where pay_type!='A'
             and flag='C'
             and tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and tran_date<=To_date(v_e_date,'yyyy.mm.dd');
COMMIT;
OPEN C_FEE_TYPE;
LOOP
   FETCH C_FEE_TYPE INTO ls_fee_type,ls_fee_desc,ls_report_sort;
   EXIT WHEN C_FEE_TYPE%NOTFOUND;
   item_flag :=True;

   report_type :=SUBSTR(ls_report_sort,1,1);
   If report_type != report_flag Then
      if del_row_flag='Y' and report_flag != '0' then
         ls_err_msg :='delete from gsm_report_daily fail';
         DELETE FROM gsm_report_daily WHERE flag=report_flag AND tran_site='1ZL';
      end if;
      ls_err_msg := 'select descript from data_dict fail';
      Select descript Into ls_report_desc From data_dict
      Where type='GSM_R_SORT' and code=report_type;
      ls_err_msg :='insert into ..daily 一.. fail';
      INSERT INTO gsm_report_daily(item,flag,tran_site,item_no,report_date)
         VALUES(ls_report_desc,report_type,v_site,item_flag_no,v_b_date) ;
         report_flag :=report_type;
         del_row_flag :='Y';
         item_flag_no :=item_flag_no + 1;
   End if;
   IF ls_fee_type='01' THEN
      OPEN C_MOBILE_PRICE;
      LOOP
      BEGIN
         FETCH C_MOBILE_PRICE INTO ls_model_desc,ls_model_code;
         EXIT WHEN C_MOBILE_PRICE%NOTFOUND;
         Select count(r.receipt_no),d.unit_fee,sum(d.fee)
         Into   li_qty1,ld_unit_fee1,ld_fee1
         From   gsm_report_temp r,receipt_det d,gsm_cust g,mobile m
         Where  r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and g.serial_no=m.serial_no
                and d.fee_type=ls_fee_type
                and r.tran_site is null
                and m.model_code = ls_model_code
                and r.tran_date >= To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date <= To_date(v_e_date,'yyyy.mm.dd')
         GROUP BY d.unit_fee;
         if li_qty1 != 0 then
            Select count(r.receipt_no),sum(d.disc_fee)
            Into   li_qty2,ld_fee2
            From   gsm_report_temp r,receipt_det d,gsm_cust g,mobile m
            Where  r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and g.serial_no=m.serial_no
                and d.fee_type=ls_fee_type
                and r.tran_site is null
                and m.model_code = ls_model_code
                and d.disc_fee !=0 and d.fee !=0
                and r.tran_date >= To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date <= To_date(v_e_date,'yyyy.mm.dd') ;
            Select count(r.receipt_no),sum(disc_fee)
            Into   li_qty3,ld_fee3
            From   gsm_report_temp r,receipt_det d,gsm_cust g,mobile m
            Where  r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and g.serial_no=m.serial_no
                and d.fee_type=ls_fee_type
                and r.tran_site is null
                and m.model_code = ls_model_code
                and d.disc_fee !=0 and d.fee = 0
                and r.tran_date >= To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date <= To_date(v_e_date,'yyyy.mm.dd') ;
           ls_err_msg := 'insert into ..daily fee_type=01 fail';
           INSERT INTO gsm_report_daily(item,unit_fee,qty,amount,sub_qty,sub_fee,free_qty,
                  free_fee,flag,tran_site,item_no,report_date)
           VALUES (ls_model_desc,ld_unit_fee1,li_qty1,ld_fee1,li_qty2,ld_fee2,li_qty3,
                   ld_fee3,report_type,v_site,item_flag_no,v_b_date);
           li_qty1 := 0;
           del_row_flag :='N';
           item_flag_no :=item_flag_no + 1;
         end if;
        EXCEPTION WHEN NO_DATA_FOUND THEN
             l_con :=1;
        END;
      END LOOP;
      CLOSE C_MOBILE_PRICE;
      ELSIF ls_fee_type='07' THEN                --检测费
        BEGIN
             select count(r.receipt_no),d.unit_fee,sum(d.fee)
             into li_qty1,ld_unit_fee1,ld_fee1
             from gsm_report_temp r,receipt_det d
             where r.receipt_no=d.receipt_no
             and r.tran_site is null
             and d.fee_type=ls_fee_type
             and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd')
             group by d.unit_fee;
             if li_qty1!=0 then
                select count(r.receipt_no),SUM(d.disc_fee)
                into li_qty2,ld_fee2
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type=ls_fee_type
                and d.disc_fee!=0
                and d.fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                select count(r.receipt_no),sum(d.disc_fee)
                into li_qty3,ld_fee3
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type=ls_fee_type
                and d.fee=0 and d.disc_fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
               ls_err_msg := 'insert into ..daily fee_type=07 fail';

                INSERT INTO gsm_report_daily(item,unit_fee,qty,amount,sub_qty,sub_fee,
                                             free_qty,free_fee,flag,tran_site,item_no,report_date)
                VALUES(ls_fee_desc,ld_unit_fee1,li_qty1,ld_fee1,
                       li_qty2,ld_fee2,li_qty3,ld_fee3,report_type,v_site,item_flag_no,v_b_date);
                del_row_flag :='N';
                li_qty1 :=0;
                item_flag_no :=item_flag_no + 1;
             end if;
        EXCEPTION WHEN NO_DATA_FOUND THEN
             l_con :=1;
        END;
       ELSIF (ls_fee_type='04') or (ls_fee_type='11') THEN                  --SIM 卡费,补SIM卡
             OPEN C_MODEL_CODE;
             LOOP
             BEGIN
             FETCH C_MODEL_CODE INTO ls_model_code;
             EXIT WHEN C_MODEL_CODE%NOTFOUND;
             select count(r.receipt_no),d.unit_fee,sum(d.fee)
             into li_qty1,ld_unit_fee1,ld_fee1
             from gsm_report_temp r,receipt_det d,gsm_cust g,sim m
             where r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
             and m.sim_id=g.sim_id
             and r.tran_site is null
             and d.fee_type=ls_fee_type
             and m.model_code=ls_model_code                 --sim139302 ..
             and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd')
             group by d.unit_fee;
             if li_qty1!=0 then
                select NVL(count(r.receipt_no),0),SUM(d.disc_fee)
                into li_qty2,ld_fee2
                from gsm_report_temp r,receipt_det d,gsm_cust g,sim m
                where r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and r.tran_site is null
                and m.sim_id=g.sim_id
                and d.fee_type=ls_fee_type
                and m.model_code=ls_model_code
                and d.disc_fee!=0
                and d.fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                select count(r.receipt_no),sum(d.disc_fee)
                into li_qty3,ld_fee3
                from gsm_report_temp r,receipt_det d,gsm_cust g,sim m
                where r.receipt_no=d.receipt_no and r.cust_id=g.cust_id
                and m.sim_id=g.sim_id
                and r.tran_site is null
                and d.fee_type=ls_fee_type
                and m.model_code=ls_model_code
                and d.fee=0 and d.disc_fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                ls_err_msg := 'insert into ..daily fee_type=04 or 11 fail';
                if ls_fee_type='11' and item_flag then
                   INSERT INTO gsm_report_daily(item,flag,tran_site,item_no,report_date)
                   VALUES(to_char(item_no)||'.'||ls_fee_desc,report_type,v_site,item_flag_no,v_b_date);
                   item_flag:=false;
                   item_no := item_no + 1;
                   item_flag_no :=item_flag_no + 1;
                end if;
                INSERT INTO gsm_report_daily(item,unit_fee,qty,amount,sub_qty,sub_fee,
                                             free_qty,free_fee,flag,tran_site,item_no,report_date)
                VALUES(ls_model_code,ld_unit_fee1,li_qty1,ld_fee1,
                       li_qty2,ld_fee2,li_qty3,ld_fee3,report_type,v_site,item_flag_no,v_b_date);
                del_row_flag :='N';
                li_qty1 :=0;
                item_flag_no :=item_flag_no + 1;
             end if;
            EXCEPTION WHEN NO_DATA_FOUND THEN
                l_con :=1;
            END;
           END LOOP;
           CLOSE C_MODEL_CODE;
     ELSIF ls_fee_type='02' THEN             --初装费
         BEGIN
             select count(r.receipt_no),d.unit_fee,sum(d.fee)
             into li_qty1,ld_unit_fee1,ld_fee1
             from gsm_report_temp r,receipt_det d
             where r.receipt_no=d.receipt_no
             and r.tran_site is null
             and d.fee_type='02'
             and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd')
             group by d.unit_fee;
             if li_qty1!=0 then
                select count(r.receipt_no),SUM(d.disc_fee)
                into li_qty2,ld_fee2
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type='02'
                and d.disc_fee!=0
                and d.fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                select count(r.receipt_no),sum(d.disc_fee)
                into li_qty3,ld_fee3
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and d.fee_type='02'
                and r.tran_site is null
                and d.fee=0 and d.disc_fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                ls_err_msg := 'insert into ..daily fee_type=02 fail';

                INSERT INTO gsm_report_daily(item,unit_fee,qty,amount,sub_qty,sub_fee,
                                             free_qty,free_fee,flag,tran_site,item_no,report_date)
                VALUES(ls_fee_desc,ld_unit_fee1,li_qty1,ld_fee1,
                       li_qty2,ld_fee2,li_qty3,ld_fee3,report_type,v_site,item_flag_no,v_b_date);
                del_row_flag :='N';
                item_flag_no :=item_flag_no + 1;
                li_qty1 :=0;
             end if;
           EXCEPTION WHEN NO_DATA_FOUND THEN
             l_con :=1;
           END;                     
       ELSIF ls_fee_type='05' THEN    --年无委费
         BEGIN
             select count(r.receipt_no),d.unit_fee,sum(d.fee)
             into li_qty1,ld_unit_fee1,ld_fee1
             from gsm_report_temp r,receipt_det d
             where r.receipt_no=d.receipt_no
             and r.tran_site is null
             and d.fee_type='05'
             and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd')
             group by d.unit_fee;
             if li_qty1!=0 then
                select count(r.receipt_no),SUM(d.disc_fee)
                into li_qty2,ld_fee2
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type='05'
                and d.disc_fee!=0
                and d.fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                select count(r.receipt_no),sum(d.disc_fee)
                into li_qty3,ld_fee3
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type='05'
                and d.fee=0 and d.disc_fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
               ls_err_msg := 'insert into ..daily fee_type=05 fail';

                INSERT INTO gsm_report_daily(item,unit_fee,qty,amount,sub_qty,sub_fee,
                                             free_qty,free_fee,flag,tran_site,item_no,report_date)
                VALUES(ls_fee_desc,ld_unit_fee1,li_qty1,ld_fee1,
                       li_qty2,ld_fee2,li_qty3,ld_fee3,report_type,v_site,item_flag_no,v_b_date);
                item_flag_no :=item_flag_no + 1;
                del_row_flag :='N';
                li_qty1 :=0;
            end if ;
            EXCEPTION WHEN NO_DATA_FOUND THEN
               l_con :=1;
            END;
       ELSIF ls_fee_type='61' THEN  --选号费  都不需要单价
         BEGIN
             select count(r.receipt_no),sum(d.fee)
             into li_qty1,ld_fee1
             from gsm_report_temp r,receipt_det d
             where r.receipt_no=d.receipt_no
             and r.tran_site is null
             and d.fee_type=ls_fee_type
             and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
             --group by d.unit_fee;
             if li_qty1!=0 then
                select count(r.receipt_no),SUM(d.disc_fee)
                into li_qty2,ld_fee2
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type=ls_fee_type
                and d.disc_fee!=0
                and d.fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                select count(r.receipt_no),sum(d.disc_fee)
                into li_qty3,ld_fee3
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type=ls_fee_type
                and d.fee=0 and d.disc_fee !=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                ls_err_msg := 'insert into ..daily fee_type=61  fail';
                INSERT INTO gsm_report_daily(item,qty,amount,sub_qty,sub_fee,
                                             free_qty,free_fee,flag,tran_site,item_no,report_date)
                VALUES(ls_fee_desc,li_qty1,ld_fee1,
                       li_qty2,ld_fee2,li_qty3,ld_fee3,report_type,v_site,item_flag_no,v_b_date);
                item_flag_no :=item_flag_no + 1;
                del_row_flag :='N';
                li_qty1 :=0;
             end if;
            EXCEPTION WHEN NO_DATA_FOUND THEN
               l_con :=1;
            END;
       ELSIF ls_fee_type='AA'  THEN           --表示话费
             OPEN C_MONTH_FEE;
             LOOP
             BEGIN
             FETCH C_MONTH_FEE INTO li_qty1,ld_fee1,ld_fee2,u_date;
             EXIT WHEN C_MONTH_FEE%NOTFOUND;
                ls_err_msg := 'insert into ..daily fee_type=AA fail';

                INSERT INTO gsm_report_daily(item,amount,qty,sub_fee,flag,tran_site,item_no,report_date)
                VALUES(TO_CHAR(u_date,'yyyy.mm'),ld_fee1,li_qty1,ld_fee2,report_type,v_site,item_flag_no,v_b_date);
                item_flag_no :=item_flag_no + 1;
                del_row_flag :='N';
                li_qty1 :=0;
            EXCEPTION WHEN NO_DATA_FOUND THEN
                l_con :=1;
            END;
            END LOOP;
            CLOSE C_MONTH_FEE;
       ELSIF (ls_fee_type='72') OR (ls_fee_type='73') OR (ls_fee_type='98') OR (ls_fee_type='26') THEN  -- 余额和扣上次余额 add in 98.07.06
        BEGIN

             select count(r.receipt_no),sum(d.fee)
             into li_qty1,ld_fee1
             from gsm_report_temp r,receipt_det d
             where r.receipt_no=d.receipt_no
             and r.tran_site is null
             and d.fee_type=ls_fee_type
             and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
             --group by d.unit_fee;
             if li_qty1!=0 then
                select count(r.receipt_no),SUM(d.disc_fee)
                into li_qty2,ld_fee2
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type=ls_fee_type
                and d.disc_fee!=0  and d.fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                select count(r.receipt_no),sum(d.disc_fee)
                into li_qty3,ld_fee3
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and d.fee_type=ls_fee_type
                and r.tran_site is null
                and d.fee=0 and d.disc_fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                ls_err_msg := 'insert into ..daily fail'||ls_fee_type;
 
                INSERT INTO gsm_report_daily(item,qty,amount,sub_qty,sub_fee,
                                             free_qty,free_fee,flag,tran_site,item_no,report_date)
                VALUES(to_char(item_no)||'.'||ls_fee_desc,li_qty1,ld_fee1,
                       li_qty2,ld_fee2,li_qty3,ld_fee3,report_type,v_site,item_flag_no,v_b_date);
                item_no := item_no + 1;
                item_flag_no :=item_flag_no + 1;
                del_row_flag :='N';
                li_qty1:=0;
             end if ;
       EXCEPTION WHEN NO_DATA_FOUND THEN
                l_con :=1;
       END;
       ELSE       -- '14','15','17','19','25' ,'10'         异动费
        BEGIN
             select count(r.receipt_no),d.unit_fee,sum(d.fee)
             into li_qty1,ld_unit_fee1,ld_fee1
             from gsm_report_temp r,receipt_det d
             where r.receipt_no=d.receipt_no
             and r.tran_site is null
             and d.fee_type=ls_fee_type
             and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
             and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd')
             group by d.unit_fee;
             if li_qty1!=0 then
                select count(r.receipt_no),SUM(d.disc_fee)
                into li_qty2,ld_fee2
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and r.tran_site is null
                and d.fee_type=ls_fee_type
                and d.disc_fee!=0  and d.fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                select count(r.receipt_no),sum(d.disc_fee)
                into li_qty3,ld_fee3
                from gsm_report_temp r,receipt_det d
                where r.receipt_no=d.receipt_no
                and d.fee_type=ls_fee_type
                and r.tran_site is null
                and d.fee=0 and d.disc_fee!=0
                and r.tran_date>=To_date(v_b_date,'yyyy.mm.dd')
                and r.tran_date<=To_date(v_e_date,'yyyy.mm.dd');
                --group by d.disc_fee;
                ls_err_msg := 'insert into ..daily 异动fail';
 
                INSERT INTO gsm_report_daily(item,unit_fee,qty,amount,sub_qty,sub_fee,
                                             free_qty,free_fee,flag,tran_site,item_no,report_date)
                VALUES(to_char(item_no)||'.'||ls_fee_desc,ld_unit_fee1,li_qty1,ld_fee1,
                       li_qty2,ld_fee2,li_qty3,ld_fee3,report_type,v_site,item_flag_no,v_b_date);
                item_no := item_no + 1;
                item_flag_no :=item_flag_no + 1;
                del_row_flag :='N';
                li_qty1:=0;
             end if ;
            EXCEPTION WHEN NO_DATA_FOUND THEN
                l_con :=1;
       END;
   END IF;
END LOOP; -- 最外层LOOP完
CLOSE C_FEE_TYPE;
Delete from gsm_report_temp where tran_site is null;
Insert into debug values(sysdate,'gsm_daily_report_all successful');
COMMIT;
EXCEPTION
       WHEN OTHERS THEN
           ROLLBACK;
      l_con:=2;
      ls_err_msg :=ls_err_msg||SQLERRM;
      Delete from gsm_report_temp where tran_site is null;
      INSERT INTO debug VALUES(sysdate,ls_err_msg);
      commit;
END;
/
