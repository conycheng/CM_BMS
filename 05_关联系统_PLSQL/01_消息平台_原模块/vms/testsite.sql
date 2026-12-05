set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_get_cust_location('A9595251888',:text);
print text;
