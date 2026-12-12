-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace trigger information_info
 after insert or update on bms.information
 for each row
 
 declare
 this_content  varchar2(600);
 this_respcode number;
 this_resptext varchar2(600);
-- ls_id       varchar2(10);
-- ls_content  varchar2(140);
 
begin
 if inserting then
    this_content := :new.information_id||'-'||:new.stockjobber_id|| '-' || :new.content ;
 elsif updating then
    this_content := :new.information_id||'-'||:new.stockjobber_id|| '-' || :new.content ;
--    ls_id := :new.information_id;
--    ls_content := :new.content;
    
--    update zxm 
--    set content = ls_content;
--    commit;
    
 else
    this_content := :old.information_id||'信息无效';
 end if;

if :new.stockjobber_id = 'GOLD' or :new.stockjobber_id = 'KEDE' or :new.stockjobber_id = 'WANL' or :new.stockjobber_id = 'HUAX' THEN
   
-- sp_post_page('E', '700888' ,ltrim(rtrim(this_content)), 'N', 'N', 'A','BMS',this_respcode, this_resptext);	
sp_post_page_capcode('15986','1080379',ltrim(rtrim(this_content)),'C','BMS',this_respcode, this_resptext);	

-- sp_post_page('H', '1123442' ,ltrim(rtrim(this_content)), 'N', 'N', 'A','BMS',this_respcode, this_resptext);	

dbms_lock.sleep(1); 
END IF;

--sp_post_page('E', '700888' ,this_content, 'N', 'N', 'A','BMS',this_respcode, this_resptext);	


end;
/
