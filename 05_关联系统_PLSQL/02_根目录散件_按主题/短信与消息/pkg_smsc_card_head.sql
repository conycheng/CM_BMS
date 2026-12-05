-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PACKAGE pkg_smsc_card AS
  PROCEDURE sp_smsc_card_open(
        in_cardid       IN      varchar2,
        in_pass         IN      varchar2,
        in_gsmno        IN      varchar2,
        in_gsmtype      IN      varchar2,
        ou_result       OUT     varchar2,
        ou_text         OUT     varchar2);
  PROCEDURE sp_smsc_card_pay(
        in_pgno         IN      varchar2,
        in_cardid       IN      varchar2,
        in_pass         IN      varchar2,
        ou_result       OUT     varchar2,
        ou_text         OUT     varchar2);
END pkg_smsc_card;
/
