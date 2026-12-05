-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--形成最终营业日报表
--依赖的表 bp_daily_report1,bp_daily_report2,bp_daily_report3
--CREATE BY KEVIN 98.06.30
--LAST MODIFY BY KEVIN 98.06.30
CREATE OR REPLACE PROCEDURE sp_gen_daily_report (
   v_site      IN   VARCHAR2,
   v_coin_type IN   VARCHAR2,
   v_err_code  OUT  NUMBER,
   v_err_msg   OUT  VARCHAR2
) IS
  ld_row_id     NUMBER;
  ls_descript   VARCHAR2(60);
  ls_memo       VARCHAR2(100);
  ls_flag       VARCHAR2(2);
  item_flag     VARCHAR2(3);
  ld_col_id     NUMBER;
  ld_col        NUMBER;
  ld_disc       NUMBER;
  ld_u_fee      NUMBER;
  ld_qty        NUMBER;
  ld_amount     NUMBER;
  i             NUMBER :=1;
  ls_err_code   NUMBER(10);
  ls_err_msg    VARCHAR2(100);

  CURSOR C_ITEM  IS 
    Select row_id,descript,memo,flag,item_flag From bp_daily_report3 where tran_site=v_site
      and currency=v_coin_type ORDER BY row_id;
  CURSOR C_DISC IS 
    Select col_id,pay_disc From bp_daily_report2 where tran_site=v_site
       and currency=v_coin_type ORDER BY pay_disc DESC;
  CURSOR C_FEE IS 
    Select unit_fee,qty,amount,col_id From bp_daily_report1 where tran_site=v_site
       and currency=v_coin_type and row_id=ld_row_id;
BEGIN
    OPEN C_ITEM;
    LOOP
       FETCH C_ITEM INTO ld_row_id,ls_descript,ls_memo,ls_flag,item_flag;
       EXIT WHEN C_ITEM%NOTFOUND;
       ls_err_msg :='insert into bp_daily_report fail';
       if ls_descript='落柯费' then
          insert into bp_daily_report(item_no,item,tran_site,currency,memo,flag,item_flag)
          values(ld_row_id,null,v_site,v_coin_type,ls_memo,ls_flag,item_flag);
       else
          insert into bp_daily_report(item_no,item,tran_site,currency,memo,flag,item_flag)
          values(ld_row_id,ls_descript,v_site,v_coin_type,ls_memo,ls_flag,item_flag);
       end if;
       OPEN C_FEE;
       LOOP
         FETCH C_FEE INTO ld_u_fee,ld_qty,ld_amount,ld_col_id;
         EXIT WHEN C_FEE%NOTFOUND;
         OPEN C_DISC;
         LOOP
            FETCH C_DISC INTO ld_col,ld_disc;
            EXIT WHEN C_DISC%NOTFOUND;
            if ld_col=ld_col_id then
               EXIT;
            else
               i :=i+1;
            end if;
         END LOOP;
         CLOSE C_DISC;
         if i=1 and ld_disc<>0 then
            ls_err_msg :='UPDATE bp_daily_report SET i=1 fail';
            UPDATE bp_daily_report SET unit_fee=ld_u_fee,qty=ld_qty,amount=ld_amount
            WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         elsif i=2 and ld_disc<>0 then
            ls_err_msg :='UPDATE bp_daily_report SET i=2 fail';
            UPDATE bp_daily_report SET qty1=ld_qty,amount1=ld_amount
            WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         elsif i=3 and ld_disc<>0 then
            ls_err_msg :='UPDATE bp_daily_report SET i=3 fail';
            UPDATE bp_daily_report SET qty2=ld_qty,amount2=ld_amount
            WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         elsif i=4 and ld_disc<>0 then
            ls_err_msg :='UPDATE bp_daily_report SET i=4 fail';
            UPDATE bp_daily_report SET qty3=ld_qty,amount3=ld_amount
            WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         elsif i=5 and ld_disc<>0 then
            ls_err_msg :='UPDATE bp_daily_report SET i=5 fail';
            UPDATE bp_daily_report SET qty4=ld_qty,amount4=ld_amount
            WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         elsif i=6 and ld_disc<>0 then
            ls_err_msg :='UPDATE bp_daily_report SET i=6 fail';
            UPDATE bp_daily_report SET qty5=ld_qty,amount5=ld_amount
            WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         elsif i=7 and ld_disc<>0 then
            ls_err_msg :='UPDATE bp_daily_report SET i=7 fail';
            UPDATE bp_daily_report SET qty6=ld_qty,amount6=ld_amount
            WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         elsif ld_disc=0 then
           ls_err_msg :='UPDATE bp_daily_report SET i=8 fail';
           UPDATE bp_daily_report SET qty7=ld_qty,amount7=ld_amount
           WHERE item_no=ld_row_id and tran_site=v_site and currency=v_coin_type;  
         end if;
         i :=1;
       END LOOP;
       CLOSE C_FEE;
       i :=1;
    END LOOP;
    CLOSE C_ITEM;
    COMMIT;
    v_err_code :=0;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK;
    ls_err_code :=SQLCODE;
    v_err_code :=ls_err_code;
    v_err_msg  :=ls_err_msg;
END;
/