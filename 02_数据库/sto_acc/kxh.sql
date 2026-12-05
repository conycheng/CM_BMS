-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_kxh(
        ai_respcode OUT NUMBER,
        as_resptext OUT VARCHAR2
) IS

ls_debug      VARCHAR2(100);
ls_debit_id   VARCHAR2(8);
ls_receipt_no VARCHAR2(8);
ls_fee_type   VARCHAR2(2);
ln_unit_fee   NUMBER(7,2);
ls_unit       VARCHAR2(4);
ln_qty        NUMBER(4);
ln_fee        NUMBER(10,2);
ln_disc_fee   NUMBER(10,2);
ls_memo       VARCHAR2(40);
ld_receipt_date DATE;

Cursor c_kxh is
   Select receipt_no,debit_id
   from kxh
   order by receipt_no;
   
Cursor c_debit is
   Select fee_type,unit_fee,unit,qty,fee,disc_fee,memo
   from debit_note_det
   where debit_id = ls_debit_id;
     
BEGIN
   ld_receipt_date := to_date('2000.06.01','yyyy.mm.dd');
   ls_debug := 'open c_kxh false!';
   open c_kxh;
   loop
      ls_receipt_no := '';
      ls_debit_id := '';
      
      ls_debug := 'fetch c_kxh false!';
      fetch c_kxh into ls_receipt_no,ls_debit_id;
      exit when c_kxh%notfound;
      
      if (ls_debit_id is not null) then
         ls_debug := 'open c_debit false!';
         open c_debit;
         loop
            ls_fee_type := '';
            ln_unit_fee := 0;
            ls_unit := '';
            ln_qty := 0;
            ln_fee := 0;
            ln_disc_fee := 0;
            ls_memo := '';
         
            ls_debug := 'open c_debit false!';
            fetch c_debit into ls_fee_type,ln_unit_fee,ls_unit,ln_qty,ln_fee,ln_disc_fee,ls_memo;
            exit when c_debit%notfound;
            
            if (ls_fee_type is not null) then
               insert into temp_receipt_det values
               (ls_receipt_no,ls_fee_type,ln_unit_fee,ls_unit,ln_qty,ln_fee,ln_disc_fee,null,null,ld_receipt_date,ls_memo,null,null);
               commit;
            end if;
         end loop;
         close c_debit;
      end if;
   end loop;
   close c_kxh;
   
   ai_respcode := 0;
   as_resptext := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/