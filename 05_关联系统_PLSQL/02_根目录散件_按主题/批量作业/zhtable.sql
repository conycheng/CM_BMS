-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create table ip_phone_list
(Start_time	Date,	
 End_time	Date,
 answer_time    date,
 Calling_no	Varchar2(20),
 Called_no	Varchar2(20),	
 In_relay	varchar2(3),	
 Out_relay	varChar2(3),	
 Call_status	varChar2(3),
 balance        number(7,2),
 call_time      number(7,2)      //ºô½ÐÊ±³¤
 );
 
 create table area_code_price
 (C_code	varChar2(10),
 Ip_price	number(12,2),
 Idd_price	number(12,2),	
 Route_plan	varChar2(5),
 C_name	varChar2(100),
 Area_type	varChar2(2)
 );
 
 create table ip_routeplan
 (Route_code	Varchar2(2),
  Agent_name	Varchar2(14),
  Out_relay	Varchar2(3)
  );
  
  create table ip_all_list
  (Start_time	Date,
   End_time	Date,
   answer_time  date,
   Calling_no	Varchar2(20),
   Called_no	Varchar2(20),
   In_relay	varChar2(3),
   Out_relay	varChar2(3),
   Call_status	varChar2(3));



