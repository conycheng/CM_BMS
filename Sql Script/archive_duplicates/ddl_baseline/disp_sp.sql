-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
select object_name,created,last_ddl_time,timestamp,status
from user_objects
where object_type = 'PROCEDURE'
/
