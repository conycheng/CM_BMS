-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
DECLARE
    v_count customer.balance1%TYPE;
    v_date date;
  begin 
        v_date := sysdate; 
        v_count := 100000;
        loop
           INSERT INTO CUSTOMER VALUES (to_char(v_count,'999999'),'E','0001',v_date, v_date,v_count, v_count); 
           IF v_count > 110000 then commit;
              exit;
           else
              v_count := v_count + 1;
              v_date  := v_date - 1 ; 
           end if;
        end loop;                   
  end;
/

