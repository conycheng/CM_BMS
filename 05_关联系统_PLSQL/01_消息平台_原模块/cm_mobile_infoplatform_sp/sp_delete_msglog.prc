create or replace procedure sp_delete_msglog is
begin
  set transaction use rollback segment r_large;
  delete from m_msglog 
  where due_date <= trunc(sysdate) - 35;
  commit;  
end sp_delete_msglog;
/
