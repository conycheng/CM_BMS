-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**************************************************
*--北京多种经营销售报表,所有营业点的
--create by kevin 1998.05.13
--modify by kevin 1998.06.26
--modify by kevin 98.12.14 add tran_site & opr for do their reports
*/
CREATE OR REPLACE PROCEDURE sp_acc_report
(v_b_date      IN  VARCHAR2,
 v_e_date      IN  VARCHAR2,
 v_flag        IN  VARCHAR2, 
 v_tran_site   IN  VARCHAR2,
 v_opr         IN  VARCHAR2,
 v_err_code      OUT NUMBER,
 v_err_desc      OUT VARCHAR2 )
IS 
  ls_acc_sto_id    sto_acc_tran.acc_sto_id%TYPE;
  ls_model_code    sto_acc_tran.model_code%TYPE;
  ls_model_desc    VARCHAR2(60);
  ls_serial_no     sto_acc_tran.serial_no%TYPE;
  li_qty           sto_acc_tran.qty%TYPE;
  ld_out_price     sto_acc_tran.out_price%TYPE;
  ld_in_price      NUMBER;
  ld_loss_fee      NUMBER;
  ld_all_fee       NUMBER;
  ls_com_id        acc_model.pcom_id%TYPE;
  ls_com_name      VARCHAR2(80);
  ls_err_desc      VARCHAR2(100);
  ls_tran_type     VARCHAR2(10);
  ls_tran_id       sto_acc_tran.sub_tran_type%TYPE;
  li_exception     NUMBER;
  ls_tran_site     VARCHAR2(8);
  ls_opr           VARCHAR2(8);
  ld_tran_date     DATE;


  CURSOR C_ACC IS
     Select acc_sto_id,s.model_code,serial_no,qty,out_price,a.pcom_id,s.sub_tran_type,s.location,s.opr,s.tran_date 
     From sto_acc_tran s,acc_model a
     Where s.model_code=a.model_code and flag='C' and sale_type=v_flag
           and tran_date>=TO_DATE(v_b_date,'yyyy.mm.dd') and 
               tran_date<TO_DATE(v_e_date,'yyyy.mm.dd')+1 and 
            sub_tran_type in ('41','42','43','4B','4C'); 

  CURSOR C_ACC_SITE IS
     Select acc_sto_id,s.model_code,serial_no,qty,out_price,a.pcom_id,s.sub_tran_type,s.location,s.opr,s.tran_date 
     From sto_acc_tran s,acc_model a
     Where s.model_code=a.model_code and flag='C' and sale_type=v_flag
           AND location=v_tran_site
           and tran_date>=TO_DATE(v_b_date,'yyyy.mm.dd') and 
               tran_date<TO_DATE(v_e_date,'yyyy.mm.dd')+1 and 
            sub_tran_type in ('41','42','43','4B','4C'); 

 CURSOR C_ACC_OPR IS
     Select acc_sto_id,s.model_code,serial_no,qty,out_price,a.pcom_id,s.sub_tran_type,s.location,s.opr,s.tran_date 
     From sto_acc_tran s,acc_model a
     Where s.model_code=a.model_code and flag='C' and sale_type=v_flag
           and opr=v_opr
           and tran_date>=TO_DATE(v_b_date,'yyyy.mm.dd') and 
               tran_date<TO_DATE(v_e_date,'yyyy.mm.dd')+1 and 
            sub_tran_type in ('41','42','43','4B','4C'); 
 
BEGIN
    If v_b_date='' or v_e_date='' Then
       v_err_code := -102;
       v_err_desc :='请输入起始日期';
       Return;
    End if;
    If v_flag='' Then
       v_err_code := -103;
       v_err_desc :='请选择统计类型';
       Return;
    End if;
    If v_tran_site<>'NULL' AND v_opr<>'BMS' Then  --没有必要同时这样做
       v_err_code := -101;
       v_err_desc :='营业点和营业员只能选一个做就可满足你的要求';
       Return;
    End if;
    If v_tran_site<>'NULL' AND v_opr='BMS' Then
       OPEN C_ACC_SITE;
    Elsif v_opr<>'BMS' AND v_tran_site='NULL' Then
       OPEN C_ACC_OPR;
    Elsif v_tran_site='NULL' AND v_opr='BMS' Then
       OPEN C_ACC;
    End if;
    LOOP
    
       If v_tran_site<>'NULL'  AND v_opr='BMS' Then
           --ls_err_desc :='fetch c_acc_site cursor fail';
           FETCH c_acc_site INTO ls_acc_sto_id,ls_model_code,ls_serial_no,li_qty,ld_out_price,ls_com_id,ls_tran_id,ls_tran_site,ls_opr,ld_tran_date;
           EXIT WHEN c_acc_site%NOTFOUND;
       Elsif v_opr<>'BMS' AND v_tran_site='NULL' Then
           --ls_err_desc :='fetch c_acc_opr cursor fail';
           FETCH c_acc_OPR INTO ls_acc_sto_id,ls_model_code,ls_serial_no,li_qty,ld_out_price,ls_com_id,ls_tran_id,ls_tran_site,ls_opr,ld_tran_date;
           EXIT WHEN c_acc_OPR%NOTFOUND;
       Elsif v_tran_site='NULL' AND v_opr='BMS' Then
           --ls_err_desc :='fetch c_acc cursor fail';
           FETCH c_acc INTO ls_acc_sto_id,ls_model_code,ls_serial_no,li_qty,ld_out_price,ls_com_id,ls_tran_id,ls_tran_site,ls_opr,ld_tran_date;
           EXIT WHEN c_acc%NOTFOUND;
       End if;
       ls_err_desc :='select descript into ls_model_desc From model fail';
       begin
         select descript into ls_model_desc From model where model_type='A' and model_code=ls_model_code;
         ls_err_desc :='select pcom_name into ls_com_name from product_com fail';
         select pcom_name into ls_com_name from product_com where pcom_id=ls_com_id;
         ls_err_desc :='select disp_price into ld_in_price From acc_price fail';    
         select disp_price into ld_in_price From acc_price where model_code=ls_model_code;
         ls_err_desc :='select amount into :ld_all_fee from acc_pay_tran_rela a,acc_pay p fail'||ls_acc_sto_id||ls_model_code;    
         select NVL(amount,0) into ld_all_fee from acc_pay_tran_rela a,acc_pay p
         where a.acc_pay_id=p.acc_pay_id and a.acc_sto_id=ls_acc_sto_id;
       exception when NO_DATA_FOUND Then
           li_exception :=1;
       end;
       ld_loss_fee :=ld_all_fee/li_qty - ld_in_price;
       if ls_tran_id='41' then
          ls_tran_type :='售出';
       elsif ls_tran_id='42' then
          ls_tran_type :='丢货';
       elsif ls_tran_id='43' then
          ls_tran_type :='换出';
       elsif ls_tran_id='4A' then
          ls_tran_type :='领入';
       elsif ls_tran_id='4B' then
          ls_tran_type :='退入';
       elsif ls_tran_id='4C' then
          ls_tran_type :='换入';
       end if;
       ls_err_desc :='INSERT INTO acc_sale_report fail';    
       if ld_out_price<>0 then
          INSERT INTO acc_sale_report(report_date,flag,descript,model_code,unit_price,
                                   qty,sale_price,in_price,loss_price,pcom_name,tran_type,
                                   tran_site,opr,tran_date)
          VALUES(v_b_date||'--'||v_e_date,v_flag,ls_model_desc,ls_model_code,
              ld_out_price,li_qty,ld_all_fee,ld_in_price,ld_loss_fee,ls_com_name,
              ls_tran_type,ls_tran_site,ls_opr,ld_tran_date);
       end if;
    END LOOP;
    If v_tran_site<>'NULL'  AND v_opr='BMS' Then
       CLOSE C_ACC_SITE;
    Elsif v_opr<>'BMS' AND v_tran_site='NULL' Then
       CLOSE C_ACC_OPR;
    Elsif v_tran_site='NULL' AND v_opr='BMS' Then
       CLOSE C_ACC;
    End if;
    COMMIT;
    v_err_code :=0;
    v_err_desc :='SUCCESS';
EXCEPTION
      WHEN OTHERS THEN
      ROLLBACK;
      v_err_code :=SQLCODE;
      v_err_desc :=ls_err_desc||SQLERRM;
   
END;
/
