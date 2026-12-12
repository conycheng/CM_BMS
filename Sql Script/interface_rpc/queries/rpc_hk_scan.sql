-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_hk_scan  
 ( v_rtn      OUT    varchar2)
IS 
  v_cont  postout.content%TYPE;
BEGIN
 return;
/* post_tran('B', 'S', 'FT809999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'FT829999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'FT889999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'A80 9999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'A82 9999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'A83 9999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'A86 9999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'A88 9999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', 'A89 9999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', '80009999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', '80019999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', '80089999','Alex','hk_station.txt','  ',v_cont,v_rtn);
 post_tran('B', 'S', '80099999','Alex','hk_station.txt','  ',v_cont,v_rtn); */
END sp_hk_scan;   
/
commit;   
