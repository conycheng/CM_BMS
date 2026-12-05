-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_vip_num
      (v_num      IN  VARCHAR2)
IS
   ls_user_name   VARCHAR2(60);
   ls_gsm_no      VARCHAR2(10);
   o_date         DATE;

   CURSOR C_USER_NAME IS 
      Select user_name From gsm_cust Where user_type='C' 
      group by user_name  having count(user_name)>=TO_NUMBER(LTRIM(RTRIM(v_num)));

      CURSOR C_GSM_NO IS 
         select gsm_no,open_date 
         from gsm_cust where user_name=ls_user_name;  
BEGIN
   Open C_USER_NAME;
   LOOP
   FETCH C_USER_NAME Into ls_user_name;
   EXIT WHEN C_USER_NAME%NOTFOUND;
      Open C_GSM_NO;
      Loop
      Fetch C_GSM_NO Into ls_gsm_no,o_date;
      Exit When C_gsm_no%NOTFOUND;
           Insert into gsm_vip_temp2 (user_name,gsm_no,open_date)
          values (ls_user_name,ls_gsm_no,o_date);
      End loop;
      CLOSE C_GSM_NO;
   END LOOP;
   CLOSE C_USER_NAME;
   COMMIT;
EXCEPTION 
   WHEN OTHERS THEN
       ROLLBACK;
    
END;
/