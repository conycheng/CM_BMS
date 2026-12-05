-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
 CREATE TABLE with_set (
 SET_NO                           VARCHAR2(10) NOT NULL,
 TRAN_SITE                        VARCHAR2(3) NOT NULL,
 STN_ID                           VARCHAR2(4) NOT NULL,
 SERVICE_PLAN                     VARCHAR2(20) NOT NULL,
 COM_PRICE                        NUMBER(7,2) NOT NULL,
 PAY_MONTHS                       NUMBER(2) NOT NULL,
 USE_MONTHS                       NUMBER(2) NOT NULL,
 OPR                              VARCHAR2(8) NOT NULL
);
 CREATE TABLE open_set (
 SET_NO                           VARCHAR2(10) NOT NULL,
 TRAN_SITE                       VARCHAR2(3) NOT NULL,
 MODEL_CODE                       VARCHAR2(15) NOT NULL, 
 PAGER_PRICE                      NUMBER(7,2) NOT NULL,
 STN_ID                          VARCHAR2(4) NOT NULL,
 SERVICE_PLAN                     VARCHAR2(20) NOT NULL,
 COM_PRICE                      NUMBER(7,2) NOT NULL,
 COM_PRICE_PERCENT                NUMBER(3,2) NOT NULL,
 PAY_MONTHS                     NUMBER(2) NOT NULL,
 USE_MONTHS                       NUMBER(2) NOT NULL,
 OPR                              VARCHAR2(8) NOT NULL
);
