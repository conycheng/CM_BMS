-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set verify OFF
set serveroutput on
accept p_sys     prompt 'Enter System:'
accept p_act     prompt 'Enter Action:'
accept p_flag    prompt 'Enter flag  :'
accept p_pagerid prompt 'Enter pagerid:'
accept p_content prompt 'Enter content:'
variable v_cont  varchar2(600)
variable v_rtn  varchar2(2)
 exec bms.post_tran(&p_sys, &p_act, &p_pagerid,'Alex',&p_content, &p_flag,:v_cont,:v_rtn);
 print v_rtn;
 print v_cont;

