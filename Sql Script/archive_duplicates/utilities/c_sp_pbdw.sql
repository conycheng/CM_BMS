-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
connect __SET_AT_DEPLOY__;
create or replace procedure sp_pbdw
is
--declare 
--  s_sql CHAR(200);

begin
  --s_pbsql := 'AAAA';  --'SELECT stn_id, stn_type FROM stn';
  --PBDBMS.Put_Line( s_pbsql );
  PBDBMS.Put_Line('SELECT stn_id, stn_type');
  PBDBMS.Put_line(' FROM stn');
end;
/

