
set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_sms_post_data('1389893199','W',:resp,:text);
print resp;
print text;
