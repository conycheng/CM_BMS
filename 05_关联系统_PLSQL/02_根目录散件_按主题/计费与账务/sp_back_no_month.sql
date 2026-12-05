-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

--D,A,9991台每月回收号码一次
-- CREATE BY KEVIN 98.05.26
--MODIFY BY KEVIN 98.8.20

CREATE OR REPLACE PROCEDURE sp_back_no_month

IS
  v_stn_id        VARCHAR2(4);
  v_page_no       NUMBER(7);
  v_status        VARCHAR2(1);
  v_err_msg       VARCHAR2(100) :='N';
  ls_code         VARCHAR2(4);
  ls_book_type    VARCHAR2(2);
  ls_tran_site    VARCHAR2(3);
  ld_book_date    DATE;

  CURSOR C_TAKE_BACK IS
     SELECT STN_ID,PAGE_NO FROM PAGE_NUM_TEMP WHERE STATUS='C'
     AND BOOK_DATE < SYSDATE - 30 AND STN_ID IN ('D','A','9991');

BEGIN

  OPEN C_TAKE_BACK;
  LOOP
     FETCH C_TAKE_BACK INTO v_stn_id,v_page_no;
     EXIT WHEN C_TAKE_BACK%NOTFOUND;
       begin
       v_err_msg :='select status from page_num fail'||v_stn_id||' '||v_page_no;
       Select status,book_type,tran_site,book_date 
            Into v_status,ls_book_type,ls_tran_site,ld_book_date
       From page_num Where stn_id=v_stn_id and page_no=v_page_no;
       if v_status='E' then            --已用
          v_err_msg :='delete from page_num_temp fail '||v_stn_id||' '||v_page_no;
          DELETE FROM page_num_temp WHERE stn_id=v_stn_id and page_no=v_page_no;
           --ADD AT 98.8.20
          v_err_msg :='insert into temp_num fail'||v_stn_id||'-'||v_page_no;
          INSERT INTO temp_num(stn_page,tran_site,book_date,back_date,status)
            VALUES(v_stn_id||'-'||v_page_no,ls_tran_site,ld_book_date,sysdate,v_status);
          --END ADD
       elsif (v_status<>'E' and ls_book_type<>'C') then         --未用
          v_err_msg :='update page_num status fail '||v_stn_id||' '||v_page_no;
          UPDATE page_num SET status='F'
          WHERE stn_id=v_stn_id and page_no=v_page_no;   
          --page_num表中修改为资料室放号状态,kevin modify 98.07.03 只改状态

          v_err_msg :='update page_num_temp status fail '||v_stn_id||' '||v_page_no;
          UPDATE page_num_temp SET status='F'
          WHERE stn_id=v_stn_id and page_no=v_page_no;
          --page_num_temp表中修改为营业点可选状态
          --ADD AT 98.8.20
          v_err_msg :='insert into temp_num fail'||v_stn_id||'-'||v_page_no;
          INSERT INTO temp_num(stn_page,tran_site,book_date,back_date,status)
            VALUES(v_stn_id||'-'||v_page_no,ls_tran_site,ld_book_date,sysdate,v_status);
          --END ADD
       end if;
       exception when others then
           v_err_msg :='exception';
       end ;
  END LOOP; 
  CLOSE C_TAKE_BACK;
     if v_err_msg='N' then
        v_err_msg :='没到回收日期';
     else
        v_err_msg :='';
     end if;
     -- v_err_code :='0';
     insert into debug values(sysdate,'back_page_no_month success ' ||v_err_msg);
  COMMIT;
  EXCEPTION
      WHEN OTHERS THEN
      ROLLBACK;
      --v_err_code :='1';
      --v_err_desc :=v_err_msg;
      insert into debug values(sysdate,'back_page_no_month fail ' || v_err_msg||v_status);
      commit;

END;

/ 