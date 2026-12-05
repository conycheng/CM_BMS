
set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_gsm_post('1388899883','W','BMS',:resp,:text);
print resp;
print text;
