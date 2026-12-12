/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include <sys/ipc.h>
#include <sys/msg.h>   
#define INIT_FILE "post_mupp.ini"
#define MAX_MSG_LEN 512  
#define ETB 0x17
#define DEF_CHA 0x1F
#define MAX_TRAN    2
#define MAX_STR     2048
#define MAX_DATA    32000
#define MAX_CONTENT 599
#define MAX_MULTI   100
#define NULL_STR "                                                            "
#define PN_STR "NNNNNNNN        NNYNNYN                                                                    113                             A1 1AA1 1FF1 3AB1 1BB1 1AA1 2AA1 1AA11 AA"
#define DEF_IPS "2YYNYYNN 1 1 1 1 1 1 1SSSSSSSYYYYYSSSSSYNNNNN"
#define GROUP_STR "Group Account                                                                                                                                                                                                                                   2G                                 0 139ANY"
typedef struct
{ char  usage;
  char  tran_type;
  int   count; /* Or file handle */
  char  result[MAX_CONTENT];
} Multi_Tran;

typedef struct
{ char actname1[40];
  char actname2[40];
  char page_type[2];
  char capcode1[10];
  char capcode2[10];
  char capcode3[10];
  char pn_idx[8];
  char format[2];
  char reg_sys[32];
  char in_pag[8];
  char out_pag[8];
  char reg_cha[256];
  char def_cha[8];
  char group;
  char duty;
  char roam_cha[8]; 
  char roam_start[16];
  char roam_end[16];
  char out_pwd[8];
  char status;
  char ips_pn[2];
  char instr[50];
  char net_access;
} Hook_Acc;

typedef struct
 { char repeat;
   char l_repeat;
   char f_msg[40];
   char c_msg[80];
   char tone_type;
 } Hook_Pag;

typedef struct
 { char type;
   char end_time[13];
   char msg[60];
 } Hook_Inst;

typedef struct
 { char channel[4];
   char page_type[2];
   char capcode[10];
   char tone_type;
   char r_type[2];
   char c_msg[200];
 } Hook_Cap;        

typedef struct
 { char mmm_type[7];
   char opr[4];
   char seq_no[4];
   char type_resp[2];
   char mode[2];
 } Mupp_Head;

typedef struct
{ char actname1[120];
  char actname2[120];   
  char page_type[2];
  char capcode1[10];
  char capcode2[10];
  char capcode3[10];
  char capcode4[10];
  char capcode5[10];
  char capcode6[10];
  char capcode7[10];
  char capcode8[10];
  char format[2];
  char reg_sys[64];
  char pn_idx[8];  
  char in_pag[8];
  char out_pag[8];
  char reg_cha[320];
  char def_cha[8];
  char pag_cha[8];
  char roam_cha[8];
  char flex[8];
  char group;
  char duty; 
  char allow_opr;
  char hide_msg;
  char inverse;
  char net_access; 
  char extend;
  char roam_start[13];
  char roam_end[13];
  char k_s_time[13];
  char k_e_time[13];
  char in_pwd[16];
  char out_pwd[16];
  char roam_pwd[16];
  char status;
  char pag_mode[40];
  char ips_mode[273];
  char i_date[13];
  char i_s_date[13];
  char i_e_date[13];
  char n_s_date[13];
  char n_e_date[13];
  char i_len[3];
  char n_len[3];
  char ins_note[MAX_CONTENT];
} Mupp_Acc;

typedef struct
 { char time[13];
   char call_type;
   char tone_type;
   char repeat;
   char l_repeat;
   char flex[8];
   char r_type[2];
   char caller[2];
   char mask[3];
   char f_len[3];
   char m_len[3];
   char t_len[2];
   char msg[MAX_STR];
 } Mupp_Pag; 

typedef struct
 { char start_time[13];
   char end_time[13];
   char force;
   char remote;
   char extend;
   char previous;
   char msg[MAX_STR];
 } Mupp_Inst;        
   
typedef struct
 { char channel[5];
   char page_type[2];
   char capcode[10];
   char tone_type;
   char r_tone_type;
   char repeat;
   char l_repeat;
   char flex[8];
   char r_type[2];
   char m_len[4];
   char c_msg[MAX_STR];
 } Mupp_Cap;

typedef struct
{ char station[8];
  char callno[7]; 
  char in_pwd[16]; 
  char out_pwd[16]; 
  char status; 
  char keep_time[13]; 
} Mupp_Sta;

typedef struct
{ char reg_sys[8]; 
  char roam_start[13];
  char roam_end[13];
} Mupp_Roam;

typedef struct
{ char station[8];
  char callno[7]; 
  char s_time[13]; 
  char e_time[13]; 
  char f_upd; 
  char r_upd; 
  char status; 
  char keep_time[13]; 
} Mupp_Ins;

typedef struct
{ char station[8];
  char callno[7]; 
  char time[13]; 
  char opr[4]; 
  char in_sys[8]; 
  char tone_type; 
  char r_type[2];
  char repeate;
  char l_repeate;
  char t_only;
  char m_len[3];
  char r_len[3];
  char msg[MAX_STR];
} Mupp_Rem;

typedef struct
{ char station[8];
  char callno[7]; 
  char time[13]; 
  char sun;
  char mon;
  char tue;
  char wed;
  char thu;
  char fri;
  char sat;
  char holiday;
  char l_repeate;
  char s_time[13]; 
  char e_time[13]; 
} Mupp_Mor;

typedef struct
{ char actname1[120]; 
  char actname2[120]; 
  char def_lan;
  char type;
  char in_password[16];
  char out_password[16];
  char delay[2];
  char format[2];
  char pag_type[2];
  char status;
  char answer;
  char access;
  char number[3];
  char account[MAX_STR];
} Mupp_Grp;

typedef struct
{ char station[8];
  char callno[7]; 
  char time[13]; 
  char r_time[13];
  char in_opr[4];
  char in_sys[8];
  char out_time[13];
  char out_opr[4];
  char out_sys[8];
  char call_type;
  char pn_index;
  char tone_type;
  char radio[8];
  char r_type[2];
  char answer;
  char destroy;
  char remark;
  char repeate;
  char l_repeate;
  char t_only;
  char meet_me;
  char service[2];
  char r_station[8];
  char r_callno[7];
  char m_len[3];
  char r_len[3];
  char msg[MAX_STR];
} Mupp_Msg;   
 
typedef struct
{ int str;
  int no;
  char ctc[4];
} Ctc_Station;


typedef struct
 { long mtype;
   char msg[MAX_MSG_LEN];
 } POST_MSG;  

void alarm_handle(),sql_error();
int scan_data(), recv_mupp_data(),init_para(), disp_clock();

static char error_msg[][80]={
"Success",
"Record Already Exist",
"Record Not Found",
"Record Locked",
"Record Not Locked",
"Multiple Locking",
"Invalid Request",
"Request Timeout",
"Network Disconnected",
"Server Error",
"Lock Record Full",
"Lock Disabled",
"Account Range Error",
"Improper Request",
"Wrong Request Format",
"Message Too Long",
"ETB Not Exist",
"Wrong Block Type",
"Wrong Manufacturer",
"Wrong Version",
"Wrong Request Type",
"Wrong Request Mode",
"Network Request Not Supported",
"Network Security Violation",
"No Account Name",
"Pager Type Not Defined",
"No Paging Number",
"Long Paging Number",
"Inconsistent Network Definition",
"Wrong Paging Tone",
"Sum Of PN Index Is Too Big",
"Undefined Tone",
"Wrong Time",
"Duty Roster Call Not Allowed",
"Previous Note Or Instruction Not Matched",
"Note Stamping Enabled",
"Not A Duty Roster Record",
"Record Reserved",
"Member In A Duty Roster Record Not Defined",
"Duplicate Account",
"Not Local Station",
"Previous 50 Members Of Duty Roster Record Free",
"No Member In The Duty Roster Record",
"Tone Not Allowed",
"Duty Roster Account Not Allowed",
"Morning Call Record Not Found",
"Morning Call Record Exists",
"Morning Call Record Locked",
"Morning Call To Not Local Account",
"Morning Call Distribution Record Does Not Exist",
"Morning Call At That Time Too Busy",
"Morning Call Contains No Selected Day",
"Invalid Channel",
"Remote Duty Roster Record",
"System Not Defined",
"Not Numeric Message",
"Character OF Message Not Defined",
"Null Message",
"Message Destroyed",
"Remote Reminder Not Allowed To Be Cancelled",
"Message Already Answered",
"Answer A Remote Duty Roster Call",
"Destroyed Unanswered message",
"Paging Number Too Big",
"Request Too Short",
"Message Type Not Allowed",
"Not A Tone-Pager Account",
"Call Type Not Allowed",
"Local System Not Allowed To Be A Roaming System",
"Invalid Status",
"Request Too Long",
"The IPS Service Is Not Supported",
"Transfer To IPS Service Fails",
"Database ID Not Defined",
"Record Key Is Too Long",
"Record Size Is Incoreect",
"Duplicate Record Key",
"Invalid Circuit Number",
"Invalid Phone Number",
"The IPS Service Not Allowed",
"No Free Meet Me Port",
"No Meet Me Calls Waiting",
"Key Not The Same As The Key In The Record",
"Station Not Found",
"Exceed Meet Me Count Per Account",
"Not A Valid Operator Type For WorkStation Request",
"No Such Operator Or Password Not Matching",
"Wrong Message Service",
"Workstation Request Is Not Supported",
"Old Generic Data Not Matched" 
};
