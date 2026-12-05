-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
spool rem_ana.txt

/* 购机开台
 9902台 */
select  count(st.cust_id) 
from ser_tran st, pag_ser_det psd
where st.cust_id = psd.cust_id and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag='Y' and
      stn_id = 'A' and
      tran_type = '21';

/* 95952台 */
select  count(st.cust_id) 
from ser_tran st, pag_ser_det psd
where st.cust_id = psd.cust_id and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag='Y' and
      stn_id = 'C' and
      tran_type = '21';

/* 带机入台 9902台 */
select  count(st.cust_id) 
from ser_tran st, pag_ser_det psd
where st.cust_id = psd.cust_id and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag='Y' and
      stn_id = 'A' and
      tran_type = '22';

/* 95952台 */
select  count(st.cust_id) 
from ser_tran st, pag_ser_det psd
where st.cust_id = psd.cust_id and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag='Y' and
      stn_id = 'C' and
      tran_type = '22';

/* 换入联网台客户

 C-->A */
select  count(st.cust_id)
from ser_tran st, pag_ser_det psd, ser_tran_value stv
where st.cust_id = psd.cust_id and
      st.ser_tran_id = stv.ser_tran_id and
      table_name = 'PAG_SER_DET' and
      field_name = 'STN_ID' and
      old_value = 'C' and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag = 'Y' and
      stn_id = 'A' and
      tran_type = '3';    

/* C-->所有 */
select count(st.cust_id)
from ser_tran st, pag_ser_det psd, ser_tran_value stv
where st.cust_id = psd.cust_id and
      st.ser_tran_id = stv.ser_tran_id and
      table_name = 'PAG_SER_DET' and
      field_name = 'STN_ID' and
      old_value = 'C' and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag = 'Y' and
      tran_type = '3';  

/* A-->C */
select count(st.cust_id)
from ser_tran st, pag_ser_det psd, ser_tran_value stv
where st.cust_id = psd.cust_id and
      st.ser_tran_id = stv.ser_tran_id and
      table_name = 'PAG_SER_DET' and
      field_name = 'STN_ID' and
      old_value = 'A' and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag = 'Y' and
      stn_id = 'C' and
      tran_type = '3';    

/* A-->所有 */
select  count(st.cust_id)
from ser_tran st, pag_ser_det psd, ser_tran_value stv
where st.cust_id = psd.cust_id and
      st.ser_tran_id = stv.ser_tran_id and
      table_name = 'PAG_SER_DET' and
      field_name = 'STN_ID' and
      old_value = 'A' and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag = 'Y' and
      tran_type = '3';    

/* 所有-->A */
select count(st.cust_id)
from ser_tran st, pag_ser_det psd, ser_tran_value stv
where st.cust_id = psd.cust_id and
      st.ser_tran_id = stv.ser_tran_id and
      table_name = 'PAG_SER_DET' and
      field_name = 'STN_ID' and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag = 'Y' and
      stn_id = 'A' and
      tran_type = '3';   

/* 所有-->C */
select  count(st.cust_id)
from ser_tran st, pag_ser_det psd, ser_tran_value stv
where st.cust_id = psd.cust_id and
      st.ser_tran_id = stv.ser_tran_id and
      table_name = 'PAG_SER_DET' and
      field_name = 'STN_ID' and
      tran_date >= to_date('97.06.01','yy.mm.dd') and
      tran_date < to_date('97.07.01','yy.mm.dd') and
      flag = 'Y' and
      stn_id = 'C' and
      tran_type = '3';   

spool off