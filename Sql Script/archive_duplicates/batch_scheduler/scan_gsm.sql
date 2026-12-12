-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_scan_gsm
 ( p_station  IN     varchar2,
   p_num      IN     number)
IS
   v_num       number(4):=1;
   v_temp      varchar2(10);
BEGIN           
   loop 
     v_temp := p_station || ltrim(to_char(v_num,'0000'));
     insert into gmcc_data(resp_code, source, tran_type, call_no)
            values(' ', 'SZ','R',v_temp);
     if v_num >= p_num then
        exit;
     end if;
     v_num := v_num + 1;
   end loop;
   commit;
END; 
/
