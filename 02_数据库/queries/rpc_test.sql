-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serverout on 
accept p_pagerid prompt 'Enter pagerid:'
variable g_rtn  varchar2(2)
variable v_rtn  varchar2(100)
  begin 
        read_cus(&p_pagerid, :v_rtn);
        dbms_output.put_line(:v_rtn);
  end;
/

