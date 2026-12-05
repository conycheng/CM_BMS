-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create table zj1258
(gsm_no  varchar2(11));
ALTER TABLE zj1258
        ADD (CONSTRAINT zj1258_pk
                PRIMARY KEY (gsm_no) USING INDEX TABLESPACE gsm_index
                      STORAGE (INITIAL 10M NEXT 10M
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));