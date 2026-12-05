-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set verify OFF
accept p_act     prompt 'Enter Action:'
accept p_pagerid prompt 'Enter pagerid:'
accept p_content prompt 'Enter content:'
variable g_cont postdata.content%TYPE;
variable g_rtn  varchar2(2)
declare v_cont  postdata.content%TYPE;
        v_rtn  varchar2(2):='AA';
  begin 
       v_cont := &p_content; 
       post_tran('A', &p_act, &p_pagerid, 'ponytest',v_cont, v_rtn,v_cont,v_rtn);
  end;
/

