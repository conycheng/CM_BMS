-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
spool retemp.sql
select 'alter procedure '||object_name||' compile;' from user_objects
  where object_type='PROCEDURE' and status='INVALID' ;
spool off
@retemp.sql
spool retemp.sql
select 'alter function '||object_name||' compile;' from user_objects
  where object_type='FUNCTION' and status='INVALID' ;
spool off
@retemp.sql
spool retemp.sql
select 'alter trigger '||object_name||' compile;' from user_objects
  where object_type='TRIGGER' and status='INVALID' ;
spool off
@retemp.sql

