-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
insert into page_num2 (select stn_id, to_number(page_no),
status, grade, tran_site, book_type, book_day, booker, book_date, flag from
page_num where page_no = '33')
/
