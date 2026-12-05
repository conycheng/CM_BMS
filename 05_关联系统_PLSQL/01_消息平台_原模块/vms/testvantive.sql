
set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_vantive_trans_data;
print resp;
print text;
