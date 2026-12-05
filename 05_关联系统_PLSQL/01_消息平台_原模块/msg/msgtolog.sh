#!/bin/sh
# Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
ORACLE_HOME=/usr/users/oracle
LD_LIBRARY_PATH=/usr/users/oracle/lib
export ORACLE_HOME
export LD_LIBRARY_PATH
ORACLE_SID=dbcmis
export ORACLE_SID
ORACLE_OWNER=oracle;export ORACLE_OWNER
PATH=$PATH:$ORACLE_HOME/bin;export PATH
cd /usr/users/oracle/process
$ORACLE_HOME/bin/sqlplus __SET_AT_DEPLOY__@db_cmis @do_sendmsgtolog >/dev/null  


