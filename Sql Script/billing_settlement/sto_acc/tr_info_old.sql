-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace trigger zxm_info
 after insert on bms.zxm
 for each row
 
 declare
 this_content  varchar2(200);
 this_content1  varchar2(100);
 this_content2  varchar2(100);
 this_respcode number;
 this_resptext varchar2(200);
begin
 if inserting then
    this_content := :new.content ;
    if length(this_content) > 70 then
       this_content1 := substr(this_content,1,70);
       this_content2 := substr(this_content,71,70);
       sp_post_page('E', '700888' ,this_content1, 'N', 'N', 'A','BMS',this_respcode, this_resptext);	
       dbms_lock.sleep(1);
       sp_post_page('E', '700888' ,this_content2, 'N', 'N', 'A','BMS',this_respcode, this_resptext);	
    else
       sp_post_page('E', '700888' ,this_content, 'N', 'N', 'A','BMS',this_respcode, this_resptext);	    
    end if;
 end if;
end;
/