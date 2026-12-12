/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */

/* Result Sets Interface */
#ifndef SQL_CRSR
#  define SQL_CRSR
  struct sql_cursor
  {
    unsigned int curocn;
    void *ptr1;
    void *ptr2;
    unsigned int magic;
  };
  typedef struct sql_cursor sql_cursor;
  typedef struct sql_cursor SQL_CURSOR;
#endif /* SQL_CRSR */

/* Thread Safety */
typedef void * sql_context;
typedef void * SQL_CONTEXT;

/* File name & Package Name */
struct sqlcxp
{
  unsigned short fillen;
           char  filnam[13];
};
static const struct sqlcxp sqlfpn =
{
    12,
    "post_mupp.pc"
};


static unsigned int sqlctx = 330875;


static struct sqlexd {
   unsigned long  sqlvsn;
   unsigned int   arrsiz;
   unsigned int   iters;
   unsigned int   offset;
   unsigned short selerr;
   unsigned short sqlety;
   unsigned int   unused;
      const short *cud;
   unsigned char  *sqlest;
      const char  *stmt;
   unsigned char  **sqphsv;
   unsigned long  *sqphsl;
            short **sqpind;
   unsigned long  *sqparm;
   unsigned long  **sqparc;
   unsigned char  *sqhstv[7];
   unsigned long  sqhstl[7];
            short *sqindv[7];
   unsigned long  sqharm[7];
   unsigned long  *sqharc[7];
} sqlstm = {8,7};

/* Prototypes */
extern void sqlcxt (void **, unsigned int *,
                    struct sqlexd *, const struct sqlcxp *);
extern void sqlcx2t(void **, unsigned int *,
                    struct sqlexd *, const struct sqlcxp *);
extern void sqlbuft(void **, char *);
extern void sqlgs2t(void **, char *);
extern void sqlorat(void **, unsigned int *, void *);

/* Forms Interface */
static const int IAPSUCC = 0;
static const int IAPFAIL = 1403;
static const int IAPFTL  = 535;
extern void sqliem(char *, int *);

 static const char *sq0002 = 
"select SYSID ,ACTCODE ,PAGERID ,NVL(OPERATOR,' ') ,TO_CHAR(NVL(POSTTIME,sys\
date ),'YYYYMMDDHH24MI') ,NVL(CONTENT,' ') ,ROWID  from BMS.POSTDATA where RE\
SPCODE='  '           ";
 static const char *sq0003 = 
"select SYSID ,ACTCODE ,PAGERID ,NVL(OPERATOR,' ') ,TO_CHAR(NVL(POSTTIME,sys\
date ),'YYYYMMDDHH24MI') ,NVL(CONTENT,' ') ,ROWID  from BMS.POSTDATA where ((\
RESPCODE='S' and (sysdate -POSTTIME)>0.0005) and ACTCODE<>'r') order by POSTT\
IME            ";
typedef struct { unsigned short len; unsigned char arr[1]; } VARCHAR;
typedef struct { unsigned short len; unsigned char arr[1]; } varchar;

/* cud (compilation unit data) array */
static const short sqlcud0[] =
{8,4130,
2,0,0,1,0,0,27,62,0,3,3,0,1,0,1,97,0,0,1,10,0,0,1,10,0,0,
28,0,0,4,0,0,30,100,0,0,0,0,1,0,
42,0,0,2,174,0,9,440,0,0,0,0,1,0,
56,0,0,3,244,0,9,442,0,0,0,0,1,0,
70,0,0,2,0,0,13,446,0,7,0,0,1,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,
97,0,0,2,97,0,0,
112,0,0,3,0,0,13,450,0,7,0,0,1,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,
2,97,0,0,2,97,0,0,
154,0,0,5,99,0,5,456,0,1,1,0,1,0,1,97,0,0,
172,0,0,6,72,0,5,475,0,1,1,0,1,0,1,97,0,0,
190,0,0,7,82,0,5,482,0,2,2,0,1,0,1,97,0,0,1,97,0,0,
212,0,0,8,69,0,5,488,0,2,2,0,1,0,1,97,0,0,1,97,0,0,
234,0,0,2,0,0,15,496,0,0,0,0,1,0,
248,0,0,3,0,0,15,498,0,0,0,0,1,0,
262,0,0,9,0,0,29,500,0,0,0,0,1,0,
276,0,0,10,0,0,32,602,0,0,0,0,1,0,
290,0,0,11,0,0,30,621,0,0,0,0,1,0,
304,0,0,12,111,0,5,1116,0,4,4,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,1,97,0,0,
334,0,0,13,124,0,5,1123,0,4,4,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,1,97,0,0,
364,0,0,14,99,0,5,1132,0,3,3,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,
390,0,0,15,59,0,2,1138,0,2,2,0,1,0,1,97,0,0,1,97,0,0,
412,0,0,16,0,0,29,1184,0,0,0,0,1,0,
};


/*
 *  post_mupp.pc
 *
 *  --- The program connects to ORACLE, declares and opens a cursor, 
 *      fetches the data from table postdata that is BMS-application sending
        Stratus.  Then, the task send the data to Paging-sys according Mupp
        protocol, and receive returned data, Writing into table postdata  
        for BMS-application reading. 
 */       
   
#include <stdio.h> 
#include <scr_mem.h>
#include <sqlca.h>
#include <stdio.h>
#include <fcntl.h>
#include <termio.h>
#include <termios.h>
#include <time.h>
#include <curses.h>
#include <signal.h>
#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <string.h>
#include <netdb.h>  
#include "post_mupp.h" 

static char sock_buf[MAX_DATA],tmp_buf[MAX_STR], in_buf[MAX_STR], msg_buf[MAX_STR];
static char m_respcode[3],m_opr[9],m_trantype[2], m_readflag[2], m_trandate[15],
            m_rowid[19],m_callno[16],m_content[701],l_name[4],m_sysid[2];
static struct termio Tsaved;
static int Sock_Fd, Err_Fd, Log_Fd, Tot_Send=0, Tot_Recv=0,Tot_Err=0,RDL_Id;
static Mupp_Head mupp_head;
static Multi_Tran  multi_tran[MAX_MULTI];
static char Seq_No[5]="R000",m_seqno[5]="R000", sys_id[2]="A",conn_str[40],
            Ips_Str[100][47];
static int max_station, Ctc_Log_Fd,ctc_flag=0,en_no=0, init_flag=0;
static Ctc_Station station[40];

main(int argc, char** argv) 
{ int send_rec=0, recv_rec=0,scan_flag; 
  if (argc < 2 )
   { printf("\nUsage: post_mupp  <Parameter-Entry-No.(1-3)> \n");
     exit(1);
   }   
  if ((en_no=atoi(argv[1])) < 1)
   { printf("\nUsage: post_mupp  <Parameter-Entry-No.(1-3)> \n");
     exit(1);
   }   
/* Connect to ORACLE. */ 
  signal(SIGALRM, alarm_handle);
  signal(SIGINT,  SIG_IGN); 
  if (!init_para())
     { printf("Init parameter error\n"); 
       put_scr_mem(en_no*7+7,40,"Restart Task.....");
       sleep(15);
       system("start_mupp &");
       exit(0);
     } 
  /* EXEC SQL WHENEVER SQLERROR DO sql_error("ORACLE error--"); */ 

  /* EXEC SQL CONNECT :conn_str; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 3;
  sqlstm.iters = (unsigned int  )10;
  sqlstm.offset = (unsigned int  )2;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlstm.sqhstv[0] = (unsigned char  *)conn_str;
  sqlstm.sqhstl[0] = (unsigned long )40;
  sqlstm.sqindv[0] = (         short *)0;
  sqlstm.sqharm[0] = (unsigned long )0;
  sqlstm.sqphsv = sqlstm.sqhstv;
  sqlstm.sqphsl = sqlstm.sqhstl;
  sqlstm.sqpind = sqlstm.sqindv;
  sqlstm.sqparm = sqlstm.sqharm;
  sqlstm.sqparc = sqlstm.sqharc;
  sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
  if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


  init_flag = 1;
 
  /* EXEC SQL DECLARE postcur CURSOR FOR         
       SELECT SYSID,ACTCODE,PAGERID,NVL(OPERATOR,' '),TO_CHAR(NVL(POSTTIME,SYSDATE),'YYYYMMDDHH24MI'),NVL(CONTENT, ' '),ROWID
           FROM BMS.POSTDATA
           WHERE RESPCODE='  '; */ 

  /* EXEC SQL DECLARE postscur CURSOR FOR         
       SELECT SYSID,ACTCODE,PAGERID,NVL(OPERATOR,' '),TO_CHAR(NVL(POSTTIME,SYSDATE),'YYYYMMDDHH24MI'),NVL(CONTENT, ' '),ROWID
           FROM BMS.POSTDATA
           WHERE RESPCODE = 'S' AND (SYSDATE - POSTTIME)>0.0005 AND ACTCODE<>'r'
           ORDER BY POSTTIME; */ 


   /* EXEC SQL WHENEVER NOT FOUND DO break; */ 
    
   scan_flag = 1;
   for (;;)
    { send_rec = scan_data(scan_flag); 
      sprintf(tmp_buf, "Send_Rec: %02d Scan_Flag:%01d", send_rec, scan_flag);
      put_scr_mem(en_no*7+7, 5, tmp_buf);
      disp_clock(en_no*7+7,60);
      recv_rec = recv_mupp_data(scan_flag);
      sprintf(tmp_buf, "Recv_Rec: %02d Scan_Flag:%01d", recv_rec, scan_flag);
      put_scr_mem(en_no*7+7, 5, tmp_buf);
      if (send_rec==0)
      {  if (scan_flag == 1) 
            scan_flag = 0;
         else
            scan_flag = 1;
      }
      else
      {  if (scan_flag == 0) 
            scan_flag = 1;
      }
      Tot_Recv += recv_rec;
      Tot_Send += send_rec;
      sprintf(tmp_buf, "Send:%05d Recv:%05d Error:%05d", Tot_Send, Tot_Recv, Tot_Err);
      put_scr_mem(en_no*7+2, 40, tmp_buf);
    }
    /* EXEC SQL COMMIT WORK RELEASE; */ 

{
    struct sqlexd sqlstm;

    sqlstm.sqlvsn = 8;
    sqlstm.arrsiz = 3;
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )28;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
    if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
}

int str_to_ctc(char *pagerid, char status)
  { time_t clock;
    struct tm *tptr;
    int i;
    memcpy(tmp_buf, pagerid, 4);
    tmp_buf[4] = '\0';
    for (i=0; i<max_station; i++)
      if (station[i].str == atoi(tmp_buf))
         break;
    if (i==max_station)
       return(-1);
    memcpy(tmp_buf, pagerid+4, 6);
    tmp_buf[6] = '\0';
    if (station[i].no == 4)
       sprintf(msg_buf, "LF %s%04d ", station[i].ctc, atoi(tmp_buf));
    else
      if (station[i].no == 5)
        sprintf(msg_buf, "LF %s%05d ", station[i].ctc, atoi(tmp_buf));
      else
        if (tmp_buf[0] == '0' || tmp_buf[0] == '2')
           sprintf(msg_buf, "LF 1%06d ",atoi(tmp_buf));
        else
           return(0);
        
    time(&clock);
    tptr = localtime(&clock);
    if (status == 'S')
       sprintf(msg_buf, "%s|2=6C|E=HM|9=A|D=%02d/%02d/%02d|",msg_buf, 
            tptr->tm_mon+1, tptr->tm_mday, tptr->tm_year);
    else
       if (status == 'A')
          sprintf(msg_buf, "%s|2=6C|E=HM|9=a|D=%02d/%02d/%02d|",msg_buf, 
            tptr->tm_mon+1, tptr->tm_mday, tptr->tm_year);
       else
          sprintf(msg_buf, "%s|2=6C|E=HM|D=%02d/%02d/%02d|",msg_buf, 
            tptr->tm_mon+1, tptr->tm_mday, tptr->tm_year);
    return(0);
  }

int send_ctc(char *pagerid, char Status)
{  memset(msg_buf, 0x0, 100);
   if (!str_to_ctc(pagerid,Status)) 
      { put_scr_mem(en_no*7+7, 40, " CTC:");
        put_scr_mem(en_no*7+7, 45, msg_buf);
        if (!msg_send(8, msg_buf,0, 1L, 0) != 0) 
         { lseek(Ctc_Log_Fd,0L, SEEK_END); 
           write(Ctc_Log_Fd, "#", 1);
           put_scr_mem(en_no*7+7, 45, "CTC task problem ....      ");
         }
        lseek(Ctc_Log_Fd,0L, SEEK_END); 
        write(Ctc_Log_Fd, msg_buf, strlen(msg_buf));
        write(Ctc_Log_Fd, "\n",1);
      } 
   return 1;
}

void get_seqno(char tran_type)

{  int num; 
   num = atoi(Seq_No+1) + 1;
   if (num >= 999 || num<MAX_MULTI)
      num = MAX_MULTI;
   sprintf(Seq_No,"%c%03d",tran_type,num);
   strcpy(m_seqno,Seq_No);
   strncpy(mupp_head.seq_no, Seq_No, sizeof(mupp_head.seq_no)); 
   return;
}

int get_seqno_m(char tran_type)
 { int i,num; 
   for (i=0; i<MAX_MULTI; i++)
    if (multi_tran[i].usage == 'N')
      break;
   if (i>=MAX_MULTI)
    { for (i=0; i<MAX_MULTI; i++)
      multi_tran[i].usage = 'N';
      i = 0;
    }
/*    return -1; */
   sprintf(tmp_buf,"%c%03d",tran_type,i);
   strcpy(m_seqno,tmp_buf);
   strncpy(mupp_head.seq_no, tmp_buf, sizeof(mupp_head.seq_no)); 
   multi_tran[i].count = 0;
   multi_tran[i].result[0] = '\0';
   multi_tran[i].usage = 'Y';
   return i;
 }

void str_cut(char *str, int s_len) 
{ int i;
  for (i=s_len-1; i>=0; i--)
   if (str[i] == ' ' || str[i] == '\0')
      str[i] = '\0';
   else
      break;
   return;
}

void hook_mupp_pag(char *in_str, char *str) 
{ Hook_Pag *hook_pag_ptr;
  Mupp_Pag *mupp_pag_ptr;
  int i, j;
  char f_msg[61], c_msg[121];
  hook_pag_ptr = (Hook_Pag *) in_str;
  mupp_pag_ptr = (Mupp_Pag *) str;
  memset(f_msg,'\0',61);
  memset(c_msg,'\0',121);
  memcpy(f_msg,hook_pag_ptr->f_msg, sizeof(hook_pag_ptr->f_msg)); 
  memcpy(c_msg,hook_pag_ptr->c_msg, sizeof(hook_pag_ptr->c_msg)); 
  str_cut(f_msg, strlen(f_msg));
  str_cut(c_msg, strlen(c_msg));
  dete_chn((unsigned char *)f_msg, strlen(f_msg));
  dete_chn((unsigned char *)c_msg, strlen(c_msg));
  strcpy(str,"             NDNN        01OP000");
  mupp_pag_ptr->repeat=hook_pag_ptr->repeat;
  mupp_pag_ptr->l_repeat=hook_pag_ptr->l_repeat;
  mupp_pag_ptr->tone_type=hook_pag_ptr->tone_type;
  i = strlen(f_msg);
  j = strlen(c_msg);
  sprintf(str+32,"%03d%04d00%s%s",i,j,f_msg,c_msg);
  return;
}

void hook_mupp_long_pag(char *in_str, char *str)
{ Mupp_Pag *mupp_pag_ptr;
  int i;
  mupp_pag_ptr = (Mupp_Pag *) str;
  str_cut(in_str, strlen(in_str));
  dete_chn((unsigned char *)in_str, strlen(in_str));
  strcpy(str,"             NDNN        01OP000");
  memset(&mupp_pag_ptr->tone_type, DEF_CHA, 13);
  i = strlen(in_str);
  sprintf(str+32,"%03d%04d00%s%s",i,i,in_str,in_str);
  return;
}  
  
void hook_mupp_cap(char *in_str, char *str) 
{ Hook_Cap *hook_cap_ptr;
  Mupp_Cap *mupp_cap_ptr;
  int i;
  char c_msg[301];
  hook_cap_ptr = (Hook_Cap *) in_str;
  mupp_cap_ptr = (Mupp_Cap *) str;
  memset(c_msg,'\0',301);
  memcpy(c_msg,hook_cap_ptr->c_msg, sizeof(hook_cap_ptr->c_msg)); 
  str_cut(c_msg, strlen(c_msg));
  dete_chn((unsigned char *)c_msg, strlen(c_msg));
  strcpy(str,"8614 590106100   DDNN        01");
  memcpy(mupp_cap_ptr->channel, hook_cap_ptr->channel,4);
  memcpy(mupp_cap_ptr->page_type, hook_cap_ptr->page_type,2);
  memcpy(mupp_cap_ptr->r_type, hook_cap_ptr->r_type,2);
  memcpy(mupp_cap_ptr->capcode , hook_cap_ptr->capcode, 10);
  mupp_cap_ptr->tone_type=hook_cap_ptr->tone_type;
  i = strlen(c_msg);
  sprintf(str+31,"%04d%s",i,c_msg);
  return;
}

void get_mupp_callno(char *post_id, char *mupp_id)  
{ strcpy(mupp_id,"               ");  
  if (post_id[0] == '3' || (post_id[0]=='1' && post_id[1]=='3')) 
   { if (post_id[0] == '3' )
     { memcpy(mupp_id,post_id, 3); 
       memcpy(mupp_id+8,post_id+3, 7); 
     }
     else
     { memcpy(mupp_id,post_id+1, 2); 
       mupp_id[2] = '0';
       memcpy(mupp_id+8,post_id+3, 7); 
     }
   }
  else 
   { memcpy(mupp_id,post_id, 4); 
     memcpy(mupp_id+8,post_id+4, 6); 
   }
  return;
}

void get_post_callno(char *mupp_id, char *post_id)  
{ strcpy(post_id,"          ");  
  memcpy(post_id,mupp_id,4); 
  if (mupp_id[8] == ' ')
     memcpy(post_id+4,mupp_id+9, 6); 
  else
     memcpy(post_id+4,mupp_id+8, 6); 
  return;
}

int disp_clock(int row, int col)  
{  time_t clock;
   struct tm *tptr;
   int cur_time;
   time(&clock);
   tptr = localtime(&clock);
   sprintf(tmp_buf," --> %02d-%02d %02d:%02d:%02d ", 
   tptr->tm_mon+1, tptr->tm_mday,tptr->tm_hour, tptr->tm_min, tptr->tm_sec);
   put_scr_mem(row, col, tmp_buf);
   cur_time = 60*tptr->tm_hour + tptr->tm_min; 
   return cur_time;
}


int read_sock_pkt(char *buf, int num, int timeout)
{  int i=0, j=0, k;
   long initial, current;


   k = num;
   j = 0;
   i = 0;
   initial = time(0);
   do { alarm(timeout);
        i = 0;
        if ((i = read(Sock_Fd,buf+j,MAX_DATA))<=0 )
         { if (i==0) 
              j = -1;
           break;
         }
        current = time(0);
        if (i)
           initial = current; 
        k -= i;
        j += i;
        if (buf[j-1] == ETB)
           break;   
   } while (j < num && (current - initial) < timeout);
   alarm(0);
   return j;
}

int write_sock(char *buf, int num, int timeout)
{  int i=0, j=0, k;
   long initial, current;
   i=0;
   j=0;
   k = num;
   initial = time(0);
   if (buf[num-1] != ETB)
    { lseek(Log_Fd, 0L, SEEK_END); 
      write(Log_Fd, "ETB-",4);
      write(Log_Fd, "\n",1);
    }
   put_scr_mem(en_no*7+4,5,buf);
   do { alarm(timeout);
        if ((i = write(Sock_Fd,buf+j,k))<0)
         { perror("Send Data Error\n");
           return -1;
         }
        current = time(0);
        if (i)
           initial = current; 
        k -= i;
        j += i;
   } while (j < num && (current - initial) < timeout);
   alarm(0);
   return j;
}


int open_sock(int portid, char *hostname)
{ int len;
  struct sockaddr_in name;
  struct hostent *hp;
  struct in_addr *ptr;


  if ((hp=gethostbyname(hostname))==NULL)
     { perror("get host name error\n");
       return -1;
     }

  if ((Sock_Fd=socket(AF_INET,SOCK_STREAM,0))<0)
     { perror("socket error\n");
       return -2;
     }


memset(&name,0,sizeof(struct sockaddr_in));
name.sin_family = AF_INET;
name.sin_port = htons(portid);
ptr = (struct in_addr *) hp->h_addr_list[0];
memcpy(&name.sin_addr.s_addr,hp->h_addr_list[0], hp->h_length);
len = sizeof(struct sockaddr_in);


if (connect(Sock_Fd,(struct sockaddr *) &name, len) <0) 
   { perror("connect error\n");
     return -3;
   }
return Sock_Fd;
}

void repl_chn(unsigned char *str, int len)
{ int i;
  for(i=0; i<len; i++)
     if (str[i] == 0x82)
        str[i] = ' ';
  return;
}

int dete_chn(unsigned char *str, int len)
{ unsigned char temp[MAX_STR];
  int i,j;
  memcpy(temp, str, len);
  memset(str, 0x0,(3*len)/2);
  i=0;
  j=0;
  while(i<len)
   { if (temp[i] > 0x80)
      { str[j] = 0x82;
        str[j+1] = temp[i];
        str[j+2] = temp[i+1];
        j+=2;
        i++;
      }
     else
       str[j] = temp[i];
     j++;
     i++;
   }
  return j;
}

void dele_chn(unsigned char *str)
{ int i,j;
  i=strlen((char *)str)-2;
  while(i>=0)
   { if (str[i] == 0x82 || str[i] == 0x0D)
           strcpy( (char *) str+i, (char *)str+i+1);
     i--;
   }
}

int scan_data(int flag) 
{  int rec_no, cur_time;
   rec_no =0; 
   if (flag)  
      /* EXEC SQL OPEN postcur; */ 

{
      struct sqlexd sqlstm;

      sqlstm.sqlvsn = 8;
      sqlstm.arrsiz = 3;
      sqlstm.stmt = sq0002;
      sqlstm.iters = (unsigned int  )1;
      sqlstm.offset = (unsigned int  )42;
      sqlstm.cud = sqlcud0;
      sqlstm.sqlest = (unsigned char  *)&sqlca;
      sqlstm.sqlety = (unsigned short)0;
      sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
      if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
   else
      /* EXEC SQL OPEN postscur; */ 

{
      struct sqlexd sqlstm;

      sqlstm.sqlvsn = 8;
      sqlstm.arrsiz = 3;
      sqlstm.stmt = sq0003;
      sqlstm.iters = (unsigned int  )1;
      sqlstm.offset = (unsigned int  )56;
      sqlstm.cud = sqlcud0;
      sqlstm.sqlest = (unsigned char  *)&sqlca;
      sqlstm.sqlety = (unsigned short)0;
      sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
      if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
   cur_time = disp_clock(en_no*7+7,60);
   while(rec_no < MAX_TRAN)
   { if (flag)
        { /* EXEC SQL FETCH postcur INTO :m_sysid,:m_trantype,:m_callno, 
                           :m_opr,:m_trandate,:m_content,:m_rowid; */ 

{
          struct sqlexd sqlstm;

          sqlstm.sqlvsn = 8;
          sqlstm.arrsiz = 7;
          sqlstm.iters = (unsigned int  )1;
          sqlstm.offset = (unsigned int  )70;
          sqlstm.cud = sqlcud0;
          sqlstm.sqlest = (unsigned char  *)&sqlca;
          sqlstm.sqlety = (unsigned short)0;
          sqlstm.sqhstv[0] = (unsigned char  *)m_sysid;
          sqlstm.sqhstl[0] = (unsigned long )2;
          sqlstm.sqindv[0] = (         short *)0;
          sqlstm.sqharm[0] = (unsigned long )0;
          sqlstm.sqhstv[1] = (unsigned char  *)m_trantype;
          sqlstm.sqhstl[1] = (unsigned long )2;
          sqlstm.sqindv[1] = (         short *)0;
          sqlstm.sqharm[1] = (unsigned long )0;
          sqlstm.sqhstv[2] = (unsigned char  *)m_callno;
          sqlstm.sqhstl[2] = (unsigned long )16;
          sqlstm.sqindv[2] = (         short *)0;
          sqlstm.sqharm[2] = (unsigned long )0;
          sqlstm.sqhstv[3] = (unsigned char  *)m_opr;
          sqlstm.sqhstl[3] = (unsigned long )9;
          sqlstm.sqindv[3] = (         short *)0;
          sqlstm.sqharm[3] = (unsigned long )0;
          sqlstm.sqhstv[4] = (unsigned char  *)m_trandate;
          sqlstm.sqhstl[4] = (unsigned long )15;
          sqlstm.sqindv[4] = (         short *)0;
          sqlstm.sqharm[4] = (unsigned long )0;
          sqlstm.sqhstv[5] = (unsigned char  *)m_content;
          sqlstm.sqhstl[5] = (unsigned long )701;
          sqlstm.sqindv[5] = (         short *)0;
          sqlstm.sqharm[5] = (unsigned long )0;
          sqlstm.sqhstv[6] = (unsigned char  *)m_rowid;
          sqlstm.sqhstl[6] = (unsigned long )19;
          sqlstm.sqindv[6] = (         short *)0;
          sqlstm.sqharm[6] = (unsigned long )0;
          sqlstm.sqphsv = sqlstm.sqhstv;
          sqlstm.sqphsl = sqlstm.sqhstl;
          sqlstm.sqpind = sqlstm.sqindv;
          sqlstm.sqparm = sqlstm.sqharm;
          sqlstm.sqparc = sqlstm.sqharc;
          sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
          if (sqlca.sqlcode == 1403) break;
          if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
        }
     else
       {  /* EXEC SQL FETCH postscur INTO :m_sysid,:m_trantype,:m_callno, 
                       :m_opr, :m_trandate, :m_content, :m_rowid; */ 

{
          struct sqlexd sqlstm;

          sqlstm.sqlvsn = 8;
          sqlstm.arrsiz = 7;
          sqlstm.iters = (unsigned int  )1;
          sqlstm.offset = (unsigned int  )112;
          sqlstm.cud = sqlcud0;
          sqlstm.sqlest = (unsigned char  *)&sqlca;
          sqlstm.sqlety = (unsigned short)0;
          sqlstm.sqhstv[0] = (unsigned char  *)m_sysid;
          sqlstm.sqhstl[0] = (unsigned long )2;
          sqlstm.sqindv[0] = (         short *)0;
          sqlstm.sqharm[0] = (unsigned long )0;
          sqlstm.sqhstv[1] = (unsigned char  *)m_trantype;
          sqlstm.sqhstl[1] = (unsigned long )2;
          sqlstm.sqindv[1] = (         short *)0;
          sqlstm.sqharm[1] = (unsigned long )0;
          sqlstm.sqhstv[2] = (unsigned char  *)m_callno;
          sqlstm.sqhstl[2] = (unsigned long )16;
          sqlstm.sqindv[2] = (         short *)0;
          sqlstm.sqharm[2] = (unsigned long )0;
          sqlstm.sqhstv[3] = (unsigned char  *)m_opr;
          sqlstm.sqhstl[3] = (unsigned long )9;
          sqlstm.sqindv[3] = (         short *)0;
          sqlstm.sqharm[3] = (unsigned long )0;
          sqlstm.sqhstv[4] = (unsigned char  *)m_trandate;
          sqlstm.sqhstl[4] = (unsigned long )15;
          sqlstm.sqindv[4] = (         short *)0;
          sqlstm.sqharm[4] = (unsigned long )0;
          sqlstm.sqhstv[5] = (unsigned char  *)m_content;
          sqlstm.sqhstl[5] = (unsigned long )701;
          sqlstm.sqindv[5] = (         short *)0;
          sqlstm.sqharm[5] = (unsigned long )0;
          sqlstm.sqhstv[6] = (unsigned char  *)m_rowid;
          sqlstm.sqhstl[6] = (unsigned long )19;
          sqlstm.sqindv[6] = (         short *)0;
          sqlstm.sqharm[6] = (unsigned long )0;
          sqlstm.sqphsv = sqlstm.sqhstv;
          sqlstm.sqphsl = sqlstm.sqhstl;
          sqlstm.sqpind = sqlstm.sqindv;
          sqlstm.sqparm = sqlstm.sqharm;
          sqlstm.sqparc = sqlstm.sqharc;
          sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
          if (sqlca.sqlcode == 1403) break;
          if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
       }
     if (m_sysid[0] != sys_id[0])
        continue;
     if ((m_trantype[0] == 'P' || m_trantype[0] == 'L') && (cur_time>1320 || cur_time < 480))
     {  /* EXEC SQL UPDATE bms.postdata
                SET RESPCODE = '-9', 
                    POSTTIME = SYSDATE,
                    CONTENT  = 'TIME OVERNIGHT !'
                WHERE ROWID=:m_rowid; */ 

{
        struct sqlexd sqlstm;

        sqlstm.sqlvsn = 8;
        sqlstm.arrsiz = 7;
        sqlstm.stmt = "update bms.postdata  set RESPCODE='-9',POSTTIME=sysd\
ate ,CONTENT='TIME OVERNIGHT !' where ROWID=:b0";
        sqlstm.iters = (unsigned int  )1;
        sqlstm.offset = (unsigned int  )154;
        sqlstm.cud = sqlcud0;
        sqlstm.sqlest = (unsigned char  *)&sqlca;
        sqlstm.sqlety = (unsigned short)0;
        sqlstm.sqhstv[0] = (unsigned char  *)m_rowid;
        sqlstm.sqhstl[0] = (unsigned long )19;
        sqlstm.sqindv[0] = (         short *)0;
        sqlstm.sqharm[0] = (unsigned long )0;
        sqlstm.sqphsv = sqlstm.sqhstv;
        sqlstm.sqphsl = sqlstm.sqhstl;
        sqlstm.sqpind = sqlstm.sqindv;
        sqlstm.sqparm = sqlstm.sqharm;
        sqlstm.sqparc = sqlstm.sqharc;
        sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
        if (sqlca.sqlcode == 1403) break;
        if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


        rec_no++;
        continue;
     }
     sprintf(tmp_buf,"%s %s%s%s%s",m_trandate,m_trantype,m_callno,m_opr,m_content);   
     if (m_trantype[0] != 'W' && m_trantype[0] !='M')
        tmp_buf[79]='\0';
     put_scr_mem(en_no*7+3,5, NULL_STR);
     put_scr_mem(en_no*7+3,5, tmp_buf);
     if (m_trantype[0] != 'P' && m_trantype[0] != 'L' && m_trantype[0] !='O' && m_trantype[0] !='G' && m_trantype[0] !='N' && m_trantype[0] !='I')
      { lseek(Log_Fd, 0L, SEEK_END); 
        write(Log_Fd, tmp_buf, strlen(tmp_buf));
        write(Log_Fd, "\n", 1);
      }
     if (process_rec() > 0)   
     { /* EXEC SQL UPDATE bms.postdata
                SET RESPCODE = '00', 
                    POSTTIME = SYSDATE 
                WHERE ROWID=:m_rowid; */ 

{
       struct sqlexd sqlstm;

       sqlstm.sqlvsn = 8;
       sqlstm.arrsiz = 7;
       sqlstm.stmt = "update bms.postdata  set RESPCODE='00',POSTTIME=sysda\
te  where ROWID=:b0";
       sqlstm.iters = (unsigned int  )1;
       sqlstm.offset = (unsigned int  )172;
       sqlstm.cud = sqlcud0;
       sqlstm.sqlest = (unsigned char  *)&sqlca;
       sqlstm.sqlety = (unsigned short)0;
       sqlstm.sqhstv[0] = (unsigned char  *)m_rowid;
       sqlstm.sqhstl[0] = (unsigned long )19;
       sqlstm.sqindv[0] = (         short *)0;
       sqlstm.sqharm[0] = (unsigned long )0;
       sqlstm.sqphsv = sqlstm.sqhstv;
       sqlstm.sqphsl = sqlstm.sqhstl;
       sqlstm.sqpind = sqlstm.sqindv;
       sqlstm.sqparm = sqlstm.sqharm;
       sqlstm.sqparc = sqlstm.sqharc;
       sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
       if (sqlca.sqlcode == 1403) break;
       if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


     }
     else
     { if (flag)
        /* EXEC SQL UPDATE bms.postdata
                SET RESPCODE = 'S', 
                    POSTTIME = SYSDATE,
                    MSG_ID   = :m_seqno 
                WHERE ROWID=:m_rowid; */ 

{
        struct sqlexd sqlstm;

        sqlstm.sqlvsn = 8;
        sqlstm.arrsiz = 7;
        sqlstm.stmt = "update bms.postdata  set RESPCODE='S',POSTTIME=sysda\
te ,MSG_ID=:b0 where ROWID=:b1";
        sqlstm.iters = (unsigned int  )1;
        sqlstm.offset = (unsigned int  )190;
        sqlstm.cud = sqlcud0;
        sqlstm.sqlest = (unsigned char  *)&sqlca;
        sqlstm.sqlety = (unsigned short)0;
        sqlstm.sqhstv[0] = (unsigned char  *)m_seqno;
        sqlstm.sqhstl[0] = (unsigned long )5;
        sqlstm.sqindv[0] = (         short *)0;
        sqlstm.sqharm[0] = (unsigned long )0;
        sqlstm.sqhstv[1] = (unsigned char  *)m_rowid;
        sqlstm.sqhstl[1] = (unsigned long )19;
        sqlstm.sqindv[1] = (         short *)0;
        sqlstm.sqharm[1] = (unsigned long )0;
        sqlstm.sqphsv = sqlstm.sqhstv;
        sqlstm.sqphsl = sqlstm.sqhstl;
        sqlstm.sqpind = sqlstm.sqindv;
        sqlstm.sqparm = sqlstm.sqharm;
        sqlstm.sqparc = sqlstm.sqharc;
        sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
        if (sqlca.sqlcode == 1403) break;
        if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


       else
        /* EXEC SQL UPDATE bms.postdata
                SET POSTTIME = SYSDATE,
                    MSG_ID   = :m_seqno
                WHERE ROWID=:m_rowid; */ 

{
        struct sqlexd sqlstm;

        sqlstm.sqlvsn = 8;
        sqlstm.arrsiz = 7;
        sqlstm.stmt = "update bms.postdata  set POSTTIME=sysdate ,MSG_ID=:b\
0 where ROWID=:b1";
        sqlstm.iters = (unsigned int  )1;
        sqlstm.offset = (unsigned int  )212;
        sqlstm.cud = sqlcud0;
        sqlstm.sqlest = (unsigned char  *)&sqlca;
        sqlstm.sqlety = (unsigned short)0;
        sqlstm.sqhstv[0] = (unsigned char  *)m_seqno;
        sqlstm.sqhstl[0] = (unsigned long )5;
        sqlstm.sqindv[0] = (         short *)0;
        sqlstm.sqharm[0] = (unsigned long )0;
        sqlstm.sqhstv[1] = (unsigned char  *)m_rowid;
        sqlstm.sqhstl[1] = (unsigned long )19;
        sqlstm.sqindv[1] = (         short *)0;
        sqlstm.sqharm[1] = (unsigned long )0;
        sqlstm.sqphsv = sqlstm.sqhstv;
        sqlstm.sqphsl = sqlstm.sqhstl;
        sqlstm.sqpind = sqlstm.sqindv;
        sqlstm.sqparm = sqlstm.sqharm;
        sqlstm.sqparc = sqlstm.sqharc;
        sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
        if (sqlca.sqlcode == 1403) break;
        if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


     }
     rec_no++;
   }
   if (flag)
      /* EXEC SQL CLOSE postcur; */ 

{
      struct sqlexd sqlstm;

      sqlstm.sqlvsn = 8;
      sqlstm.arrsiz = 7;
      sqlstm.iters = (unsigned int  )1;
      sqlstm.offset = (unsigned int  )234;
      sqlstm.cud = sqlcud0;
      sqlstm.sqlest = (unsigned char  *)&sqlca;
      sqlstm.sqlety = (unsigned short)0;
      sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
      if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


   else 
      /* EXEC SQL CLOSE postscur; */ 

{
      struct sqlexd sqlstm;

      sqlstm.sqlvsn = 8;
      sqlstm.arrsiz = 7;
      sqlstm.iters = (unsigned int  )1;
      sqlstm.offset = (unsigned int  )248;
      sqlstm.cud = sqlcud0;
      sqlstm.sqlest = (unsigned char  *)&sqlca;
      sqlstm.sqlety = (unsigned short)0;
      sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
      if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


   if (rec_no)
      /* EXEC SQL COMMIT; */ 

{
      struct sqlexd sqlstm;

      sqlstm.sqlvsn = 8;
      sqlstm.arrsiz = 7;
      sqlstm.iters = (unsigned int  )1;
      sqlstm.offset = (unsigned int  )262;
      sqlstm.cud = sqlcud0;
      sqlstm.sqlest = (unsigned char  *)&sqlca;
      sqlstm.sqlety = (unsigned short)0;
      sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
      if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

       
   return rec_no;
} 

    	        
int init_para()
  { FILE *ftr;
    char err_file[50], log_file[50], dev_file[50],host_name[20]; 
    int port_no,i;
    open_scr_mem(1);
    if ((ftr = fopen(INIT_FILE, "r")) == NULL)
       return(0);
    for (i=1; i<=en_no; i++)
     if (fgets(tmp_buf, 80, ftr) == NULL)
       { put_scr_mem(en_no*7+7, 5, "Init_file is null. ");
         return(0);
       }
   sscanf(tmp_buf,"%s %s %s %d %s %s",sys_id,conn_str,host_name,&port_no,log_file,err_file);
   en_no--;
   if ((Sock_Fd=open_sock(port_no,host_name))<0)
    { put_scr_mem(en_no*7+7,5,"Open socket Failed!       ");
      return(0);
    }
   if ((Err_Fd = open(err_file, O_RDWR | O_CREAT, 0666)) < 0)
    { put_scr_mem(en_no*7+7,5,"Open Error File Failed!       ");
      return(0);
    }
   fclose(ftr);
   if ((Log_Fd = open(log_file, O_RDWR | O_CREAT, 0666)) < 0)
    { put_scr_mem(en_no*7+7,5,"Open Log File Failed!       ");
      return(0);
    }
    for (i=0; i<100; i++)
        strcpy(Ips_Str[i], DEF_IPS);
    if ((ftr = fopen("post_mupp.ips", "r")) != NULL)
     { put_scr_mem(en_no*7+7,5,"Handle IPS-STRING ! ");
       while (fgets(in_buf, 80, ftr) != NULL)
      { sscanf(in_buf, "%d", &i);
        memcpy(Ips_Str[i], &in_buf[3], strlen(DEF_IPS)+1); 
      }
      fclose(ftr);
     }
    if ((ftr = fopen("ctc_stat.ini", "r")) != NULL)
     { put_scr_mem(en_no*7+7,5,"Handle CTC-Transaction ! ");
       if (open_msg_que(8))
        { put_scr_mem(en_no*7+7,5,"Connect message queue fail !");
          return(0);
        }
       ctc_flag = 1;
       i = 0;
       while (fgets(in_buf, 80, ftr) != NULL)
      { sscanf(in_buf, "%d %d %s", &station[i].str, &station[i].no, station[i].ctc);
        i++;
      }
      max_station = i;
      fclose(ftr);
    }  
    if ((Ctc_Log_Fd = open("ctc.log", O_RDWR | O_CREAT, 0666)) < 0)
    { printf("Open Transaction Log File Failed: %s !\n", log_file);
      return(0);
    }
   
   lseek(Err_Fd, 0L, SEEK_END);
   lseek(Log_Fd, 0L, SEEK_END);

   init_scr_mem(en_no*7,en_no*7+7);
   put_scr_mem(0, 20, " **  Post Data To Stratus Mupp Monitor **");
   sprintf(tmp_buf, "  (%01d.%s)   Host:%s  Port:%04d", en_no+1,sys_id,host_name,port_no);
   put_scr_mem(en_no*7+2, 0, NULL_STR);
   put_scr_mem(en_no*7+3, 0, NULL_STR);
   put_scr_mem(en_no*7+4, 0, NULL_STR);
   put_scr_mem(en_no*7+5, 0, NULL_STR);
   put_scr_mem(en_no*7+6, 0, NULL_STR);
   put_scr_mem(en_no*7+7, 0, NULL_STR);
   put_scr_mem(en_no*7+2, 0, tmp_buf);
   put_scr_mem(en_no*7+3, 0, "SCAN:");
   put_scr_mem(en_no*7+4, 0, "SEND:");
   put_scr_mem(en_no*7+5, 0, "RECV:");
   put_scr_mem(en_no*7+6, 0, "UPD :");
   put_scr_mem(en_no*7+7, 0, "MSG :");
   for (i=0; i<MAX_MULTI; i++)
    { multi_tran[i].usage = 'N';
      multi_tran[i].count = 0;
      multi_tran[i].result[0] = '\0';
    }
   memcpy(mupp_head.mmm_type,"CMMM002MUPP0001PMFL", sizeof(Mupp_Head));  
   memset(in_buf, '\0', MAX_STR);
   return(1);
}

void sql_error(msg) 
char *msg;
{
    /* EXEC SQL WHENEVER SQLERROR CONTINUE; */ 
   

    put_scr_mem(en_no*7+7,0, msg);
    disp_clock(en_no*7+7,60);
    lseek(Err_Fd, 0L, SEEK_END); 
    write(Err_Fd, msg, strlen(msg));
    write(Err_Fd, tmp_buf, strlen(tmp_buf));
    write(Err_Fd, "\n", 1);
    close(Sock_Fd);
    /* EXEC SQL ROLLBACK RELEASE; */ 

{
    struct sqlexd sqlstm;

    sqlstm.sqlvsn = 8;
    sqlstm.arrsiz = 7;
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )276;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}

   
    if (init_flag) 
     { sleep(20);
       system("start_mupp &");
     }
    exit(1);
}


void alarm_handle()
 { put_scr_mem(en_no*7+7, 5, "Alarm Time-out!     ");
   alarm(0);
   disp_clock(en_no*7+7, 60);
   return;
 } 

void quit_handle()
 { put_scr_mem(en_no*7+7, 0, "User Abort, Quit Application !                        ");
   system("stty sane");
   /* EXEC SQL COMMIT WORK RELEASE; */ 

{
   struct sqlexd sqlstm;

   sqlstm.sqlvsn = 8;
   sqlstm.arrsiz = 7;
   sqlstm.iters = (unsigned int  )1;
   sqlstm.offset = (unsigned int  )290;
   sqlstm.cud = sqlcud0;
   sqlstm.sqlest = (unsigned char  *)&sqlca;
   sqlstm.sqlety = (unsigned short)0;
   sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}

 
   exit(1);
 } 

void mupp_hook_acc(char *in_str, char *str)
{ int i,j;
  char tmp[MAX_CONTENT];
  Mupp_Acc *mupp_ptr;
  Hook_Acc *hook_ptr;
  mupp_ptr = (Mupp_Acc *) in_str;
  hook_ptr = (Hook_Acc *) str;
  memset(str, ' ', sizeof(Hook_Acc));
  str[sizeof(Hook_Acc)]='\0';
  memcpy(tmp, mupp_ptr->actname1,sizeof(mupp_ptr->actname1));
  tmp[sizeof(mupp_ptr->actname1)]= '\0';
  dele_chn((unsigned char *)tmp);
  memcpy(hook_ptr->actname1, tmp, sizeof(hook_ptr->actname1)); 
  memcpy(tmp, mupp_ptr->actname2,sizeof(mupp_ptr->actname2));
  tmp[sizeof(mupp_ptr->actname2)]= '\0';
  dele_chn((unsigned char *)tmp);
  memcpy(hook_ptr->actname2, tmp, sizeof(hook_ptr->actname2)); 
  memcpy(hook_ptr->page_type,mupp_ptr->page_type,sizeof(hook_ptr->page_type));
  memcpy(hook_ptr->capcode1,mupp_ptr->capcode1,sizeof(hook_ptr->capcode1));
  memcpy(hook_ptr->capcode2,mupp_ptr->capcode2,sizeof(hook_ptr->capcode2));
  memcpy(hook_ptr->capcode3,mupp_ptr->capcode3,sizeof(hook_ptr->capcode3));
  memcpy(hook_ptr->pn_idx,mupp_ptr->pn_idx,sizeof(hook_ptr->pn_idx));
  memcpy(hook_ptr->format,mupp_ptr->format,sizeof(hook_ptr->format));
  for (i=0; i<8; i++)
    { memcpy(tmp,&mupp_ptr->reg_sys[8*i],8);
      tmp[8] = '\0';
      dele_chn((unsigned char *)tmp);
      memcpy(&hook_ptr->reg_sys[4*i],tmp,4);
      for (j=0; j<8; j++)
       memcpy(&hook_ptr->reg_cha[i*32+4*j],&mupp_ptr->reg_cha[40*i+5*j+1],4);
    }
  memcpy(hook_ptr->in_pag,mupp_ptr->in_pag,sizeof(hook_ptr->in_pag));
  memcpy(hook_ptr->out_pag,mupp_ptr->out_pag,sizeof(hook_ptr->out_pag));
  memcpy(hook_ptr->def_cha,mupp_ptr->def_cha,sizeof(hook_ptr->def_cha));
  memcpy(hook_ptr->roam_cha,mupp_ptr->roam_cha,sizeof(hook_ptr->roam_cha));
  memcpy(hook_ptr->roam_start,mupp_ptr->roam_start,sizeof(hook_ptr->roam_start));
  memcpy(hook_ptr->roam_end,mupp_ptr->roam_end,sizeof(hook_ptr->roam_start));
  memcpy(hook_ptr->out_pwd,mupp_ptr->out_pwd,sizeof(hook_ptr->out_pwd));
  hook_ptr->group  = mupp_ptr->group;
  hook_ptr->duty   = mupp_ptr->duty;
  hook_ptr->status = mupp_ptr->status;
  hook_ptr->net_access  = mupp_ptr->net_access;
  memcpy(hook_ptr->ips_pn,"01",2);
  memcpy(tmp, mupp_ptr->i_len,sizeof(mupp_ptr->i_len));
  tmp[sizeof(mupp_ptr->i_len)] = '\0';
  i=atoi(tmp);
  memcpy(tmp, mupp_ptr->ins_note,i);
  tmp[i] = '\0';
  dele_chn((unsigned char *)tmp);
  memcpy(hook_ptr->instr, tmp, strlen(tmp)); 
  return;
}

int dete_mupp_acc(char *str)
{ Mupp_Acc *mupp_ptr;
  char tmp[4];
  mupp_ptr = (Mupp_Acc *) str;
  if (strlen(str)<500 || mupp_ptr->status != 'A')
     return 0;
/* memcpy(tmp, mupp_ptr->i_len,3);
  tmp[3] ='\0';
  if (atoi(tmp)==1)
  { sprintf(mupp_ptr->i_len, "000000%c",ETB);
    return 1;
  }
  else
     return 0; */
  memcpy(mupp_ptr->reg_cha, "9221 ",5);
  return 1;
}

int modi_mupp_acc(char *in_str, char *str)
{ int i,j;
  Hook_Acc *hook_ptr;
  Mupp_Acc *mupp_ptr;
  char tmp[MAX_CONTENT],note[MAX_CONTENT];
  hook_ptr = (Hook_Acc *) in_str;
  mupp_ptr = (Mupp_Acc *) str;
  if (hook_ptr->actname1[0] != '$')
   { memset(mupp_ptr->actname1,' ',sizeof(mupp_ptr->actname1)); 
     memcpy(tmp, hook_ptr->actname1,sizeof(hook_ptr->actname1));
     tmp[sizeof(hook_ptr->actname1)]= '\0';
     dete_chn((unsigned char *)tmp, strlen(tmp));
     memcpy(mupp_ptr->actname1, tmp, strlen(tmp)); 
   }
  if (hook_ptr->actname2[0] != '$')
   { memset(mupp_ptr->actname2,' ',sizeof(mupp_ptr->actname2)); 
     memcpy(tmp, hook_ptr->actname2,sizeof(hook_ptr->actname2));
     tmp[sizeof(hook_ptr->actname2)]= '\0';
     dete_chn((unsigned char *)tmp, strlen(tmp));
     memcpy(mupp_ptr->actname2, tmp, strlen(tmp)); 
   }
  if (hook_ptr->page_type[0]!='$')
   memcpy(mupp_ptr->page_type,hook_ptr->page_type,sizeof(hook_ptr->page_type));
  if (hook_ptr->capcode1[0]!='$')
   memcpy(mupp_ptr->capcode1,hook_ptr->capcode1,sizeof(hook_ptr->capcode1));
  if (hook_ptr->capcode2[0]!='$')
   memcpy(mupp_ptr->capcode2,hook_ptr->capcode2,sizeof(hook_ptr->capcode2));
  if (hook_ptr->capcode3[0]!='$')
   memcpy(mupp_ptr->capcode3,hook_ptr->capcode3,sizeof(hook_ptr->capcode3));
  if (hook_ptr->pn_idx[0]!='$')
   memcpy(mupp_ptr->pn_idx,hook_ptr->pn_idx,sizeof(hook_ptr->pn_idx));
  if (hook_ptr->format[0]!='$')
   memcpy(mupp_ptr->format,hook_ptr->format,sizeof(hook_ptr->format));
for (i=0; i<8; i++)
{ if (hook_ptr->reg_sys[4*i] != '$')
   {  strcpy(tmp, "        ");
      memcpy(tmp,&hook_ptr->reg_sys[4*i],4);
      dete_chn((unsigned char *)tmp, strlen(tmp));
      memcpy(&mupp_ptr->reg_sys[8*i],tmp, 8);
   }
  for (j=0; j<8; j++)
   if (hook_ptr->reg_cha[32*i+4*j] != '$')
   { memset(&mupp_ptr->reg_cha[40*i+5*j],' ',5);
     memcpy(&mupp_ptr->reg_cha[40*i+5*j],&hook_ptr->reg_cha[32*i+4*j],4);
   }
}
  if (hook_ptr->in_pag[0]!='$')
     memcpy(mupp_ptr->in_pag,hook_ptr->in_pag,sizeof(hook_ptr->in_pag));
  if (hook_ptr->out_pag[0]!='$')
     memcpy(mupp_ptr->out_pag,hook_ptr->out_pag,sizeof(hook_ptr->out_pag));
  if (hook_ptr->def_cha[0]!='$')
   memcpy(mupp_ptr->def_cha,hook_ptr->def_cha,sizeof(hook_ptr->def_cha));
  memcpy(mupp_ptr->pag_cha,"NNNNNNNN",sizeof(hook_ptr->def_cha));
  if (hook_ptr->roam_cha[0]!='$')
  { memcpy(mupp_ptr->roam_cha,mupp_ptr->roam_cha,sizeof(hook_ptr->roam_cha));
    memcpy(mupp_ptr->roam_start,hook_ptr->roam_start,sizeof(hook_ptr->roam_start));
    memcpy(mupp_ptr->roam_end,hook_ptr->roam_end,sizeof(hook_ptr->roam_start));
  }
  if ((unsigned char )hook_ptr->out_pwd[0] != '$')
  { memset(mupp_ptr->out_pwd,' ',sizeof(mupp_ptr->out_pwd));
    memcpy(mupp_ptr->out_pwd,hook_ptr->out_pwd,sizeof(hook_ptr->out_pwd));
  }
  if (hook_ptr->group != '$')
    mupp_ptr->group  = hook_ptr->group;
  if (hook_ptr->duty != '$')
    mupp_ptr->duty   = hook_ptr->duty;
  if (hook_ptr->status != '$')
     mupp_ptr->status = hook_ptr->status;
  if (hook_ptr->net_access != '$')
     mupp_ptr->net_access  = hook_ptr->net_access;    
  if (hook_ptr->instr[0] != '$')
   { memcpy(tmp, mupp_ptr->i_len,3);
     tmp[3] = '\0';
     i = atoi(tmp);
     memcpy(tmp, mupp_ptr->n_len,3);
     j = atoi(tmp);
     memcpy(note, mupp_ptr->ins_note+i,j);
     note[j] = '\0';
     memcpy(tmp, hook_ptr->instr,sizeof(hook_ptr->instr));
     tmp[sizeof(hook_ptr->instr)] = '\0';
     dete_chn((unsigned char *)tmp, strlen(tmp));
     i = strlen(tmp);
     sprintf(mupp_ptr->i_len,"%03d%03d%s%s",i,j,tmp,note);
   }
  if (hook_ptr->ips_pn[0] != '$')
   { memset(mupp_ptr->ips_mode, ' ', 273); 
     memcpy(tmp_buf,hook_ptr->ips_pn, 2);
     tmp_buf[2] = '\0';
     memcpy(mupp_ptr->ips_mode, Ips_Str[atoi(tmp_buf)], strlen(DEF_IPS)); 
     if (Ips_Str[atoi(tmp_buf)][strlen(DEF_IPS)] == 'N')
         mupp_ptr->allow_opr = 'N';
   }
  if (mupp_ptr->page_type[0]=='2' && mupp_ptr->page_type[1]=='1')
     mupp_ptr->ips_mode[0] = '1';
  i = strlen(str);
  str[i]=ETB;
  str[i+1]='\0';
  return strlen(str);
}

int hook_mupp_acc(char type, char *in_str, char *str)
{ int i,j;
  char tmp[MAX_CONTENT];
  Mupp_Acc *mupp_ptr;
  Hook_Acc *hook_ptr;
  hook_ptr = (Hook_Acc *) in_str;
  mupp_ptr = (Mupp_Acc *) str;
  memset(str, ' ', sizeof(Mupp_Acc));
  str[sizeof(Mupp_Acc)]='\0';
  if (type == 'W')
   { memcpy(mupp_ptr->roam_cha, PN_STR, 164); 
     memset(mupp_ptr->ips_mode, ' ', 273); 
     memcpy(tmp_buf,hook_ptr->ips_pn, 2);
     tmp_buf[2] = '\0';
     memcpy(mupp_ptr->ips_mode, Ips_Str[atoi(tmp_buf)], strlen(DEF_IPS)); 
     if (Ips_Str[atoi(tmp_buf)][strlen(DEF_IPS)] == 'N')
         mupp_ptr->allow_opr = 'N';
   }
  else
   { memset(mupp_ptr->roam_cha, 0x1F, 131); 
     memset(mupp_ptr->pag_mode, 0x1F, 378); 
   }
  memset(mupp_ptr->pag_mode, DEF_CHA, 40); 
  if ((unsigned char)hook_ptr->actname1[0] != '$')
   { memcpy(tmp, hook_ptr->actname1,sizeof(hook_ptr->actname1));
     tmp[sizeof(hook_ptr->actname1)]= '\0';
     dete_chn((unsigned char *)tmp, strlen(tmp));
     memcpy(mupp_ptr->actname1, tmp, strlen(tmp)); 
   }
  else 
     mupp_ptr->actname1[0] = 0x1F;
  if ((unsigned char)hook_ptr->actname2[0] != '$')
   { memcpy(tmp, hook_ptr->actname2,sizeof(hook_ptr->actname2));
     tmp[sizeof(hook_ptr->actname2)]= '\0';
     dete_chn((unsigned char *)tmp, strlen(tmp));
     memcpy(mupp_ptr->actname2, tmp, strlen(tmp)); 
   }
  else 
     mupp_ptr->actname2[0] = 0x1F;
  memcpy(mupp_ptr->page_type,hook_ptr->page_type,sizeof(hook_ptr->page_type));
  if (mupp_ptr->page_type[0]=='2' && mupp_ptr->page_type[1]=='1')
     mupp_ptr->ips_mode[0] = '1';
  memcpy(mupp_ptr->capcode1,hook_ptr->capcode1,sizeof(hook_ptr->capcode1));
  memcpy(mupp_ptr->capcode2,hook_ptr->capcode2,sizeof(hook_ptr->capcode2));
  memcpy(mupp_ptr->capcode3,hook_ptr->capcode3,sizeof(hook_ptr->capcode3));
  memcpy(mupp_ptr->pn_idx,hook_ptr->pn_idx,sizeof(hook_ptr->pn_idx));
  memcpy(mupp_ptr->format,hook_ptr->format,sizeof(hook_ptr->format));
  for (i=0; i<8; i++)
  {  strcpy(tmp, "        ");
     memcpy(tmp,&hook_ptr->reg_sys[4*i],4);
     dete_chn((unsigned char *)tmp, strlen(tmp));
     memcpy(&mupp_ptr->reg_sys[8*i],tmp,8); 
     memcpy(&mupp_ptr->reg_sys[8*i], &hook_ptr->reg_sys[4*i],4);
     for (j=0; j<8; j++)
         memcpy(&mupp_ptr->reg_cha[40*i+5*j],&hook_ptr->reg_cha[32*i+4*j],4);
  }
  memcpy(mupp_ptr->in_pag,hook_ptr->in_pag,sizeof(hook_ptr->in_pag));
  memcpy(mupp_ptr->out_pag,hook_ptr->out_pag,sizeof(hook_ptr->out_pag));
  memcpy(mupp_ptr->def_cha,hook_ptr->def_cha,sizeof(hook_ptr->def_cha));
  memcpy(mupp_ptr->pag_cha,"NNNNNNNN",sizeof(hook_ptr->def_cha));
/*memcpy(mupp_ptr->pag_cha,hook_ptr->def_cha,sizeof(hook_ptr->def_cha)); */
  memcpy(mupp_ptr->roam_cha,mupp_ptr->roam_cha,sizeof(hook_ptr->roam_cha));
  memcpy(mupp_ptr->roam_start,hook_ptr->roam_start,sizeof(hook_ptr->roam_start));
  memcpy(mupp_ptr->roam_end,hook_ptr->roam_end,sizeof(hook_ptr->roam_start));
  if ((unsigned char )hook_ptr->out_pwd[0] != 0x1F)
  { memset(mupp_ptr->out_pwd,' ',sizeof(mupp_ptr->out_pwd));
    memcpy(mupp_ptr->out_pwd,hook_ptr->out_pwd,sizeof(hook_ptr->out_pwd));
  }
  mupp_ptr->group  = hook_ptr->group;
  mupp_ptr->duty   = hook_ptr->duty;
  mupp_ptr->status = hook_ptr->status;
  mupp_ptr->net_access  = hook_ptr->net_access;    
  memcpy(tmp, hook_ptr->instr,sizeof(hook_ptr->instr));
  tmp[sizeof(hook_ptr->instr)] = '\0';
  dete_chn((unsigned char *)tmp, strlen(tmp));
  i = strlen(tmp); 
  if ((unsigned char )tmp[0] != 0x1F)
  { if (type == 'W')
     sprintf(mupp_ptr->i_len,"%03d000%s",i,tmp);   
    else
     sprintf(mupp_ptr->i_len,"%03d000%s",i,tmp);   
  }
  else
     sprintf(mupp_ptr->i_len,"%c  %c  %c",DEF_CHA,DEF_CHA,DEF_CHA);
  return strlen(str);
}
 
void handle_resp()        
{ Mupp_Msg *mupp_msg_ptr;
  Mupp_Rem *mupp_rem_ptr;
  Mupp_Mor *mupp_mor_ptr;
  Mupp_Grp *mupp_grp_ptr;
  Mupp_Acc *mupp_acc_ptr;
  int upd_rec,pack_len,len,s_len,i,j;

  upd_rec = 0;
  switch(m_trantype[0])
    { case 'R': if (atoi(m_respcode)==0)
                { mupp_hook_acc(in_buf+sizeof(Mupp_Head)+15, m_content);
                  get_post_callno(in_buf+sizeof(Mupp_Head), m_callno);
                  mupp_acc_ptr=(Mupp_Acc *) (in_buf+4);
/*                write(Log_Fd, mupp_acc_ptr->reg_sys, 64);
                  write(Log_Fd, "\n", 1);       
                  write(Log_Fd, mupp_acc_ptr->ips_mode, 273);
                  write(Log_Fd, "\n", 1);       
                  write(Log_Fd, in_buf+34, sizeof(Mupp_Acc));
                  write(Log_Fd, "\n", 1);    */
                }
                else
                   strcpy(m_content, error_msg[atoi(m_respcode)]);
                upd_rec = 1; 
                break;
      case 'T': if (atoi(m_respcode)==0)
                { memcpy(m_content,in_buf+sizeof(Mupp_Head)+50,300);
                  m_content[300] = '\0';
                  dele_chn((unsigned char *)m_content);
                  get_post_callno(in_buf+sizeof(Mupp_Head), m_callno);
                }
                else
                  strcpy(m_content, error_msg[atoi(m_respcode)]);
                upd_rec = 1;
                break;
      case 'A': if (atoi(m_respcode)==0)
                { memcpy(m_content,in_buf+sizeof(Mupp_Head)+15,sizeof(Mupp_Roam)); 
                  m_content[sizeof(Mupp_Roam)] = '\0';
                  dele_chn((unsigned char *)m_content);
                  get_post_callno(in_buf+sizeof(Mupp_Head), m_callno);
                }
                else
                  strcpy(m_content, error_msg[atoi(m_respcode)]);
                upd_rec = 1; 
                break;
      case 'U': if (atoi(m_respcode)==0)
                { get_post_callno(in_buf+sizeof(Mupp_Head), m_callno);
                  mupp_grp_ptr = (Mupp_Grp *) (in_buf+sizeof(Mupp_Head)+15);
                  memcpy(tmp_buf,  mupp_grp_ptr->actname1, 60);
                  tmp_buf[60] = '\0';
                  dele_chn((unsigned char *)tmp_buf);
                  memcpy(m_content,tmp_buf, 40);
                  m_content[40] = '\0';
                  memcpy(tmp_buf,  mupp_grp_ptr->number, 3);
                  tmp_buf[3] = '\0';
                  i = atoi(tmp_buf);
                  sprintf( m_content, "%s%03d",m_content,i);
                  for (j=0; j<i && strlen(m_content)<522; j++)
                   { get_post_callno(&mupp_grp_ptr->account[15*j], tmp_buf);
                     sprintf( m_content, "%s%s\n",m_content,tmp_buf);
                   }
                }
                else
                   strcpy(m_content, error_msg[atoi(m_respcode)]);
                upd_rec = 1; 
                break;
      case 'P': 
      case 'L': 
      case 'W': 
      case 'O': 
      case 'a': 
      case 'n': 
      case 'i': 
      case 'g': 
      case 'S': 
      case 't': 
      case 'u': 
      case 'D': upd_rec = 1; 
                break;
      case 'G': mupp_msg_ptr = (Mupp_Msg *) (in_buf + sizeof(Mupp_Head));
                i = atoi(m_seqno+1);
                if (atoi(m_respcode)==0)
                 { strcpy(tmp_buf,"   "); 
                   memcpy(tmp_buf,mupp_msg_ptr->m_len,3);
                   len = atoi(tmp_buf);
                   s_len = strlen(multi_tran[i].result);
                   if ((s_len+len+13) > MAX_CONTENT)
                   {  upd_rec = 1;
                      strcpy(m_content, multi_tran[i].result); 
                      multi_tran[i].usage = 'N';
                      break;
                   }
                   else
                   {  memcpy(multi_tran[i].result+s_len,mupp_msg_ptr->time,13);  
                      memcpy(multi_tran[i].result+s_len+13,mupp_msg_ptr->msg,len);  
                      multi_tran[i].result[s_len+13+len] = 0x0A;
                      multi_tran[i].result[s_len+13+len+1] = 0x0;
                      multi_tran[i].count++;
                      dele_chn((unsigned char *)multi_tran[i].result);
                   }
                   memcpy(in_buf+15,"MN",2);
                   in_buf[60] = ETB;
                   in_buf[61] = '\0';
                   pack_len = 61;
                   upd_rec = -1;
                 }
                else
                 { strcpy(m_content, multi_tran[i].result); 
                   multi_tran[i].usage = 'N';
                   strcpy(m_respcode, "00");
                   upd_rec = 1;
                 }
                break;
      case 'I': mupp_rem_ptr = (Mupp_Rem *) (in_buf + sizeof(Mupp_Head));
                i = atoi(m_seqno+1);
                if (atoi(m_respcode)==0)
                 { strcpy(tmp_buf,"   "); 
                   memcpy(tmp_buf,mupp_rem_ptr->m_len,3);
                   len = atoi(tmp_buf);
                   s_len = strlen(multi_tran[i].result);
                   if ((s_len+len+13) > MAX_CONTENT)
                   {  upd_rec = 1;
                      strcpy(m_content, multi_tran[i].result); 
                      multi_tran[i].usage = 'N';
                      break;
                   }
                   else
                   {  memcpy(multi_tran[i].result+s_len,mupp_rem_ptr->time,13);  
                      memcpy(multi_tran[i].result+s_len+13,mupp_rem_ptr->msg,len);  
                      multi_tran[i].result[s_len+13+len] = 0x0A;
                      multi_tran[i].result[s_len+13+len+1] = 0x0;
                      multi_tran[i].count++;
                      dele_chn((unsigned char *)multi_tran[i].result);
                   }
                   memcpy(in_buf+15,"RN",2);
                   in_buf[47] = ETB;
                   in_buf[48] = '\0';
                   pack_len = 48;
                   upd_rec = -1;
                 }
                else
                 { strcpy(m_content, multi_tran[i].result); 
                   multi_tran[i].usage = 'N';
                   strcpy(m_respcode, "00");
                   upd_rec = 1;
                 }
                break;
      case 'r': i = atoi(m_seqno+1);
                if (atoi(m_respcode)==0)
                 { if (dete_mupp_acc(in_buf + sizeof(Mupp_Head)+15))
                     memcpy(in_buf+15,"AM",2);
                   else
                   {  memcpy(in_buf+15,"AN",2);
                      in_buf[34] = ETB;
                      in_buf[35] = '\0';
                   }
                   pack_len = strlen(in_buf);
                   upd_rec = -1;
                 }
                else
                 { multi_tran[i].usage = 'N';
                   upd_rec = 1;
                 }
                break;
      case 'M': i = atoi(m_seqno+1);
                if (atoi(m_respcode)==0 && multi_tran[i].count== 0)
                 { modi_mupp_acc(multi_tran[i].result, (in_buf + sizeof(Mupp_Head)+15));
                   memcpy(in_buf+15,"AM",2);
                   multi_tran[i].count = 1;
                   pack_len = strlen(in_buf);
                   upd_rec = -1;
                 }
                else
                 { multi_tran[i].usage = 'N';
                   upd_rec = 1;
                 }
                break;
      case 'N': mupp_mor_ptr = (Mupp_Mor *) (in_buf + sizeof(Mupp_Head));
                i = atoi(m_seqno+1);
                if (atoi(m_respcode)==0)
                 { s_len = strlen(multi_tran[i].result);
                   if ((s_len+48) > MAX_CONTENT)
                   {  upd_rec = 1;
                      strcpy(m_content, multi_tran[i].result); 
                      multi_tran[i].usage = 'N';
                      break;
                   }
                   else
                   {  memcpy(multi_tran[i].result+s_len,mupp_mor_ptr->time,48);                       multi_tran[i].result[s_len+48] = 0x0A;
                      multi_tran[i].result[s_len+49] = 0x0;
                      multi_tran[i].count++;
                   }
                   memcpy(in_buf+15,"CN",2);
                   in_buf[47] = ETB;
                   in_buf[48] = '\0';
                   pack_len = 48;
                   upd_rec = -1;
                 }
                else
                 { strcpy(m_content, multi_tran[i].result); 
                   multi_tran[i].usage = 'N';
                   strcpy(m_respcode, "00");
                   upd_rec = 1;
                 }
                break;
    others: return;
  } 
  if (upd_rec < 0)
   { in_buf[pack_len] = '\0'; 
     if (write_sock(in_buf,pack_len,5)<0)
     { write(Err_Fd, "#", 1);
       put_scr_mem(en_no*7+7, 5, "Write Socket Error. Restart Task! ");
       sql_error("Write Socket Error ");
     }             
     else
     { Tot_Send++;
       return;
     }
   }   
  while(upd_rec>0)
    { sprintf(tmp_buf, "%s%s%s%s",m_respcode,m_seqno,m_callno,m_content);
      if ((i=atoi(m_respcode))>0 && m_trantype[0]!='D' && m_trantype[0]!='R')
         { lseek(Err_Fd, 0L, SEEK_END); 
           write(Err_Fd, tmp_buf, strlen(tmp_buf));
           write(Err_Fd, error_msg[i], strlen(tmp_buf));
           write(Err_Fd, "\n", 1);
           Tot_Err++;
         }
      put_scr_mem(en_no*7+6, 5, NULL_STR);
      put_scr_mem(en_no*7+6, 5, tmp_buf);
      upd_rec--;
      if ((m_trantype[0]=='R'||m_trantype[0]=='A'|| m_trantype[0]=='U'||m_trantype[0]=='N'||m_trantype[0]=='I'||m_trantype[0]=='G' || m_trantype[0]=='T') && atoi(m_respcode)==0)
       if (m_opr[1] != '%')
         /* EXEC SQL UPDATE BMS.POSTDATA
                  SET RESPCODE= :m_respcode,       
                  POSTTIME=SYSDATE,
                  CONTENT = :m_content,
                  MSG_ID = ' '
               WHERE MSG_ID = :m_seqno and SYSID=:sys_id; */ 

{
         struct sqlexd sqlstm;

         sqlstm.sqlvsn = 8;
         sqlstm.arrsiz = 7;
         sqlstm.stmt = "update BMS.POSTDATA  set RESPCODE=:b0,POSTTIME=sysd\
ate ,CONTENT=:b1,MSG_ID=' ' where (MSG_ID=:b2 and SYSID=:b3)";
         sqlstm.iters = (unsigned int  )1;
         sqlstm.offset = (unsigned int  )304;
         sqlstm.cud = sqlcud0;
         sqlstm.sqlest = (unsigned char  *)&sqlca;
         sqlstm.sqlety = (unsigned short)0;
         sqlstm.sqhstv[0] = (unsigned char  *)m_respcode;
         sqlstm.sqhstl[0] = (unsigned long )3;
         sqlstm.sqindv[0] = (         short *)0;
         sqlstm.sqharm[0] = (unsigned long )0;
         sqlstm.sqhstv[1] = (unsigned char  *)m_content;
         sqlstm.sqhstl[1] = (unsigned long )701;
         sqlstm.sqindv[1] = (         short *)0;
         sqlstm.sqharm[1] = (unsigned long )0;
         sqlstm.sqhstv[2] = (unsigned char  *)m_seqno;
         sqlstm.sqhstl[2] = (unsigned long )5;
         sqlstm.sqindv[2] = (         short *)0;
         sqlstm.sqharm[2] = (unsigned long )0;
         sqlstm.sqhstv[3] = (unsigned char  *)sys_id;
         sqlstm.sqhstl[3] = (unsigned long )2;
         sqlstm.sqindv[3] = (         short *)0;
         sqlstm.sqharm[3] = (unsigned long )0;
         sqlstm.sqphsv = sqlstm.sqhstv;
         sqlstm.sqphsl = sqlstm.sqhstl;
         sqlstm.sqpind = sqlstm.sqindv;
         sqlstm.sqparm = sqlstm.sqharm;
         sqlstm.sqparc = sqlstm.sqharc;
         sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
         if (sqlca.sqlcode == 1403) break;
}


       else
         /* EXEC SQL UPDATE BMS.POSTDATA
                  SET RESPCODE= :m_respcode,       
                  POSTTIME=SYSDATE,
                  CONTENT = :m_content,
                  MSG_ID = ' ',
                  READFLAG='Y'
               WHERE MSG_ID = :m_seqno and SYSID=:sys_id; */ 

{
         struct sqlexd sqlstm;

         sqlstm.sqlvsn = 8;
         sqlstm.arrsiz = 7;
         sqlstm.stmt = "update BMS.POSTDATA  set RESPCODE=:b0,POSTTIME=sysd\
ate ,CONTENT=:b1,MSG_ID=' ',READFLAG='Y' where (MSG_ID=:b2 and SYSID=:b3)";
         sqlstm.iters = (unsigned int  )1;
         sqlstm.offset = (unsigned int  )334;
         sqlstm.cud = sqlcud0;
         sqlstm.sqlest = (unsigned char  *)&sqlca;
         sqlstm.sqlety = (unsigned short)0;
         sqlstm.sqhstv[0] = (unsigned char  *)m_respcode;
         sqlstm.sqhstl[0] = (unsigned long )3;
         sqlstm.sqindv[0] = (         short *)0;
         sqlstm.sqharm[0] = (unsigned long )0;
         sqlstm.sqhstv[1] = (unsigned char  *)m_content;
         sqlstm.sqhstl[1] = (unsigned long )701;
         sqlstm.sqindv[1] = (         short *)0;
         sqlstm.sqharm[1] = (unsigned long )0;
         sqlstm.sqhstv[2] = (unsigned char  *)m_seqno;
         sqlstm.sqhstl[2] = (unsigned long )5;
         sqlstm.sqindv[2] = (         short *)0;
         sqlstm.sqharm[2] = (unsigned long )0;
         sqlstm.sqhstv[3] = (unsigned char  *)sys_id;
         sqlstm.sqhstl[3] = (unsigned long )2;
         sqlstm.sqindv[3] = (         short *)0;
         sqlstm.sqharm[3] = (unsigned long )0;
         sqlstm.sqphsv = sqlstm.sqhstv;
         sqlstm.sqphsl = sqlstm.sqhstl;
         sqlstm.sqpind = sqlstm.sqindv;
         sqlstm.sqparm = sqlstm.sqharm;
         sqlstm.sqparc = sqlstm.sqharc;
         sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
         if (sqlca.sqlcode == 1403) break;
}


      else
         if (m_opr[1] != '%')
            /* EXEC SQL UPDATE BMS.POSTDATA
                  SET RESPCODE= :m_respcode,       
                  POSTTIME=SYSDATE,
                  MSG_ID = ' '
               WHERE MSG_ID = :m_seqno and SYSID=:sys_id; */ 

{
            struct sqlexd sqlstm;

            sqlstm.sqlvsn = 8;
            sqlstm.arrsiz = 7;
            sqlstm.stmt = "update BMS.POSTDATA  set RESPCODE=:b0,POSTTIME=s\
ysdate ,MSG_ID=' ' where (MSG_ID=:b1 and SYSID=:b2)";
            sqlstm.iters = (unsigned int  )1;
            sqlstm.offset = (unsigned int  )364;
            sqlstm.cud = sqlcud0;
            sqlstm.sqlest = (unsigned char  *)&sqlca;
            sqlstm.sqlety = (unsigned short)0;
            sqlstm.sqhstv[0] = (unsigned char  *)m_respcode;
            sqlstm.sqhstl[0] = (unsigned long )3;
            sqlstm.sqindv[0] = (         short *)0;
            sqlstm.sqharm[0] = (unsigned long )0;
            sqlstm.sqhstv[1] = (unsigned char  *)m_seqno;
            sqlstm.sqhstl[1] = (unsigned long )5;
            sqlstm.sqindv[1] = (         short *)0;
            sqlstm.sqharm[1] = (unsigned long )0;
            sqlstm.sqhstv[2] = (unsigned char  *)sys_id;
            sqlstm.sqhstl[2] = (unsigned long )2;
            sqlstm.sqindv[2] = (         short *)0;
            sqlstm.sqharm[2] = (unsigned long )0;
            sqlstm.sqphsv = sqlstm.sqhstv;
            sqlstm.sqphsl = sqlstm.sqhstl;
            sqlstm.sqpind = sqlstm.sqindv;
            sqlstm.sqparm = sqlstm.sqharm;
            sqlstm.sqparc = sqlstm.sqharc;
            sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
            if (sqlca.sqlcode == 1403) break;
}


         else
           /* EXEC SQL DELETE BMS.POSTDATA
               WHERE MSG_ID = :m_seqno and SYSID=:sys_id; */ 

{
           struct sqlexd sqlstm;

           sqlstm.sqlvsn = 8;
           sqlstm.arrsiz = 7;
           sqlstm.stmt = "delete  from BMS.POSTDATA  where (MSG_ID=:b0 and \
SYSID=:b1)";
           sqlstm.iters = (unsigned int  )1;
           sqlstm.offset = (unsigned int  )390;
           sqlstm.cud = sqlcud0;
           sqlstm.sqlest = (unsigned char  *)&sqlca;
           sqlstm.sqlety = (unsigned short)0;
           sqlstm.sqhstv[0] = (unsigned char  *)m_seqno;
           sqlstm.sqhstl[0] = (unsigned long )5;
           sqlstm.sqindv[0] = (         short *)0;
           sqlstm.sqharm[0] = (unsigned long )0;
           sqlstm.sqhstv[1] = (unsigned char  *)sys_id;
           sqlstm.sqhstl[1] = (unsigned long )2;
           sqlstm.sqindv[1] = (         short *)0;
           sqlstm.sqharm[1] = (unsigned long )0;
           sqlstm.sqphsv = sqlstm.sqhstv;
           sqlstm.sqphsl = sqlstm.sqhstl;
           sqlstm.sqpind = sqlstm.sqindv;
           sqlstm.sqparm = sqlstm.sqharm;
           sqlstm.sqparc = sqlstm.sqharc;
           sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
           if (sqlca.sqlcode == 1403) break;
}

     
/*         EXEC SQL UPDATE BMS.POSTDATA
                  SET RESPCODE= :m_respcode,
                  POSTTIME=SYSDATE,
                  MSG_ID = ' ',
                  READFLAG='Y'
               WHERE MSG_ID = :m_seqno and SYSID=:sys_id;   */
    }
    return;
}

int recv_mupp_data()
{ int recv_len, recv_rec,i,begin, lef_len;
  recv_rec = 0;
  if ((recv_len=read_sock_pkt(sock_buf,MAX_DATA,2))>0)
   { if (strncmp(sock_buf, "CMMM", 4))
        sql_error("Packet Header Error");
     sock_buf[recv_len]='\0'; 
     put_scr_mem(en_no*7+5,5, NULL_STR); 
     put_scr_mem(en_no*7+5,5, sock_buf); 
     lef_len = strlen(in_buf);
     begin = 0;
     for (i=0; i<recv_len; i++)
     { if (sock_buf[i] == ETB)
        { memcpy(in_buf+lef_len, sock_buf+begin, (i-begin)); 
          put_scr_mem(en_no*7+5,5, NULL_STR); 
          put_scr_mem(en_no*7+5,5, in_buf); 
          begin = i+1;
          m_content[0] = '\0';
          if (strlen(in_buf) >= sizeof(Mupp_Head)) 
           { memcpy(mupp_head.mmm_type, in_buf, sizeof(Mupp_Head));
             memcpy(m_respcode,mupp_head.type_resp, sizeof(mupp_head.type_resp));
             memcpy(m_seqno,mupp_head.seq_no, sizeof(mupp_head.seq_no));
             memcpy(m_opr,mupp_head.opr, sizeof(mupp_head.opr));
             m_trantype[0] = mupp_head.seq_no[0];
             if (m_respcode[1]==' ' && m_respcode[0] == '0')
                m_respcode[1]='0';
             handle_resp();
           }
          memset(in_buf, '\0',MAX_STR);
          recv_rec++;
        }
     }
    memcpy(in_buf, sock_buf+i, i-begin);
    if (recv_rec > 0)
      /* EXEC SQL COMMIT; */ 

{
      struct sqlexd sqlstm;

      sqlstm.sqlvsn = 8;
      sqlstm.arrsiz = 7;
      sqlstm.iters = (unsigned int  )1;
      sqlstm.offset = (unsigned int  )412;
      sqlstm.cud = sqlcud0;
      sqlstm.sqlest = (unsigned char  *)&sqlca;
      sqlstm.sqlety = (unsigned short)0;
      sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}

    
   }
   return recv_rec;
}

int process_rec()
{ int i,pack_len,len,p_type, p_tone,j;
  char status;
  Hook_Acc *tmp;
  Mupp_Roam *mupp_roam;  
  char pagerid[20], tmp_str[MAX_STR];
  memcpy(mupp_head.opr, m_opr, sizeof(mupp_head.opr));
  get_mupp_callno(m_callno, pagerid);
  memset(sock_buf, 0x0, MAX_DATA);
  switch(m_trantype[0])
  { case 'R': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"AR",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
              pack_len += 16;
              break;
    case 'A': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"AR",2);
              strncpy(mupp_head.mode,"RM",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
              pack_len += 16;
              break;
    case 'a': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"AM",2);
              strncpy(mupp_head.mode,"RM",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              m_content[sizeof(Mupp_Roam)] = '\0';  
              mupp_roam =(Mupp_Roam *) m_content;  
              memcpy(msg_buf,mupp_roam->reg_sys,8);
              dete_chn((unsigned char *)msg_buf, 8);
              memcpy(mupp_roam->reg_sys,msg_buf,8);
              sprintf(sock_buf+pack_len, "%s%s%c", pagerid,m_content,ETB);
              pack_len += 16+sizeof(Mupp_Roam);
              break;
    case 'T': get_seqno(m_trantype[0]);
              strncpy(mupp_head.type_resp,"NR",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
              pack_len += 16;
              break;
    case 't': get_seqno(m_trantype[0]);
              strncpy(mupp_head.type_resp,"NM",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              str_cut(m_content, strlen(m_content));
              dete_chn((unsigned char *)m_content, strlen(m_content));
              pack_len = sizeof(Mupp_Head);
              sprintf(sock_buf+pack_len, "%s                          YNN0  %03d%s%c", pagerid,strlen(m_content),m_content,ETB);
              pack_len = strlen(sock_buf);
              break; 
    case 'W': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"AW",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              i=hook_mupp_acc('W',m_content, tmp_buf); 
              sprintf(sock_buf+pack_len, "%s%s%c", pagerid,tmp_buf,ETB);
              pack_len = sizeof(Mupp_Head)+16+strlen(tmp_buf);
              break;
    case 'r': if ((i=get_seqno_m(m_trantype[0]))>=0)  
               { strncpy(mupp_head.type_resp,"AN",2);
                 strncpy(mupp_head.mode,"FL",2);
                 memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
                 pack_len = sizeof(Mupp_Head);
                 multi_tran[i].count = 0;
                 memcpy(multi_tran[i].result, m_content, sizeof(Hook_Acc));
                 multi_tran[i].result[sizeof(Hook_Acc)]='\0';
                 sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
                 pack_len += 16;
               }
              else
               { put_scr_mem(en_no*7+7, 5, NULL_STR);
                 put_scr_mem(en_no*7+7, 5, "No Space For Handle Multi-Transaction");
                 return 1;
               }
              break;
    case 'M': if ((i=get_seqno_m(m_trantype[0]))>=0)  
               { strncpy(mupp_head.type_resp,"AR",2);
                 strncpy(mupp_head.mode,"FL",2);
                 memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
                 pack_len = sizeof(Mupp_Head);
                 multi_tran[i].count = 0;
                 memcpy(multi_tran[i].result, m_content, sizeof(Hook_Acc));
                 multi_tran[i].result[sizeof(Hook_Acc)]='\0';
                 sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
                 pack_len += 16;
               }
              else
               { put_scr_mem(en_no*7+7, 5, NULL_STR);
                 put_scr_mem(en_no*7+7, 5, "No Space For Handle Multi-Transaction");
                 return 1;
               }
              break;
/*  case 'M': get_seqno(m_trantype[0]); 
              if (m_content[40] == '$')
              memset(m_content+40,' ', 40);
              for (i=0; i<sizeof(Hook_Acc); i++)
                  if (m_content[i] == '$')
                     m_content[i] = 0x1F;
              strncpy(mupp_head.type_resp,"AM",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              i=hook_mupp_acc('M',m_content, tmp_buf); 
              sprintf(sock_buf+pack_len, "%s%s%c", pagerid,tmp_buf,ETB);
              pack_len = sizeof(Mupp_Head)+16+strlen(tmp_buf);
              write(Log_Fd, sock_buf+34, sizeof(Mupp_Acc));
              write(Log_Fd, "\n", 1); 
              break; */
    case 'O': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"SP",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              hook_mupp_cap(m_content, tmp_buf);
              sprintf(sock_buf+pack_len, "%s%c",tmp_buf,ETB);
              pack_len = sizeof(Mupp_Head)+1+strlen(tmp_buf);
              break;
    case 'P': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"PM",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              hook_mupp_pag(m_content, tmp_buf);
              sprintf(sock_buf+pack_len, "%s%s%c", pagerid,tmp_buf,ETB);
              pack_len = sizeof(Mupp_Head)+16+strlen(tmp_buf);
              break;
    case 'L': get_seqno(m_trantype[0]);
              strncpy(mupp_head.type_resp,"PM",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              hook_mupp_long_pag(m_content, tmp_buf);
              sprintf(sock_buf+pack_len, "%s%s%c", pagerid,tmp_buf,ETB);
              pack_len = sizeof(Mupp_Head)+16+strlen(tmp_buf);
              break;
    case 'S': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"AM",2);
              strncpy(mupp_head.mode,"ST",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              for (i=0; i<9; i++)
                  if (m_content[i] == '$')
                     m_content[i] = 0x1F;
              m_content[9] = '\0';
              sprintf(sock_buf+pack_len, "%s                %s        %c                          %c", pagerid,m_content+1,m_content[0],ETB);
              pack_len = strlen(sock_buf);
              break;
    case 'D': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"AD",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
              pack_len += 16;
              break;
    case 'N': if ((i=get_seqno_m(m_trantype[0]))>=0)  
               { strncpy(mupp_head.type_resp,"CR",2);
                 strncpy(mupp_head.mode,"FL",2);
                 memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
                 pack_len = sizeof(Mupp_Head);
                 sprintf(sock_buf+pack_len, "%s             %c", pagerid,ETB);
                 pack_len += 29;
               }
              else
               { put_scr_mem(en_no*7+7, 5, NULL_STR);
                 put_scr_mem(en_no*7+7, 5, "No Space For Handle Multi-Transaction");
                 return 1;
               }
              break;
    case 'n': get_seqno(m_trantype[0]);
              strncpy(mupp_head.mode,"FL",2);
              pack_len = sizeof(Mupp_Head);
              switch(m_content[0])
              { case 'W': memcpy(tmp_buf, m_content+1, 48); 
                          tmp_buf[48] = ETB;
                          tmp_buf[49] = '\0';
                          sprintf(sock_buf+pack_len, "%s%s", pagerid,tmp_buf);
                          strncpy(mupp_head.type_resp,"CW",2);
                          pack_len += 64;
                          break;
                case 'M': memcpy(tmp_buf, m_content+1, 48); 
                          for (i=0; i<48; i++)
                            if (tmp_buf[i]=='$')
                               tmp_buf[i] = DEF_CHA;
                          tmp_buf[48] = ETB;
                          tmp_buf[49] = '\0';
                          sprintf(sock_buf+pack_len, "%s%s", pagerid,tmp_buf);
                          strncpy(mupp_head.type_resp,"CM",2);
                          pack_len += 64;
                          break;
                case 'D': memcpy(tmp_buf, m_content+1, 13); 
                          tmp_buf[13] = ETB;
                          tmp_buf[14] = '\0';
                          sprintf(sock_buf+pack_len, "%s%s", pagerid,tmp_buf);
                          strncpy(mupp_head.type_resp,"CD",2);
                          pack_len += 29;
                          break;
              }
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              break;
    case 'U': get_seqno(m_trantype[0]); 
              strncpy(mupp_head.type_resp,"DR",2);
              strncpy(mupp_head.mode,"FL",2);
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              pack_len = sizeof(Mupp_Head);
              sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
              pack_len += 16;
              break;
    case 'u': get_seqno(m_trantype[0]);
              strncpy(mupp_head.mode,"FL",2);
              pack_len = sizeof(Mupp_Head);
              memcpy(tmp_buf, m_content+1, 40); 
              tmp_buf[40] = '\0';
              dete_chn((unsigned char *)tmp_buf, strlen(tmp_buf));
              strcpy(tmp_str, GROUP_STR);
              memcpy(tmp_str, tmp_buf, strlen(tmp_buf));
              switch(m_content[0])
              { case 'W': memcpy(tmp_buf, m_content+41, 3); 
                          tmp_buf[3] = '\0';
                          i = atoi(tmp_buf);
                          sprintf(tmp_str, "%s%03d", tmp_str, i);
                          for (j=0; j<i; j++)
                           {  get_mupp_callno(m_content+44+j*10, tmp_buf);
                              sprintf(tmp_str, "%s%s", tmp_str, tmp_buf);
                           }
                          sprintf(sock_buf+pack_len, "%s%s%c", pagerid,tmp_str,ETB);
                          strncpy(mupp_head.type_resp,"DW",2);
                          pack_len += strlen(tmp_str)+16;
                          break;
                case 'M': memcpy(tmp_buf, m_content+41, 3); 
                          tmp_buf[3] = '\0';
                          i = atoi(tmp_buf);
                          sprintf(tmp_str, "%s%03d", tmp_str, i);
                          for (j=0; j<i; j++)
                           {  get_mupp_callno(m_content+44+j*10, tmp_buf);
                              sprintf(tmp_str, "%s%s", tmp_str, tmp_buf);
                           }
                          sprintf(sock_buf+pack_len, "%s%s%c", pagerid,tmp_str,ETB);
                          strncpy(mupp_head.type_resp,"DM",2);
                          pack_len += strlen(tmp_str)+16;
                          break;
                case 'D': sprintf(sock_buf+pack_len, "%s%c", pagerid,ETB);
                          strncpy(mupp_head.type_resp,"DD",2);
                          pack_len += 16;
                          break;
              }
              memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
              break;
    case 'G': if ((i=get_seqno_m(m_trantype[0]))>=0)  
               { strncpy(mupp_head.type_resp,"MR",2);
                 strncpy(mupp_head.mode,"FL",2);
                 memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
                 pack_len = sizeof(Mupp_Head);
                 sprintf(sock_buf+pack_len, "%s                          %c", pagerid,ETB);
                 pack_len += 42;
               }
              else
               { put_scr_mem(en_no*7+7, 5, NULL_STR);
                 put_scr_mem(en_no*7+7, 5, "No Space For Handle Multi-Transaction");
                 return 1;
               }
              break;
    case 'I': if ((i=get_seqno_m(m_trantype[0]))>=0)  
               { strncpy(mupp_head.type_resp,"RR",2);
                 strncpy(mupp_head.mode,"FL",2);
                 memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
                 pack_len = sizeof(Mupp_Head);
                 sprintf(sock_buf+pack_len, "%s             %c", pagerid,ETB);
                 pack_len += 29;
               }
              else
               { put_scr_mem(en_no*7+7, 5, NULL_STR);
                 put_scr_mem(en_no*7+7, 5, "No Space For Handle Multi-Transaction");
                 return 1;
               }
              break;
    case 'i': get_seqno(m_trantype[0]);
              strncpy(mupp_head.mode,"FL",2);
              pack_len = sizeof(Mupp_Head);
              switch(m_content[0])
              { case 'W': memcpy(tmp_buf, m_content+1, 13); 
                          tmp_buf[13] = '\0';
                          str_cut(m_content+14, strlen(m_content+14));
                          dete_chn((unsigned char *)m_content+14, strlen(m_content+14));
                          len = strlen(m_content+14);
                          sprintf(sock_buf+pack_len,"%s%sNDNN        01OP0000000%03d00%s%c",pagerid, tmp_buf, len, m_content+14,ETB); 
                          strncpy(mupp_head.type_resp,"PR",2);
                          pack_len += 57+len;
                          break;
                case 'D': memcpy(tmp_buf, m_content+1, 13); 
                          tmp_buf[13] = ETB;
                          tmp_buf[14] = '\0';
                          sprintf(sock_buf+pack_len, "%s%s", pagerid,tmp_buf);
                          strncpy(mupp_head.type_resp,"Pr",2);
                          pack_len += 29;
                          break;
              }
            memcpy(sock_buf, mupp_head.mmm_type, sizeof(Mupp_Head));
            break;
    others: put_scr_mem(en_no*7+7, 5, NULL_STR);
            put_scr_mem(en_no*7+7, 5, "Invalide Transaction Type");
            return 1;
  }
  sock_buf[pack_len]='\0';
  if ((len=write_sock(sock_buf,pack_len,5))<0)
     { write(Err_Fd, "#", 1);
       put_scr_mem(en_no*7+7, 5, NULL_STR);
       put_scr_mem(en_no*7+7, 5, "Write Socket Error. Restart Task! ");
       sql_error("Write Socket Error ");
     }             
  if (ctc_flag && (m_trantype[0] == 'M' || m_trantype[0] == 'W' || m_trantype[0] == 'S' || m_trantype[0] == 'D'))
    { if (m_trantype[0] == 'D')
         status = 'S';
      else 
         if (m_trantype[0] == 'S')
            status = m_content[0];
         else
          { tmp = (Hook_Acc *) m_content;
            status = tmp->status;
          }
      if (status != '$')
        send_ctc(m_callno, status);
    }
  return 0;
}
