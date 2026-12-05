-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--过期回收BP机号码,规定时间内回收
-- 1998.02.24 by kevin created
-- last modify at 1998.08.20 (将回收的号码存入temp_num)
--v_as_code 返回成功与否 1--successful -1--fail

CREATE OR REPLACE PROCEDURE sp_page_no
IS
  v_day           NUMBER(2);
  v_stn_id        VARCHAR2(4);
  v_page_no       NUMBER(7);
  v_status        VARCHAR2(1);
  v_err_msg       VARCHAR2(100);
  ls_code         VARCHAR2(4);
  ls_code_out     VARCHAR2(1);
  ls_msg_out      VARCHAR2(100);
  ls_book_type    VARCHAR2(2);
  ls_tran_site    VARCHAR2(3);
  ld_book_date    DATE;

  CURSOR C_TAKE_BACK IS
     SELECT STN_ID,PAGE_NO FROM PAGE_NUM_TEMP WHERE STATUS='C'
     AND BOOK_DATE < SYSDATE - v_day AND stn_id NOT IN ('D','A','9991'); 

BEGIN
  v_err_msg :='select parm_val from sys_parm fail';
  Select TO_NUMBER(parm_val) Into v_day From sys_parm
  Where parm_seg='SYSTEM' and parm_name='BOOK_DAY';
  OPEN C_TAKE_BACK;
  LOOP
     FETCH C_TAKE_BACK INTO v_stn_id,v_page_no;
     EXIT WHEN C_TAKE_BACK%NOTFOUND;
       begin
          v_err_msg :='select status from page_num fail'||v_stn_id||' '||v_page_no;
          Select status,book_type,tran_site,book_date Into v_status,ls_book_type,ls_tran_site,ld_book_date
          From page_num Where stn_id=v_stn_id
          and page_no=v_page_no;
       
       if v_status='E' then            --已用
          v_err_msg :='delete from page_num_temp fail '||v_stn_id||' '||v_page_no;
          DELETE FROM page_num_temp WHERE stn_id=v_stn_id and page_no=v_page_no;
          --ADD AT 98.8.20
          v_err_msg :='insert into temp_num fail'||v_stn_id||'-'||v_page_no;
          INSERT INTO temp_num(stn_page,tran_site,book_date,back_date,status)
            VALUES(v_stn_id||'-'||v_page_no,ls_tran_site,ld_book_date,sysdate,v_status);
          --END ADD
       elsif (v_status<>'E') and (ls_book_type<>'C')  then         --未用
          v_err_msg :='update page_num status fail '||v_stn_id||' '||v_page_no;
          UPDATE page_num SET status='F'
          WHERE stn_id=v_stn_id and page_no=v_page_no;   
          --page_num表中修改为资料室放号状态
          --kevin modify 98.07.03 收回时时间和营业点不改，好以后查对

          v_err_msg :='update page_num_temp status fail '||v_stn_id||' '||v_page_no;
          UPDATE page_num_temp SET status='F'
          WHERE stn_id=v_stn_id and page_no=v_page_no;
          --page_num_temp表中修改为营业点可选状态，其他不变 kevin 98.07.03
          --ADD AT 98.8.20
          v_err_msg :='insert into temp_num fail'||v_stn_id||'-'||v_page_no;
          INSERT INTO temp_num(stn_page,tran_site,book_date,back_date,status)
            VALUES(v_stn_id||'-'||v_page_no,ls_tran_site,ld_book_date,sysdate,v_status);
          --END ADD
       end if;
       exception WHEN OTHERS THEN
          v_err_msg:='exception';
       end;
  END LOOP; 
  CLOSE C_TAKE_BACK;
     -- v_as_code :=1;
      insert into debug values(sysdate,'back_page_no success ' );
  COMMIT;
  EXCEPTION
      WHEN OTHERS THEN
      ROLLBACK;
      v_err_msg := v_err_msg||SQLERRM;
      insert into debug values(sysdate,'back_page_no fail ' || v_err_msg||v_status);
      commit;

END;

/ 