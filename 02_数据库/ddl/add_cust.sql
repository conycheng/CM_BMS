-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE add_cust
(v_cust_no  IN cust.cust_no%TYPE,
 v_station  IN cust.station%TYPE,
 v_page_no  IN cust.page_no%TYPE,
)
IS
BEGIN
  INSERT INTO cust(cust_no, station, page_no)
  VALUES( v_cust_no, v_station, v_page_no);
  COMMIT;
END;
/
