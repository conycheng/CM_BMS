-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE trigger Tr_m_infosend_afterrow
     AFTER INSERT OF m_info_send
     FOR EACH ROW
DECLARE
     v_Sertype_prepay      m_sertype.prepay_price%TYPE;
     v_Sertype_table_name  m_sertype.table_name%TYPE;

     this_ser_type       m_callmsg.msg_type%TYPE;    -- m_sertype.ser_type
     this_content         m_callmsg.content%TYPE;
     this_term_flag       m_callmsg.term_flag%TYPE;   -- P/M/U
     this_stn_id          m_callmsg.stn_id%TYPE;      -- stnid/null
     this_user_no         m_callmsg.user_no%TYPE;     -- pagerno/mobileno
     this_user_id         m_callmsg.com_id%TYPE;         -- company_id or cust_id
     this_passwd          VARCHAR2(6);                   -- company passwd or cust passwd
     this_pay_flag       m_callmsg.pay_flag%TYPE;    -- Y/N (Y扣费 N不扣)

     v_language             m_info_send.language%TYPE;
     v_cust_com_id       m_cust.com_id%TYPE;
     v_cust_status       m_cust.status%TYPE;
     v_cust_amount       m_cust.amount%TYPE;
     v_ser_debit_type  VARCHAR2(1);
     v_ser_status      VARCHAR2(1);
     v_ser_due_date    DATE;
     v_com_com_id      m_company.com_id%TYPE;
     v_com_passwd      m_company.passwd%TYPE;

     CURSOR  get_ser_type (cur_ser_type varchar2) IS
      SELECT s.prepay_price, s.table_name FROM m_sertype s
      WHERE s.ser_type = cur_ser_type;

     CURSOR  get_call_info (cur_language varchar2, cur_table_name varchar2) IS
      SELECT t.cust_id, t.term_flag, t.stn_id, t.user_no, t.status,
         t.debit_type, t.due_date, c.passwd, c.amount, c.status,
         c.com_id
      FROM m_cust c, m_football_info t
      WHERE t.language = cur_language AND t.cust_id = c.cust_id;

     CURSOR get_com_info IS
    SELECT com_id, passwd
    FROM m_company
    WHERE com_id = v_cust_com_id;

 BEGIN

    -----取得m_info_send的相关参数
        this_ser_type := :new.ser_type;
         this_content := :new.content;
         v_language := :new.language;

    -----找到服务表名
         OPEN get_ser_type( this_ser_type);
         FETCH get_ser_type
      INTO v_Sertype_prepay, v_Sertype_table_name;
      IF get_ser_type%NOTFOUND THEN
         CLOSE get_ser_type;
         --raise_application_error(-20008, 'no such sertype!');
         RETURN;
      END IF;
      CLOSE get_ser_type;

  -----取得m_callmsg有关数据,插入m_callmsg
         OPEN get_call_info( v_language, v_Sertype_table_name);
      LOOP
         << newturn >>
            FETCH get_call_info INTO
         this_user_id, this_term_flag, this_stn_id, this_user_no, v_ser_status,
         v_ser_debit_type, v_ser_due_date, this_passwd, v_cust_amount, v_cust_status,
         v_cust_com_id;
         EXIT WHEN get_call_info%NOTFOUND;
         -----用户状态和服务状态
         IF v_cust_status != 'A' OR v_ser_status != 'A' THEN
                GOTO newturn;
            END IF;
         -----即时付费和包月
            IF v_ser_debit_type = 'I' THEN
            IF v_cust_amount < v_Sertype_prepay THEN
                   GOTO newturn;
            ELSE
               this_pay_flag := 'Y';
               END IF;
         END IF;
         IF v_ser_debit_type = 'D' THEN
            IF v_ser_due_date < sysdate THEN
                   GOTO newturn;
            ELSE
               this_pay_flag := 'N';
            END IF;
         END IF;
         -----com_id不空时,用m_company的com_id, passwd
         IF v_cust_com_id is not null THEN
            open get_com_info;
            FETCH get_com_info INTO v_com_com_id, v_com_passwd;
            IF get_com_info%NOTFOUND THEN
               CLOSE get_com_info;
               GOTO newturn;
            END IF;
            CLOSE get_com_info;
            this_user_id := v_com_com_id;
            this_passwd := v_com_passwd;
            END IF;
         -----插入m_callmsg
           INSERT INTO m_callmsg
         VALUES (m_call_id.nextval, this_user_id, this_passwd, 'S',
                 this_term_flag, this_stn_id, this_user_no, this_ser_type,
                 this_content, 'N', this_pay_flag, sysdate, 'WEB' );

     END LOOP;
       CLOSE get_call_info;
     RETURN;

  --EXCEPTION WHEN OTHERS THEN
     --raise_application_error(-20007, 'error happen!');
     --RETURN;
END tr_m_infosend_afterrow;



