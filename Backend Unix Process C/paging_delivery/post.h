/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */

/* gz_post.h 
Modify: 96.12.30 add roam_ch, roam_start, roam_end total 40 bytes in 
           struct Hook_Acc
*/

#define NULL_COUNT 15
#define MAX_MSG_LEN 512
#define OUT_TOTAL  10
#define HEAD_LEN 322
#define STX 02
#define ETX 03
#define ACK 06
#define SYN 22
#define REC_LEN  148
#define TOT_REC  12
#define TRAN_HEAD 26
#define MAX_TRY 3
#define ACC_LEN 180
#define TIME_OUT 60
#define SLEEP_TIME_M 2
#define SLEEP_TIME_S 10
/*#define INIT_FILE "/usr/users/oracle/post/post.ini" */
#define INIT_FILE "post.ini"
#define ACTION_FILE "/usr/users/oracle/post/act.ini"
#define GREET_C "»Û—∏ª∂”≠ƒ„"
#define GREET_N "888       "
#define V_SAM_ACC "0000168123456700008888999922221994102019940614    005      1234014----ALEX CHENGE7 0N110N00000P1"
#define SAM_ACC  "BMSTESTING                              FOR TEST                                7 1100590   1017420   1017420   111111111 SZ2                             YNNNNNNNYNNNNNNN86040   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   YNNNNNNNNN123     A99                         Y"

#define SAM_CAP  "81029 0000001B01888"
typedef struct
{ char actname1[40];
  char actname2[40];   
  char page_type[2];
  char capcode1[10];
  char capcode2[10];
  char capcode3[10];
  char syst_pn_ix[8];  
  char format[2];
  char reg_sys[32];
  char in_pag[8];
  char out_pag[8];
  char reg_cha[256];
  char def_cha[8];
  char group;
  char duty; 
  char roam_ch[8]; /* Pony + 96.12.30 */
  char roam_start[16];
  char roam_end[16];
  char out_pwd[8];
  char status;
  char ips_pn[2];
/*char instr[25]; */
  char instr[50];
  char net_access; 
} Hook_Acc;

typedef struct
 { char repeat;
   char l_repeat;
   char f_msg[40];
/* char c_msg[20]; */
   char c_msg[80];
   char tone_type; 
 } Hook_Pag;    
   
typedef struct
 { char channel[4];
   char page_type[2];
   char capcode[10];
   char tone_type;
   char repeat[2];
/* char c_msg[40]; */
   char c_msg[200];
 } Cap_Pag;

typedef struct
 { int time[6];
   unsigned char command[70];
 } ACTION;    


typedef struct 
{ char sysid[2]; 
  char respcode[3];
  char readflag[2];
  char actcode[2];
  char posttime[21];
  char operator[9];
  char pagerid[11];
  char content[501]; /*470];*/
} POST_REC;

typedef struct
{ int str;
  int no;
  char ctc[4];
} Ctc_Station;

typedef struct
{ char ctc;
  int  str;
} Ctc_Channel;


typedef struct
 { long mtype;
   char msg[MAX_MSG_LEN];
 } POST_MSG;
int com_open_port(), com_close_port(), com_init_port(),       
    com_read_port(), com_write_port(),
    com_read_port_time(), come_write_port_time();
int hook_tran(char*, char), ack_hook(char),send_ctc();
int write_cus(), read_cus(), page_cus(), set_roam(), polling(),process_cs(),
    read_next_cus(), read_post_date(), init_para();
void com_flush_port(), init_act(), proc_act(), put_str(),vax_str_acc(),
     str_vax_acc(), vax_str_pag(), sync_hook(), modi_str_acc(), sql_error();
void alarm_handle(), quit_handle(),modi_line_feed();
char check_sum(), check_sum_1();
int str_to_ctc(char *, int, int, int, char);

/*unsigned char err_tab[][80]={"Error ! CDB field 01 CAPCODE 1",
                  "Error ! CDB field 02 CAPCODE 2",
                  "Error ! CDB field 03 AGENT-ID",
                  "Error ! CDB field 04 MESSAGE-COUNT",
                  "Error ! CDB field 05 PSTN-MSG-COUNT",
                  "Error ! CDB field 06 MESSAG-LENGTH",
                  "Error ! CDB field 07 ENABLE-DATE",
                  "Error ! CDB field 08 MODIFY-DATE",
                  "Error ! CDB field 09 OFFICE-CODE",
                  "Error ! CDB field 10 SERVICE-AREA",
                  "Error ! CDB field 11 PERSON-ID",
                  "Error ! CDB field 12 PASSWORD",
                  "Error ! CDB field 13 OPTION",
                  "Error ! CDB field 14 MULTI-ADDRESS",
                  "Error ! CDB field 15 CHANNEL",
                  "Error ! CDB field 16 NAME",
                  "Error ! CDB field 17 SERVICE-STATUS",
                  "Error ! CDB field 18 SERVICE-TYPE",
                  "Error ! CDB field 19 SERVICE-GRADE",
                  "Error ! CDB field 20 EVALUATION",
                  "Error ! CDB field 21 REPEAT",
                  "Error ! CDB field 22 REPEAT-INTERVAL",
                  "Error ! CDB field 23 GROUP-MASTER",
                  "Error ! CDB field 24 GROUP-NUMBER",
                  "Error ! CDB field 25 PRIORITY",
                  "Error ! CDB field 26 ENCODE-FORMAT",
                  "Error ! Group id",
                  "Error ! Master no",
                  "Error ! Member no",
                  "Error ! Personal id",
                  "Error ! End of pager data",
                  "Error ! Check sum",
                  "Error ! CRC error",
                  "Error ! System busy",
                  "Error ! MSG sequence no",
                  "Error ! MSG format",
                  "Error ! MSG length",
                  "Error ! Queue FULL",
                  "Error ! POLL failure",
                  "Error ! Link failure",
                  "Error ! BMS/PORT I.D.",
                  "Error ! from pager data call",
                  "Error ! invalid command id",
                  "Error ! Msg length too big",
                  "Error ! Msg length too small",
                  "Error ! invalid access number syntax or no such number", 
                  "Error ! Syntax error: exact error unclassified"
                } ; */
