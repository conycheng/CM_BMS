-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
 declare p_rtn varchar2(80);
   begin
      sp_bms_vms_roam('R1','9902    221987',p_rtn);
      dbms_output.put_line(p_rtn);
    end;
/
