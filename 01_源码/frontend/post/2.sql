-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
variable resp number;
variable content varchar2(1000);
exec sp_build_async_data('A','229138','W',:resp,:content);
print resp
print content
