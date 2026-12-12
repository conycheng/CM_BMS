-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************************************************
*  The function take BMS' data into postdata table by BMS application called.
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/
CREATE OR REPLACE PROCEDURE post_tran
 ( v_sysid    IN     postdata.sysid%TYPE,
   v_actcode  IN     postdata.actcode%TYPE,
   v_pagerid  IN     postdata.pagerid%TYPE,
   v_operator IN     postdata.operator%TYPE,
   v_content  IN  postdata.content%TYPE,
   v_content_out OUT postdata.content%TYPE,
   v_respcode IN postdata.respcode%TYPE,
   v_respcode_out OUT postdata.respcode%TYPE)
IS 
   cursor postcur is 
          select rowid from postdata
            where readflag='Y' ;
    v_rowid rowid;
    v_posttime date;
    v_time     date;
BEGIN
    v_posttime := sysdate;
    v_respcode_out :='99';
    open postcur;
    fetch postcur into v_rowid;
    if postcur%found then
       update postdata set respcode='  ', readflag='N', actcode=v_actcode,
                           pagerid=v_pagerid, operator=v_operator, 
                           posttime=v_posttime, content=v_content
                       where rowid=v_rowid;
       close postcur;
       commit;
       loop
         select respcode,content 
            into v_respcode_out,
            v_content_out from postdata
            where rowid = v_rowid;
         if NOT v_respcode_out='  ' then
            update postdata set readflag='Y'
                   where rowid = v_rowid;
            commit;
            exit;
         end if;
         if (sysdate-v_posttime)>0.0002 then
            v_respcode_out := '88';
            exit;
         end if;
       end loop;
     end if;
END post_tran;   
/
