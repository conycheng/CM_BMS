-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_volid
(v_b_inv   IN VARCHAR2,
 v_e_inv   IN VARCHAR2,
 v_desc    OUT VARCHAR2)
IS 
  ls_receipt_no  VARCHAR2(8);
  ls_desc   VARCHAR2(50);
  ls_inv    VARCHAR2(10);
  ln_inv    NUMBER;
  CURSOR C_ITEM IS
   SELECT R.RECEIPT_NO FROM receipt r,receipt_det d
   WHERE r.receipt_no=d.receipt_no and INV_NO>=v_b_inv
   AND INV_NO<=v_e_inv AND bank='04'
   GROUP BY R.RECEIPT_NO;
BEGIN
  ln_inv :=0;
  OPEN C_ITEM;
  LOOP
     FETCH C_ITEM INTO ls_receipt_no;
     EXIT WHEN C_ITEM%NOTFOUND;
     ls_desc :='update receipt fail '||ls_receipt_no;
     Update receipt Set flag='V',Memo='´òÖØ, KEVIN°ïYD69×÷·Ï 98.7.24'
     WHere receipt_no=ls_receipt_no;

     ls_desc :='update receipt_det fail '||ls_receipt_no;
     Update receipt_det Set inv_no=NULL
     WHere receipt_no=ls_receipt_no;
     ln_inv :=ln_inv + 1;
  END LOOP;
  COMMIT;
  v_desc :=ls_desc||to_char(ln_inv);
EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
   v_desc :=ls_desc;
END;
/