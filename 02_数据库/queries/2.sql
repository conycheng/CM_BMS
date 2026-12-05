variable resp number;
variable content varchar2(1000);
exec sp_build_async_data('A','229138','W',:resp,:content);
print resp
print content
