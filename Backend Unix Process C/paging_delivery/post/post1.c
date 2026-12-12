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

/* File name & Package Name */
struct sqlcxp
{
  unsigned short fillen;
           char  filnam[9];
};
static struct sqlcxp sqlfpn =
{
    8,
    "post1.pc"
};


static unsigned long sqlctx = 0;


static struct sqlexd {
   unsigned long  sqlvsn;
   unsigned int   arrsiz;
   unsigned int   iters;
   unsigned int   offset;
   unsigned short selerr;
   unsigned short sqlety;
   unsigned int   unused;
            short *cud;
   unsigned char  *sqlest;
            char  *stmt;
   unsigned char  **sqphsv;
   unsigned long  *sqphsl;
            short **sqpind;
   unsigned long  *sqparm;
   unsigned long  **sqparc;
   unsigned char  *sqhstv[8];
   unsigned long  sqhstl[8];
            short *sqindv[8];
   unsigned long  sqharm[8];
   unsigned long  *sqharc[8];
} sqlstm = {8,8};

/* Prototypes */
extern sqlcex(/*_ unsigned long *, struct sqlexd *, struct sqlcxp * _*/);
extern sqlcx2(/*_ unsigned long *, struct sqlexd *, struct sqlcxp * _*/);
extern sqlcte(/*_ unsigned long *, struct sqlexd *, struct sqlcxp * _*/);
extern sqlbuf(/*_ char * _*/);
extern sqlgs2(/*_ char * _*/);
extern sqlora(/*_ unsigned long *, void * _*/);

/* Forms Interface */
static int IAPSUCC = 0;
static int IAPFAIL = 1403;
static int IAPFTL  = 535;
extern sqliem(/*_ char *, int * _*/);

 static char *sq0003 = 
"select SYSID ,RESPCODE ,ACTCODE ,TO_CHAR(POSTTIME,'MM/DD HH24:MI') ,OPERATOR\
 ,PAGERID ,CONTENT ,ROWID  from POSTOUT            ";
 static char *sq0002 = 
"select SYSID ,RESPCODE ,ACTCODE ,TO_CHAR(POSTTIME,'MM/DD HH24:MI') ,OPERATOR\
 ,PAGERID ,CONTENT ,ROWID  from POSTDATA where ((RESPCODE='  ' or RESPCODE='-2\
') or RESPCODE='-1') order by RESPCODE           ";
typedef struct { unsigned short len; unsigned char arr[1]; } VARCHAR;
typedef struct { unsigned short len; unsigned char arr[1]; } varchar;

/* cud (compilation unit data) array */
static short sqlcud0[] =
{8,34,
2,0,0,1,0,0,27,64,0,3,3,0,1,0,1,97,0,0,1,97,0,0,1,10,0,0,
28,0,0,3,127,0,9,98,0,0,0,0,1,0,
42,0,0,2,203,0,9,101,0,0,0,0,1,0,
56,0,0,3,0,0,13,105,0,8,0,0,1,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,
97,0,0,2,97,0,0,2,97,0,0,
102,0,0,2,0,0,13,108,0,8,0,0,1,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,
2,97,0,0,2,97,0,0,2,97,0,0,
148,0,0,4,36,0,2,133,0,1,1,0,1,0,1,97,0,0,
166,0,0,5,7,0,29,136,0,0,0,0,1,0,
180,0,0,6,92,0,5,145,0,3,3,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,
206,0,0,7,79,0,5,152,0,3,3,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,
232,0,0,8,7,0,29,158,0,0,0,0,1,0,
246,0,0,3,0,0,15,162,0,0,0,0,1,0,
260,0,0,2,0,0,15,172,0,0,0,0,1,0,
274,0,0,9,12,0,30,194,0,0,0,0,1,0,
288,0,0,10,9,0,32,862,0,0,0,0,1,0,
302,0,0,11,12,0,30,874,0,0,0,0,1,0,
};


/*
 *  post.pc
 *
 *  This program connects to ORACLE, declares and opens a cursor, 
 *  fetches the data that is BMS-application sending to paging system.
 *  Then send the data to the Stratus Paging system according async_hook
 *  protocol, and puts the responsed data put into the postdata table
 *  and wait for BMS-application reading.
 *  
 *  
 */       
#include <stdio.h> 
#include <scr_mem.h>
#include <sqlca.h>
#include <stdio.h>
/*#include <ctype.h> */
#include <fcntl.h>
#include <termio.h>
#include <termios.h>
#include <time.h>
#include <curses.h>
#include <signal.h>
#include <errno.h>
#include "post.h"


static char in_buf[700], out_buf[700], tmp_buf[700], str_buf[700],
           act_file[50],sysid,tflag;
static char msysid[2], mrespcode[3],mreadflag[2],mactcode[2],mposttime[14],
            moperator[9], mrowid[19],mpagerid[11],mcontent[501];
static struct termio Tsaved;
static int msg_no, seq_no, try_num, in_len=0, stage=1,null_loop=0,en_no=0;
static int Port_Fd,  Act_Fd, Err_Fd, Tot_Act, Cur_Act, 
	   pre_time,  cur_time, Log_Fd, Tot_Count, Err_Count;
static ACTION act_slot[10];
static Hook_Pag SAM_PAG;
/* static POST_REC post_rec; */
static Hook_Acc str_acc;   

main(int argc, char** argv) 
{ int n_resp, out_count=1; 
/*   struct post_rec *post_ptr;  */
  char username[40]; 
  char password[40]; 

  
  if (argc < 2) 
   { printf("\nUsage: post <Parameter-Entry-No.(1-6)> \n");
     exit(1);
   }
  en_no=atoi(argv[1]);
  if (en_no <=0 || en_no >6 )
   { printf("Entry_No. must be 1-6. \n");       
     exit(1);
   }

/* Connect to ORACLE. */ 
  signal(SIGALRM, alarm_handle);   
  signal(SIGINT,  quit_handle); 
/*signal(SIGINT,  SIG_IGN);  */
  strcpy(username, "BMS"); 
  strcpy(password, "__SET_AT_DEPLOY__"); 
  /* EXEC SQL WHENEVER SQLERROR DO sql_error("ORACLE error--"); */ 
  /* EXEC SQL CONNECT :username IDENTIFIED BY :password; */ 
{
  sqlstm.iters = (unsigned int  )10;
  sqlstm.offset = (unsigned int  )2;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlstm.sqhstv[0] = (unsigned char  *)username;
  sqlstm.sqhstl[0] = (unsigned long )40;
  sqlstm.sqindv[0] = (         short *)0;
  sqlstm.sqharm[0] = (unsigned long )0;
  sqlstm.sqhstv[1] = (unsigned char  *)password;
  sqlstm.sqhstl[1] = (unsigned long )40;
  sqlstm.sqindv[1] = (         short *)0;
  sqlstm.sqharm[1] = (unsigned long )0;
  sqlstm.sqphsv = sqlstm.sqhstv;
  sqlstm.sqphsl = sqlstm.sqhstl;
  sqlstm.sqpind = sqlstm.sqindv;
  sqlstm.sqparm = sqlstm.sqharm;
  sqlstm.sqparc = sqlstm.sqharc;
  sqlcex(&sqlctx, &sqlstm, &sqlfpn);
  if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
 
  printf("\nConnected to ORACLE as user: %s\n", username); 
  open_scr_mem(1);
  if (!init_para())
     { printf("Init parameter error\n"); 
       exit(0);
     }
 
/* Declare the cursor. All static SQL explicit cursors
 * contain SELECT commands. 
 */
  /* EXEC SQL DECLARE postcur CURSOR FOR         
       SELECT SYSID,RESPCODE,ACTCODE,TO_CHAR(POSTTIME,'MM/DD HH24:MI'),
              OPERATOR,PAGERID,CONTENT,ROWID
           FROM POSTDATA
           WHERE RESPCODE='  ' OR RESPCODE='-2' OR RESPCODE='-1'
           ORDER BY RESPCODE; */ 
  /* EXEC SQL DECLARE outcur CURSOR FOR         
       SELECT SYSID,RESPCODE,ACTCODE,TO_CHAR(POSTTIME,'MM/DD HH24:MI'),
              OPERATOR,PAGERID,CONTENT,ROWID
           FROM POSTOUT; */ 

/* Open the cursor.   
   EXEC SQL OPEN postcur;   */
 
   /* EXEC SQL WHENEVER NOT FOUND DO break; */  
   if (tflag=='M')
      null_loop = 1;
   else
      null_loop = NULL_COUNT+1;
   for (;;)
    {
        if (null_loop > NULL_COUNT)
         { put_str(23,10, "Switch to POSTOUT .....              ");
           /* EXEC SQL OPEN outcur; */ 
{
           sqlstm.stmt = sq0003;
           sqlstm.iters = (unsigned int  )1;
           sqlstm.offset = (unsigned int  )28;
           sqlstm.cud = sqlcud0;
           sqlstm.sqlest = (unsigned char  *)&sqlca;
           sqlstm.sqlety = (unsigned short)0;
           sqlcex(&sqlctx, &sqlstm, &sqlfpn);
           if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
 
         }
        else
           /* EXEC SQL OPEN postcur; */ 
{
           sqlstm.stmt = sq0002;
           sqlstm.iters = (unsigned int  )1;
           sqlstm.offset = (unsigned int  )42;
           sqlstm.cud = sqlcud0;
           sqlstm.sqlest = (unsigned char  *)&sqlca;
           sqlstm.sqlety = (unsigned short)0;
           sqlcex(&sqlctx, &sqlstm, &sqlfpn);
           if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
 
        memset(tmp_buf, '\0', 700);
        for (;;) 
        { if (null_loop > NULL_COUNT)
            /* EXEC SQL FETCH outcur INTO :msysid,:mrespcode,:mactcode,:mposttime,
                           :moperator,:mpagerid,:mcontent,:mrowid; */ 
{
            sqlstm.iters = (unsigned int  )1;
            sqlstm.offset = (unsigned int  )56;
            sqlstm.cud = sqlcud0;
            sqlstm.sqlest = (unsigned char  *)&sqlca;
            sqlstm.sqlety = (unsigned short)0;
            sqlstm.sqhstv[0] = (unsigned char  *)msysid;
            sqlstm.sqhstl[0] = (unsigned long )2;
            sqlstm.sqindv[0] = (         short *)0;
            sqlstm.sqharm[0] = (unsigned long )0;
            sqlstm.sqhstv[1] = (unsigned char  *)mrespcode;
            sqlstm.sqhstl[1] = (unsigned long )3;
            sqlstm.sqindv[1] = (         short *)0;
            sqlstm.sqharm[1] = (unsigned long )0;
            sqlstm.sqhstv[2] = (unsigned char  *)mactcode;
            sqlstm.sqhstl[2] = (unsigned long )2;
            sqlstm.sqindv[2] = (         short *)0;
            sqlstm.sqharm[2] = (unsigned long )0;
            sqlstm.sqhstv[3] = (unsigned char  *)mposttime;
            sqlstm.sqhstl[3] = (unsigned long )14;
            sqlstm.sqindv[3] = (         short *)0;
            sqlstm.sqharm[3] = (unsigned long )0;
            sqlstm.sqhstv[4] = (unsigned char  *)moperator;
            sqlstm.sqhstl[4] = (unsigned long )9;
            sqlstm.sqindv[4] = (         short *)0;
            sqlstm.sqharm[4] = (unsigned long )0;
            sqlstm.sqhstv[5] = (unsigned char  *)mpagerid;
            sqlstm.sqhstl[5] = (unsigned long )11;
            sqlstm.sqindv[5] = (         short *)0;
            sqlstm.sqharm[5] = (unsigned long )0;
            sqlstm.sqhstv[6] = (unsigned char  *)mcontent;
            sqlstm.sqhstl[6] = (unsigned long )501;
            sqlstm.sqindv[6] = (         short *)0;
            sqlstm.sqharm[6] = (unsigned long )0;
            sqlstm.sqhstv[7] = (unsigned char  *)mrowid;
            sqlstm.sqhstl[7] = (unsigned long )19;
            sqlstm.sqindv[7] = (         short *)0;
            sqlstm.sqharm[7] = (unsigned long )0;
            sqlstm.sqphsv = sqlstm.sqhstv;
            sqlstm.sqphsl = sqlstm.sqhstl;
            sqlstm.sqpind = sqlstm.sqindv;
            sqlstm.sqparm = sqlstm.sqharm;
            sqlstm.sqparc = sqlstm.sqharc;
            sqlcex(&sqlctx, &sqlstm, &sqlfpn);
            if (sqlca.sqlcode == 1403) break;
            if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
 
          else
            /* EXEC SQL FETCH postcur INTO :msysid,:mrespcode,:mactcode,:mposttime,
                           :moperator,:mpagerid,:mcontent,:mrowid; */ 
{
            sqlstm.iters = (unsigned int  )1;
            sqlstm.offset = (unsigned int  )102;
            sqlstm.cud = sqlcud0;
            sqlstm.sqlest = (unsigned char  *)&sqlca;
            sqlstm.sqlety = (unsigned short)0;
            sqlstm.sqhstv[0] = (unsigned char  *)msysid;
            sqlstm.sqhstl[0] = (unsigned long )2;
            sqlstm.sqindv[0] = (         short *)0;
            sqlstm.sqharm[0] = (unsigned long )0;
            sqlstm.sqhstv[1] = (unsigned char  *)mrespcode;
            sqlstm.sqhstl[1] = (unsigned long )3;
            sqlstm.sqindv[1] = (         short *)0;
            sqlstm.sqharm[1] = (unsigned long )0;
            sqlstm.sqhstv[2] = (unsigned char  *)mactcode;
            sqlstm.sqhstl[2] = (unsigned long )2;
            sqlstm.sqindv[2] = (         short *)0;
            sqlstm.sqharm[2] = (unsigned long )0;
            sqlstm.sqhstv[3] = (unsigned char  *)mposttime;
            sqlstm.sqhstl[3] = (unsigned long )14;
            sqlstm.sqindv[3] = (         short *)0;
            sqlstm.sqharm[3] = (unsigned long )0;
            sqlstm.sqhstv[4] = (unsigned char  *)moperator;
            sqlstm.sqhstl[4] = (unsigned long )9;
            sqlstm.sqindv[4] = (         short *)0;
            sqlstm.sqharm[4] = (unsigned long )0;
            sqlstm.sqhstv[5] = (unsigned char  *)mpagerid;
            sqlstm.sqhstl[5] = (unsigned long )11;
            sqlstm.sqindv[5] = (         short *)0;
            sqlstm.sqharm[5] = (unsigned long )0;
            sqlstm.sqhstv[6] = (unsigned char  *)mcontent;
            sqlstm.sqhstl[6] = (unsigned long )501;
            sqlstm.sqindv[6] = (         short *)0;
            sqlstm.sqharm[6] = (unsigned long )0;
            sqlstm.sqhstv[7] = (unsigned char  *)mrowid;
            sqlstm.sqhstl[7] = (unsigned long )19;
            sqlstm.sqindv[7] = (         short *)0;
            sqlstm.sqharm[7] = (unsigned long )0;
            sqlstm.sqphsv = sqlstm.sqhstv;
            sqlstm.sqphsl = sqlstm.sqhstl;
            sqlstm.sqpind = sqlstm.sqindv;
            sqlstm.sqparm = sqlstm.sqharm;
            sqlstm.sqparc = sqlstm.sqharc;
            sqlcex(&sqlctx, &sqlstm, &sqlfpn);
            if (sqlca.sqlcode == 1403) break;
            if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
 
          if (msysid[0] != sysid)
             continue;
          sprintf(tmp_buf,"%s%s%s%s%s",msysid,mactcode,moperator,mpagerid,mcontent);
          put_scr_mem(en_no*4-2, 5, tmp_buf);  
          memset(tmp_buf, '\0', 700);
          memcpy(tmp_buf, mcontent, 152);
          put_str(3, 6, tmp_buf);  
          n_resp = atoi(mrespcode);
          if (n_resp == -2)
           { if (!null_loop)
                continue;
             else
                sleep(2);
           }
          else
           if (null_loop <= NULL_COUNT && tflag=='M')
             null_loop = 0;  
  /*      Tot_Count = Tot_Count + 1;   
          strcpy(mrespcode, "88");   
          strcpy(mcontent, "9999999");   */
          process_cs();        
          if (null_loop > NULL_COUNT)
           {  if (atoi(mrespcode) != -2)
               /* EXEC SQL DELETE POSTOUT
                      WHERE ROWID=:mrowid; */ 
{
               sqlstm.stmt = "delete from POSTOUT  where ROWID=:b0";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )148;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)mrowid;
               sqlstm.sqhstl[0] = (unsigned long )19;
               sqlstm.sqindv[0] = (         short *)0;
               sqlstm.sqharm[0] = (unsigned long )0;
               sqlstm.sqphsv = sqlstm.sqhstv;
               sqlstm.sqphsl = sqlstm.sqhstl;
               sqlstm.sqpind = sqlstm.sqindv;
               sqlstm.sqparm = sqlstm.sqharm;
               sqlstm.sqparc = sqlstm.sqharc;
               sqlcex(&sqlctx, &sqlstm, &sqlfpn);
               if (sqlca.sqlcode == 1403) break;
               if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
    
             if (out_count>=OUT_TOTAL)
              { /* EXEC SQL COMMIT; */ 
{
                sqlstm.iters = (unsigned int  )1;
                sqlstm.offset = (unsigned int  )166;
                sqlstm.cud = sqlcud0;
                sqlstm.sqlest = (unsigned char  *)&sqlca;
                sqlstm.sqlety = (unsigned short)0;
                sqlcex(&sqlctx, &sqlstm, &sqlfpn);
                if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
    
                break;
              }
             else
               if (tflag=='M')
                out_count += 1;
           }
          else
           { if (n_resp == -1)
                /* EXEC SQL UPDATE POSTDATA
                   SET RESPCODE=:mrespcode,
                       POSTTIME=SYSDATE,
                       READFLAG='Y',
                       CONTENT=:mcontent
                   WHERE ROWID=:mrowid; */ 
{
                sqlstm.stmt = "update POSTDATA  set RESPCODE=:b0,POSTTIME=sy\
sdate ,READFLAG='Y',CONTENT=:b1 where ROWID=:b2";
                sqlstm.iters = (unsigned int  )1;
                sqlstm.offset = (unsigned int  )180;
                sqlstm.cud = sqlcud0;
                sqlstm.sqlest = (unsigned char  *)&sqlca;
                sqlstm.sqlety = (unsigned short)0;
                sqlstm.sqhstv[0] = (unsigned char  *)mrespcode;
                sqlstm.sqhstl[0] = (unsigned long )3;
                sqlstm.sqindv[0] = (         short *)0;
                sqlstm.sqharm[0] = (unsigned long )0;
                sqlstm.sqhstv[1] = (unsigned char  *)mcontent;
                sqlstm.sqhstl[1] = (unsigned long )501;
                sqlstm.sqindv[1] = (         short *)0;
                sqlstm.sqharm[1] = (unsigned long )0;
                sqlstm.sqhstv[2] = (unsigned char  *)mrowid;
                sqlstm.sqhstl[2] = (unsigned long )19;
                sqlstm.sqindv[2] = (         short *)0;
                sqlstm.sqharm[2] = (unsigned long )0;
                sqlstm.sqphsv = sqlstm.sqhstv;
                sqlstm.sqphsl = sqlstm.sqhstl;
                sqlstm.sqpind = sqlstm.sqindv;
                sqlstm.sqparm = sqlstm.sqharm;
                sqlstm.sqparc = sqlstm.sqharc;
                sqlcex(&sqlctx, &sqlstm, &sqlfpn);
                if (sqlca.sqlcode == 1403) break;
                if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
    
             else
                /* EXEC SQL UPDATE POSTDATA
                   SET RESPCODE=:mrespcode,
                       POSTTIME=SYSDATE,
                       CONTENT=:mcontent
                   WHERE ROWID=:mrowid; */ 
{
                sqlstm.stmt = "update POSTDATA  set RESPCODE=:b0,POSTTIME=sy\
sdate ,CONTENT=:b1 where ROWID=:b2";
                sqlstm.iters = (unsigned int  )1;
                sqlstm.offset = (unsigned int  )206;
                sqlstm.cud = sqlcud0;
                sqlstm.sqlest = (unsigned char  *)&sqlca;
                sqlstm.sqlety = (unsigned short)0;
                sqlstm.sqhstv[0] = (unsigned char  *)mrespcode;
                sqlstm.sqhstl[0] = (unsigned long )3;
                sqlstm.sqindv[0] = (         short *)0;
                sqlstm.sqharm[0] = (unsigned long )0;
                sqlstm.sqhstv[1] = (unsigned char  *)mcontent;
                sqlstm.sqhstl[1] = (unsigned long )501;
                sqlstm.sqindv[1] = (         short *)0;
                sqlstm.sqharm[1] = (unsigned long )0;
                sqlstm.sqhstv[2] = (unsigned char  *)mrowid;
                sqlstm.sqhstl[2] = (unsigned long )19;
                sqlstm.sqindv[2] = (         short *)0;
                sqlstm.sqharm[2] = (unsigned long )0;
                sqlstm.sqphsv = sqlstm.sqhstv;
                sqlstm.sqphsl = sqlstm.sqhstl;
                sqlstm.sqpind = sqlstm.sqindv;
                sqlstm.sqparm = sqlstm.sqharm;
                sqlstm.sqparc = sqlstm.sqharc;
                sqlcex(&sqlctx, &sqlstm, &sqlfpn);
                if (sqlca.sqlcode == 1403) break;
                if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
    
           }
          /* EXEC SQL COMMIT; */ 
{
          sqlstm.iters = (unsigned int  )1;
          sqlstm.offset = (unsigned int  )232;
          sqlstm.cud = sqlcud0;
          sqlstm.sqlest = (unsigned char  *)&sqlca;
          sqlstm.sqlety = (unsigned short)0;
          sqlcex(&sqlctx, &sqlstm, &sqlfpn);
          if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
    
        } 
        if (null_loop>NULL_COUNT)
         { if (tflag == 'M' || null_loop>2*NULL_COUNT) 
            { /* EXEC SQL CLOSE outcur; */ 
{
              sqlstm.iters = (unsigned int  )1;
              sqlstm.offset = (unsigned int  )246;
              sqlstm.cud = sqlcud0;
              sqlstm.sqlest = (unsigned char  *)&sqlca;
              sqlstm.sqlety = (unsigned short)0;
              sqlcex(&sqlctx, &sqlstm, &sqlfpn);
              if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

              out_count = 1;
              put_str(23,10, "Return to POSTDATA ....                ");
              if (tflag=='M')
                 null_loop = 0;
              else
                 null_loop = NULL_COUNT;
            }
         }
        else
           /* EXEC SQL CLOSE postcur; */ 
{
           sqlstm.iters = (unsigned int  )1;
           sqlstm.offset = (unsigned int  )260;
           sqlstm.cud = sqlcud0;
           sqlstm.sqlest = (unsigned char  *)&sqlca;
           sqlstm.sqlety = (unsigned short)0;
           sqlcex(&sqlctx, &sqlstm, &sqlfpn);
           if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

        if (null_loop)
          { proc_act();  
            if (tflag=='M')
               sleep(SLEEP_TIME_M+(null_loop/3));
            else
               sleep(SLEEP_TIME_S);
            msysid[0]=sysid;
            msysid[1]=0x0;
/*          EXEC SQL EXECUTE
                 BEGIN take_out(:msysid);
                 END;
            END-EXEC;   */
            null_loop += 1;
          }
        else
            null_loop = 1;
        if (pre_time > cur_time)   /****   Next Day ******/
           { put_str(23, 1, "Next Day");
             init_act();  
           }
    }
    /* EXEC SQL COMMIT WORK RELEASE; */ 
{
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )274;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcex(&sqlctx, &sqlstm, &sqlfpn);
    if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}
 
    exit(0); 
} 


/****    Process BMS Transaction Record  *****/
int process_cs()
 { static  char tmp1[10], tmp2[10], tmp3[10], tmp4[10], tmp5[10];
   static  char cont[97], new_id[9], pager_id[11];
   static int status, fd, i;
   static Hook_Acc *tmp_str;

   memset(str_buf, 0x0, 700);
   memset(out_buf, 0x0, 700);
   memset(in_buf, 0x0, 700);
   status =0;
   if (mactcode[0]=='W' || mactcode[0]=='M' || mactcode[0]=='D' ) 
     {  memcpy(str_buf, mcontent, sizeof(Hook_Acc)); 
        write(Log_Fd, mposttime,strlen(mposttime));
        write(Log_Fd, mactcode, strlen(mactcode));
        write(Log_Fd, moperator, strlen(moperator));
        write(Log_Fd, mpagerid, strlen(mpagerid));
        write(Log_Fd, mcontent, strlen(mcontent));
        write(Log_Fd, "\n", 1);
     }
   switch(mactcode[0])
    { case 'R':      /* Read CDB  */
               status = hook_tran(mpagerid, 'R');
               
	       if (status==0)
                { memset(str_buf, '$', sizeof(Hook_Acc));
                  modi_str_acc(in_buf+16, str_buf);
                  memcpy(mcontent, str_buf, sizeof(Hook_Acc));
                }
	       break;
      case 'M':  /*   modify CDB  */
 /*              status = hook_tran(mpagerid, 'R');
	       if (status==0)
                { modi_str_acc(in_buf+16, str_buf);
                  status = hook_tran(mpagerid, 'C');
                }  */
               memset(in_buf, 0x0, 700);
               for (i=0; i<sizeof(Hook_Acc); i++)
                   { if (str_buf[i] == '$')
                       str_buf[i] = 0x0;  
                   }
  /*           modi_str_acc(in_buf, str_buf);  */
               status = hook_tran(mpagerid, 'C');
               break; 
      case 'W':      /*write CDB    */
               hook_tran(mpagerid, 'D'); 
               memset(out_buf, '\0', 700);
               memset(in_buf, '\0', 700);
               if (!(status= hook_tran(mpagerid, 'A')))
                { memset(out_buf, '\0', 700);
                  memset(in_buf, '\0', 700);
                  memcpy(SAM_PAG.c_msg, GREET_N, strlen(GREET_N));
                  memcpy(SAM_PAG.f_msg, SAM_PAG.c_msg, 10);
                  memcpy(str_buf, &SAM_PAG, sizeof(Hook_Pag));
/*                hook_tran(mpagerid, 'P');  */
                }
	       break;   
      case 'T':      /*write CDB    */
               hook_tran(mpagerid, 'D');
               memset(out_buf, '\0', 700);
               memset(in_buf, '\0', 700);
               memcpy(str_buf, SAM_ACC, sizeof(Hook_Acc));
               if (!(status=hook_tran(mpagerid, 'A')))
                { memset(out_buf, '\0', 700);
                  memset(in_buf, '\0', 700);
                  memcpy(SAM_PAG.c_msg, GREET_N, strlen(GREET_N));
                  memcpy(SAM_PAG.f_msg, SAM_PAG.c_msg, 10);
                  memcpy(str_buf, &SAM_PAG, sizeof(Hook_Pag));
                  hook_tran(mpagerid, 'P');    
                }
	       break;  
     case 'P':      /* Paging Customer */
               memcpy(str_buf, mcontent, sizeof(Hook_Pag));
/*               memcpy(SAM_PAG.c_msg, GREET_C, strlen(GREET_C));
               memcpy(str_buf, &SAM_PAG, sizeof(Hook_Pag));  */
               status = hook_tran(mpagerid, 'P');
	       break;
     case 'D':      /* Dele Customer CDB   */
               status = hook_tran(mpagerid, 'D');
	       break;
     case 'S':     /* Scan Station Customer */
	    if ((fd = open("/usr/bms/station.txt", O_CREAT | O_WRONLY, 0777))<0)
	     { sprintf(tmp_buf, "Open Station File Failed ! %s\n", cont);
               put_str(23, 10, tmp_buf);
	       return(0);
	     }
	    lseek(fd, 0L, SEEK_END);
	    memset(cont, ' ', 80);
            if (pager_id[0]=='A')
             { memset(cont, '0', 3);
               memcpy(&cont[3], &pager_id[1],2);
             }
            else
             { cont[0] = '0';
               memcpy(&cont[1], &pager_id[0], 4);
             }
	    for(i=1; i<=9999; i++)
	      { sprintf(&pager_id[6], "%04d", i);
                memset(out_buf, '\0', 700);
                memset(in_buf, '\0', 700);
	        if (status = hook_tran(pager_id, 'R'))
		 { tmp_str = (Hook_Acc *)(in_buf+16);
                   if (tmp_str->status=='A')
                    { memcpy(&cont[5], &pager_id[6],4);
                      memcpy(&cont[10], &tmp_str->status, 1);
                      memcpy(&cont[12], tmp_str->capcode1, 7);
                      memcpy(&cont[20], "NG 000", 6);
                      memcpy(&cont[27], tmp_str->capcode2, 7);
                      memset(&cont[34], '\n', 1);
                      memset(&cont[35], '\0', 1);
		      write(fd, cont, strlen(cont));
                    }
		 }
               }
	    close(fd);
            break;
     case 'O':      /* Capcode Paging    */
               memset(str_buf, '\0', 700);
               memset(str_buf, ' ', sizeof(Cap_Pag));
               memcpy(str_buf, mcontent, sizeof(Cap_Pag));
               put_str(15,1, str_buf);
               status = hook_tran(pager_id, 'O');
               break;
    }
   Tot_Count++;
   if (status) 
    { Err_Count++;
      write(Err_Fd, mposttime,strlen(mposttime));
      write(Err_Fd, mactcode, strlen(mactcode));
      write(Err_Fd, moperator, strlen(moperator));
      write(Err_Fd, mpagerid, strlen(mpagerid));
      write(Err_Fd, in_buf+5, strlen(in_buf+5));
      write(Err_Fd, "\n", 1);
    }
   if (status == 7)
      strcpy(mrespcode,"-2");
   else
      sprintf(mrespcode, "%02d", status);
   put_scr_mem(en_no*4-1, 5, in_buf);  
 }

void modi_str_acc(char *in_msg, char *out_msg)
 { Hook_Acc *tmp1;
   int i, j;
   j = 0;
   for (i=0; i<sizeof(Hook_Acc); i++)
     { if (out_msg[i] == '$')
           out_msg[i] = in_msg[i];  
        j += 1; 
     }
/*   for (i=0; i<sizeof(Hook_Acc); i++)
     {  if (in_msg[j] == 0x0a)
           j += 1;
        if (out_msg[i] == '$')
           out_msg[i] = in_msg[j];  
        j += 1; 
     }
   tmp1 = (Hook_Acc *) out_msg;
     memcpy(tmp1->ips_pn,"99", 2);
   if (!strncmp(tmp1->reg_sys, REG_SYS, 4))
      memcpy(tmp1->reg_sys, "CMSZ", 4);
   if (!strncmp(tmp1->reg_sys+4, REG_SYS, 4))
      memcpy(tmp1->reg_sys+4, "CMSZ", 4);    
   if (!strncmp(tmp1->reg_sys+8, REG_SYS, 4))
      memcpy(tmp1->reg_sys+8, "CMSZ", 4);     */
 }  

/*void modi_str_acc(char *in_msg, char *out_msg)
 { Hook_Acc *tmp1;
   int i, j;
   j = 0;
   for (i=0; i<sizeof(Hook_Acc); i++)
     {  if (in_msg[j] == 0x0a)
           j += 1;
        if (out_msg[i] == '$')
           out_msg[i] = in_msg[j];  
        j += 1; 
     }
   tmp1 = (Hook_Acc *) out_msg;
   memcpy(tmp1->ips_pn,"99", 2);
   if (!strncmp(tmp1->reg_sys, REG_SYS, 4))
      memcpy(tmp1->reg_sys, "CMSZ", 4);
   if (!strncmp(tmp1->reg_sys+4, REG_SYS, 4))
      memcpy(tmp1->reg_sys+4, "CMSZ", 4);    
   if (!strncmp(tmp1->reg_sys+8, REG_SYS, 4))
      memcpy(tmp1->reg_sys+8, "CMSZ", 4);    
 }  */
      
int hook_tran( char *pager_id,  char tran_type)
 { int ret_code, send_msg_len;

  out_buf[0] = STX;
  do {
    stage = 1;
    switch(tran_type)
    { case 'P':
           sprintf(&out_buf[1],"%02d%02dP%s%s",seq_no,msg_no,
                   pager_id,str_buf);
           break; 
      case 'A':
           sprintf(&out_buf[1],"%02d%02dA%s%s",seq_no,msg_no,pager_id,str_buf);
           break;
      case 'R':
           sprintf(&out_buf[1], "%02d%02dR%s", seq_no, msg_no, pager_id);
           break;
      case 'C':
           sprintf(&out_buf[1],"%02d%02dC%s",seq_no,msg_no,pager_id);
           break;
      case 'D':
           sprintf(&out_buf[1], "%02d%02dD%s", seq_no, msg_no, pager_id);
           break;
      case 'O':
           sprintf(&out_buf[1], "%02d%02dO%s", seq_no, msg_no, str_buf);
           break;               
      others: return 0;
    }
     if (tran_type == 'C')
      { send_msg_len = strlen(out_buf);
        memcpy(out_buf+send_msg_len, str_buf, sizeof(Hook_Acc));
        send_msg_len = send_msg_len + sizeof(Hook_Acc) + 2 + 8;
        out_buf[send_msg_len-2]=check_sum_1(out_buf, send_msg_len - 2);
      }
     else
      { send_msg_len = strlen(out_buf)+2;
        out_buf[send_msg_len-2]=check_sum(out_buf);
      }   
     out_buf[send_msg_len-1]=ETX;
     write(Log_Fd, out_buf, send_msg_len);
     write(Log_Fd, "\n", 1);
   } while ((ret_code = send_pack(send_msg_len)) == 2);
   if (in_buf[5] == 'E')
     sscanf(&in_buf[7],"%02d",&ret_code);
   else
     ret_code = 0;
   return ret_code;
 }

int send_pack(int out_len)
  { int finish=0, sta1_flag=0, sta2_flag=0, ret_code=1;

    finish=sta1_flag=sta2_flag=0;
    ret_code=1;
    try_num = 0; 
    while (!finish)
     { if (try_num == MAX_TRY)
        { stage = 1;
          sync_hook();
	  msg_no = 0;
	  seq_no = 0;
          return 2;
	}  
    	sta1_flag = 0;  
	while (try_num < MAX_TRY && !sta1_flag)
	 { if ( !com_write_port_time(out_buf, out_len, TIME_OUT) ||
                !com_read_pack_time(in_buf, TIME_OUT) || !verify(in_buf,1))
             try_num++;
	   else
	    { try_num = 0;
	      sta1_flag = 1;
              stage = 2;
	    } 
	 }    
        while (try_num < MAX_TRY && !sta2_flag)
        { if (!com_read_pack_time(in_buf, TIME_OUT) || !(ret_code=verify(in_buf,2)))
             try_num++;
	  else
	   { ack_hook(' ');
	     sta2_flag = finish = 1;
	     msg_no++;
	     if (msg_no > 99)
	        msg_no = 0;
	     seq_no++;
     	     if (seq_no > 99)
	        seq_no = 0;
	   }
	}
     }  
   if (ret_code!=1)
      ret_code = 0;
   return ret_code;
 }
             
int verify(char *chk_str, int type)
  { int imsg_no, iseq_no;
    char i_ack, i_acode, i_sum;
    return 1;
    memcpy(tmp_buf, in_buf, 700);
    i_sum = in_buf[in_len-2];
    tmp_buf[in_len-2] = 0x0;
    if (i_sum != check_sum(tmp_buf))
     { put_str(23,10, "Check_sum Error !");
     }   
    if (type == 1)  
     { sscanf(chk_str+1, "%c%02d%c%c", &i_ack,&iseq_no,&i_acode, &i_sum);
       if (i_ack != ACK || iseq_no != seq_no || i_acode == 'E')
          return 0;
     }
    else
     { sscanf(chk_str+1, "%02d%02d%c", &iseq_no, &imsg_no, &i_acode);
       if (imsg_no != msg_no || iseq_no != seq_no)
          return 0;
       else 
         if (i_acode=='E')
            return -1;
     }	  
    return 1; 
}
    	        
int init_para()
  { static FILE *ftr;
    static char dev_file[50], err_file[50], log_file[50]; 
    static int num=0;
    if ((ftr = fopen(INIT_FILE, "r")) == NULL)
       return(0);
    for (num=0; num < en_no; num++)
       if (fgets(tmp_buf, 80, ftr) == NULL)
          { printf("Retry_No is greater than max.-line-no of init_file. \n");
            return(0);
          }
   sscanf(tmp_buf,"%c %c %s %s %s %s", &sysid, &tflag, dev_file,
           err_file,log_file, act_file);
   if ((Err_Fd = open(err_file, O_RDWR | O_CREAT, 0666)) < 0)
    { printf("Open Error Log File Failed: %s !\n", err_file);
      return(0);
    }
   if ((Log_Fd = open(log_file, O_RDWR | O_CREAT, 0666)) < 0)
    { printf("Open Transaction Log File Failed: %s !\n", log_file);
      return(0);
    }
   
   lseek(Err_Fd, 0L, SEEK_END);
   lseek(Log_Fd, 0L, SEEK_END);

   Tot_Act = 0;
   
   if (!com_open_port(dev_file))
      { printf("Open Port Error !");
	exit(1);
      }
    init_scr_mem((en_no-1)*4, en_no*4 - 1);
    put_scr_mem(0, 15, " ** BMS TO Stratus Async_Hook MONITOR **");
    sprintf(tmp_buf, "(%1d) %s", en_no, tmp_buf);
    put_scr_mem(en_no*4-3, 0, tmp_buf);
    put_scr_mem(en_no*4-2, 0, "BMS:");
    put_scr_mem(en_no*4-1, 0, "RTN:");
    if (en_no != 6)
       put_scr_mem(en_no*4, 0, "_________________________________________________________________________");
    init_act();
    put_str(23, 10, "Sync .....!");
    sync_hook();
    strcpy(msysid,"A");
    strcpy(mactcode,"O");
    strcpy(mpagerid,"          ");
    sprintf(mcontent, "86129     112886C01ASYN-%1d OK!                              ",en_no);
    process_cs();
    SAM_PAG.repeat = 'N';
    SAM_PAG.l_repeat = 'N';
/*    SAM_PAG.tone_type = 'D';  */
    strcpy(SAM_PAG.f_msg, "888");
    strcpy(SAM_PAG.c_msg, "888");
    memset(&SAM_PAG.f_msg[3], ' ',sizeof(SAM_PAG.f_msg)-3);
    memset(&SAM_PAG.c_msg[3], ' ',sizeof(SAM_PAG.c_msg)-3);
    return(1);
}


void init_act()  
{  FILE *ftr;
   time_t clock;
   struct tm *tptr;

   initscr();                                   
   refresh();
   Tot_Act = Cur_Act = Tot_Count = Err_Count = 0;
   time(&clock);
   tptr = localtime(&clock);
   cur_time = 60*tptr->tm_hour + tptr->tm_min;
   pre_time = cur_time;
   put_str(0, 20, "POST DATA TO STRATUS MONITOR");
   sprintf(tmp_buf, "----------------------------          %c   %02d-%02d-%02d", sysid,tptr->tm_year, tptr->tm_mon+1, tptr->tm_mday);
   put_str(1, 20, tmp_buf);
       
   sprintf(tmp_buf,"  TIME: %02d:%02d:%02d  Tot:%06d  Err:%05d  Null_L:%02d", 
   tptr->tm_hour, tptr->tm_min, tptr->tm_sec, Tot_Count, Err_Count,null_loop);
   put_str(2, 3, tmp_buf); 
   put_str(3,  0, "BMS: ");
   put_str(5,  0, "OUT1:");
   put_str(7,  0, "IN1 :");
   put_str(8,  0, "IN2 :");
   put_str(10, 0, "OUT2:");
   put_str(23, 0, "MESSAGE:");
   
   put_str(12, 25, "TIMER PROCEDURE TABLE");
   put_str(13, 25, "---------------------");
	      
   if ((ftr = fopen(act_file, "r")) == NULL)
      put_str(23, 10, "EMPTY ACTION FILE !");
   else
    { while (fgets(tmp_buf, 80, ftr) != NULL)
       { if (tmp_buf[0] != '*')
	 {  /* put_str(15+Tot_Act, 5, tmp_buf); */
	    sscanf(tmp_buf, "%s", act_slot[Tot_Act].time);
            strcpy(act_slot[Tot_Act].command, &tmp_buf[6]);
	    tmp_buf[2] = 0;
	    put_str(14+Tot_Act, 5, act_slot[Tot_Act].time);
	    put_str(14+Tot_Act, 20, act_slot[Tot_Act].command);
	    Tot_Act++;
	    if (tptr->tm_hour > atoi(tmp_buf) )
		Cur_Act = Tot_Act;                    
	  }                                                       
       }
       put_str(14+Cur_Act, 1, "-->");
    }
   fclose(ftr);
}

void proc_act()  
{  time_t clock;
   struct tm *tptr;
   int hh,mm;
   int i, act_time;

   time(&clock);
   tptr = localtime(&clock);
   sprintf(tmp_buf,"  TIME: %02d:%02d:%02d  Tot:%06d  Err:%05d  Null_L:%02d", 
   tptr->tm_hour, tptr->tm_min, tptr->tm_sec, Tot_Count, Err_Count,null_loop);
   put_str(2, 3, tmp_buf); 
   put_scr_mem(en_no*4-3, 20, tmp_buf);
   cur_time = 60*tptr->tm_hour + tptr->tm_min;
   if (pre_time < cur_time)
      pre_time = cur_time;
   else
      return;
   for (i=Cur_Act; i<Tot_Act; i++)   
       { sscanf(act_slot[i].time, "%02d:%02d", &hh, &mm);
	 act_time = 60 * hh + mm;
	 if (act_time <= cur_time)
	  { system(act_slot[i].command);
            put_str(23, 10, act_slot[i].command);
	    Cur_Act++;
	    put_str(14+Cur_Act-1, 1, "   ");
	    put_str(14+Cur_Act, 1, "-->");
	  } 
	 else
	  return;
     }
 }         
	    
void sync_hook() 
 { com_flush_port();
   memset(out_buf, '\0', 700);
   out_buf[0]=STX;
   out_buf[1]=SYN;
   out_buf[2]=check_sum(out_buf);
   out_buf[3]=ETX;
   put_str(23, 10, "Sync hook .......");
   while (!com_write_port_time(out_buf, strlen(out_buf), TIME_OUT))
      put_str(23, 10, "Sync data fail !");
   put_str(23, 10, "Sync data ....... !");
   sleep(15);
 }

int ack_hook( char ret_code)
 { memset(out_buf, '\0', 700);
   out_buf[0]=STX;
   out_buf[1]=ACK;
   sprintf(&out_buf[2], "%02d", seq_no);
   out_buf[4]=ret_code;
   out_buf[5]=check_sum(out_buf);
   out_buf[6]=ETX;
   put_str(23, 10, "ACK HOOK ..........");
   while (try_num<MAX_TRY && !com_write_port_time(out_buf, strlen(out_buf), TIME_OUT))
    { put_str(23, 10, "ACK HOOK fail !");
      try_num++;
    }
   if (try_num == 3)
      return 0;
   else
      return 1;    
 }   

int  com_open_port(device)
 char *device;
{
  /*  Port_Fd = open(device, O_RDWR | O_NDELAY);        */
   Port_Fd = open(device, O_RDWR);      
   if (Port_Fd < 0)
      return 0;
   com_init_port(Port_Fd);
   return 1;
}

int com_close_port(void)
{
   /* reset port */
   ioctl(Port_Fd, TCSETA, &Tsaved);
   close(Port_Fd);
}

int  com_init_port(fd)
int fd;
{
   struct termio tnew;

   ioctl(fd, TCGETA, &tnew);

   /* save for restore when close port */  
   Tsaved = tnew;

   tnew.c_iflag = 0;
   tnew.c_oflag = 0;
   tnew.c_lflag = 0;
   
   tnew.c_cflag = 0;
   tnew.c_cflag |= B9600 | CS8 | CREAD | CLOCAL;
   tnew.c_cc[VMIN] = 1;  /* valid for 1 character */
   tnew.c_cc[VTIME]= 1;
   ioctl(fd, TCSETA, &tnew);
   com_flush_port();
}

void com_flush_port(void)
{
    char ch;
   ioctl(Port_Fd,TCFLSH,2);
}

int com_read_pack_time(str, timeout)
 short timeout;
 char  *str;
{
   int i, j, pack_flag;
   long initial, current;

   initial = time(0);
   pack_flag = j = 0;
   do {
      i = 0;
      alarm(timeout);
      i = read(Port_Fd, &str[j], 1);
      current = time(0);
      if (i>0)
       { /* sprintf(tmp_buf,"Receive:[%02X %c] i=%2d",str[j], str[j], i); 
            put_str(j, 20, tmp_buf);  */
         if (pack_flag == 0 )
          { if (str[j] == STX)
             { j = 1;
               pack_flag = 1;
             } 
          }
         else 
          { if (str[j] == ETX)
               pack_flag = 2;
            j++;
          }
        }
   } while (pack_flag!=2 && (current - initial) < timeout);
   alarm(0);

   if (pack_flag == 2)
    { memset(tmp_buf, '\0', 151);
      memcpy(tmp_buf, str, 150);
      if (stage==1)
         put_str(7, 5, tmp_buf);
      else
         put_str(8, 5, tmp_buf);
      in_len = j;
      return j;
    }
   return 0;
}

int com_write_port_time(str, num, timeout)
 short num, timeout;
 char  *str;
{  int i = 0, j = 0, k, n = 0;
   long initial, current;

   k = num;
   initial = time(0);
   memset(tmp_buf, '\0', 151);
   memcpy(tmp_buf, str, 150);
   if (stage==1)
      put_str(5, 5, tmp_buf);
   else
      put_str(10, 5, tmp_buf);
   do {
      i = 0;
      i = write(Port_Fd, &str[j], k);
      current = time(0);
      if (i)
 initial = current; 
      k -= i;
      j += i;
   } while (j < num && (current - initial) < timeout);

   if (j == num)
      return 1;

   return 0;
}

/*** define the function checksum() ***/
 char check_sum(bmsdata)
 char *bmsdata;
{
   int i;
    char sum;
   i=1;
   sum=bmsdata[0];
   while ((bmsdata[i]!='\0')&&(bmsdata[i]!='\n')){
      sum = sum ^ bmsdata[i];
      i++;
   }
   return(sum);
}

 char check_sum_1(char *bmsdata,int len)
{ int i;
   char sum;
   i=1;
   sum=bmsdata[0];
   for (i=1; i<len; i++)
   {
      sum = sum ^ bmsdata[i];
      i++;
   }
   return(sum);
}
void put_str(int row, int col, char *str)
 { int i;
   char disp[162];

   strcpy(disp,str); 
   move(row, col);
   addstr(disp);
   refresh();
   if (row>=22)
    { put_scr_mem(en_no*4-1, 35, "                                                    ");
      put_scr_mem(en_no*4-1, 40, str);
    }
   return;
  }   



void sql_error(msg) 
char *msg;
{ 
    char err_msg[700];
    int buf_len, msg_len;

    /* EXEC SQL WHENEVER SQLERROR CONTINUE; */ 

    printf("\n%s\n", msg);

/* Call sqlglm() to get the complete text of the
 * error message.
 */
    buf_len = sizeof (err_msg);
    sqlglm(err_msg, &buf_len, &msg_len);
    printf("%.*s\n", msg_len, err_msg);

    /* EXEC SQL ROLLBACK RELEASE; */ 
{
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )288;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcex(&sqlctx, &sqlstm, &sqlfpn);
}

    exit(1);
}


void alarm_handle()
 { put_str(23, 10, "Alarm Time-out!                                         ");
 } 

void quit_handle()
 { put_str(23, 10, "User Abort, Quit Application !                          ");
   system("stty sane");
   /* EXEC SQL COMMIT WORK RELEASE; */ 
{
   sqlstm.iters = (unsigned int  )1;
   sqlstm.offset = (unsigned int  )302;
   sqlstm.cud = sqlcud0;
   sqlstm.sqlest = (unsigned char  *)&sqlca;
   sqlstm.sqlety = (unsigned short)0;
   sqlcex(&sqlctx, &sqlstm, &sqlfpn);
}
 
   exit(1);
 } 
