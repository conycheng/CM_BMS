-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
spool lgpost.txt

//5522台中文机
select count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5522' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__C%';

//5522台数字机
select  count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5522' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__D%';

//5522台中文机正常
select count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      gs.status = 'A' and
      psd.stn_id = '5522' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__C%';

//5522台数字机正常
select  count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      gs.status = 'A'
      psd.stn_id = '5522' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__D%';

//5522台中文机当月净增
select  count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date >= to_date('97.06.01','yy.mm.dd') and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5522' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__C%';

//5522台数字机当月净增
select count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date >= to_date('97.06.01','yy.mm.dd') and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5522' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__D%';

//5523台中文机
select count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5523' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__C%';

//5523台数字机
select count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5523' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__D%';

//5523台中文机正常
select  count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      gs.status = 'A' and
      psd.stn_id = '5523' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__C%';

//5523台数字机正常
select  count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      gs.status = 'A'
      psd.stn_id = '5523' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__D%';

//5523台中文机当月净增
select  count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date >= to_date('97.06.01','yy.mm.dd') and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5523' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__C%';

//5523台数字机当月净增
select  count(gs.cust_id) 
from gen_ser gs, pag_ser_det psd, pag_ser ps, pager p
where gs.cust_id = psd.cust_id and
      psd.cust_id = ps.cust_id and
      gs.open_date >= to_date('97.06.01','yy.mm.dd') and
      gs.open_date < to_date('97.07.01','yy.mm.dd') and
      psd.stn_id = '5523' and
      ps.serial_no = p.serial_no and     
      p.model_code like 'PG__D%';

spool off