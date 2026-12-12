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
           char  filnam[12];
};
static const struct sqlcxp sqlfpn =
{
    11,
    "post_ctc.pc"
};


static unsigned long sqlctx = 164883;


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
   unsigned char  *sqhstv[8];
   unsigned long  sqhstl[8];
            short *sqindv[8];
   unsigned long  sqharm[8];
   unsigned long  *sqharc[8];
} sqlstm = {8,8};

/* Prototypes */
extern void sqlcxt (void **, unsigned long *,
                    struct sqlexd *, const struct sqlcxp *);
extern void sqlcx2t(void **, unsigned long *,
                    struct sqlexd *, const struct sqlcxp *);
extern void sqlbuft(void **, char *);
extern void sqlgs2t(void **, char *);
extern void sqlorat(void **, unsigned long *, void *);

/* Forms Interface */
static const int IAPSUCC = 0;
static const int IAPFAIL = 1403;
static const int IAPFTL  = 535;
extern void sqliem(char *, int *);

 static const char *sq0003 = 
"select SYSID ,RESPCODE ,ACTCODE ,TO_CHAR(POSTTIME,'MM/DD HH24:MI') ,OPERATO\
R ,PAGERID ,CONTENT ,ROWID  from POSTOUT            ";
 static const char *sq0002 = 
"select SYSID ,RESPCODE ,ACTCODE ,TO_CHAR(POSTTIME,'MM/DD HH24:MI') ,OPERATO\
R ,PAGERID ,CONTENT ,ROWID  from POSTDATA where ((RESPCODE='  ' or RESPCODE='\
-2') or RESPCODE='-1') order by RESPCODE           ";
typedef struct { unsigned short len; unsigned char arr[1]; } VARCHAR;
typedef struct { unsigned short len; unsigned char arr[1]; } varchar;

/* cud (compilation unit data) array */
static const short sqlcud0[] =
{8,4130,
2,0,0,1,0,0,27,77,0,3,3,0,1,0,1,97,0,0,1,10,0,0,1,10,0,0,
28,0,0,3,127,0,9,110,0,0,0,0,1,0,
42,0,0,2,203,0,9,113,0,0,0,0,1,0,
56,0,0,3,0,0,13,117,0,8,0,0,1,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,
97,0,0,2,97,0,0,2,97,0,0,
102,0,0,2,0,0,13,120,0,8,0,0,1,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,2,97,0,0,
2,97,0,0,2,97,0,0,2,97,0,0,
148,0,0,4,36,0,2,142,0,1,1,0,1,0,1,97,0,0,
166,0,0,5,0,0,29,145,0,0,0,0,1,0,
180,0,0,6,92,0,5,156,0,3,3,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,
206,0,0,7,79,0,5,163,0,3,3,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,
232,0,0,8,0,0,29,169,0,0,0,0,1,0,
246,0,0,3,0,0,15,173,0,0,0,0,1,0,
260,0,0,2,0,0,15,183,0,0,0,0,1,0,
274,0,0,9,0,0,30,205,0,0,0,0,1,0,
288,0,0,10,0,0,32,910,0,0,0,0,1,0,
302,0,0,11,0,0,30,922,0,0,0,0,1,0,
};


/*
  post_ctc.pc
 
  The program connects to ORACLE, declares and opens a cursor, 
  fetches the data that is BMS-application sending to paging system.
  Then send the data to the Stratus Paging system according async_hook
  protocol, and puts the responsed data into the postdata table
  for BMS-application reading.
  
  Modified: 
   96.12.xx porting to Guangzhou. special for CTC.
   96.12.30 mcontent[501] -> mcontent[517]   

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
#include "post_ctc.h"

static char in_buf[700], out_buf[700], tmp_buf[700], str_buf[700],
           act_file[50],sysid,tflag, msg_buf[700],dev_file[50],restart[60];
static char msysid[2], mrespcode[3],mreadflag[2],mactcode[2],mposttime[14],
            moperator[9], mrowid[19],mpagerid[11],mcontent[601];
static struct termio Tsaved;
static int max_station, max_channel, Ctc_Log_Fd;
static Ctc_Station station[50];
static Ctc_Channel channel[16];
static int msg_no, seq_no, try_num, in_len=0, stage=1,null_loop=0,en_no=0;
static int Port_Fd=-1,  Act_Fd, Err_Fd, Tot_Act, Cur_Act, init_flag=1,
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
  if (en_no <=0 || en_no >8 )
   { printf("Entry_No. must be 1-8. \n");       
     exit(1);
   }
  else
   sprintf(restart,"nohup post %s 1>/dev/null 2>/dev/null &",argv[1]);

/* Connect to ORACLE. */ 
  
  signal(SIGALRM, alarm_handle);
  signal(SIGINT,  quit_handle); 
  signal(SIGINT,  SIG_IGN);    
  if (en_no > 6)
     open_scr_mem(4);
  else
     open_scr_mem(1);
  strcpy(username, "__SET_AT_DEPLOY__"); 
  /* EXEC SQL WHENEVER SQLERROR DO sql_error("ORACLE error--"); */ 

  /* EXEC SQL CONNECT :username; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 3;
  sqlstm.iters = (unsigned int  )10;
  sqlstm.offset = (unsigned int  )2;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlstm.sqhstv[0] = (unsigned char  *)username;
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

 
   init_flag=0;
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
           struct sqlexd sqlstm;

           sqlstm.sqlvsn = 8;
           sqlstm.arrsiz = 3;
           sqlstm.stmt = sq0003;
           sqlstm.iters = (unsigned int  )1;
           sqlstm.offset = (unsigned int  )28;
           sqlstm.cud = sqlcud0;
           sqlstm.sqlest = (unsigned char  *)&sqlca;
           sqlstm.sqlety = (unsigned short)0;
           sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
           if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
         }
        else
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

 
        memset(tmp_buf, '\0', 700);
        for (;;) 
        { if (null_loop > NULL_COUNT)
            /* EXEC SQL FETCH outcur INTO :msysid,:mrespcode,:mactcode,:mposttime,
                           :moperator,:mpagerid,:mcontent,:mrowid; */ 

{
            struct sqlexd sqlstm;

            sqlstm.sqlvsn = 8;
            sqlstm.arrsiz = 8;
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
            sqlstm.sqhstl[6] = (unsigned long )601;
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
            sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
            if (sqlca.sqlcode == 1403) break;
            if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
          else
            /* EXEC SQL FETCH postcur INTO :msysid,:mrespcode,:mactcode,:mposttime,
                           :moperator,:mpagerid,:mcontent,:mrowid; */ 

{
            struct sqlexd sqlstm;

            sqlstm.sqlvsn = 8;
            sqlstm.arrsiz = 8;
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
            sqlstm.sqhstl[6] = (unsigned long )601;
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
            sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
            if (sqlca.sqlcode == 1403) break;
            if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
          if (msysid[0] != sysid)
             continue;
          sprintf(tmp_buf,"%s%s%s%s%s%s",msysid,mactcode,mposttime,moperator,mpagerid,mcontent);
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
          process_cs();        
          if (null_loop > NULL_COUNT)
           {  if (atoi(mrespcode) != -2)
               /* EXEC SQL DELETE POSTOUT
                      WHERE ROWID=:mrowid; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 8;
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
               sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
               if (sqlca.sqlcode == 1403) break;
               if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

    
             if (out_count>=OUT_TOTAL)
              { /* EXEC SQL COMMIT; */ 

{
                struct sqlexd sqlstm;

                sqlstm.sqlvsn = 8;
                sqlstm.arrsiz = 8;
                sqlstm.iters = (unsigned int  )1;
                sqlstm.offset = (unsigned int  )166;
                sqlstm.cud = sqlcud0;
                sqlstm.sqlest = (unsigned char  *)&sqlca;
                sqlstm.sqlety = (unsigned short)0;
                sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
                if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

    
                break;
              }
             else
               if (tflag=='M')
                out_count += 1;
               else 
                out_count = 2;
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
                struct sqlexd sqlstm;

                sqlstm.sqlvsn = 8;
                sqlstm.arrsiz = 8;
                sqlstm.stmt = "update POSTDATA  set RESPCODE=:b0,POSTTIME=s\
ysdate ,READFLAG='Y',CONTENT=:b1 where ROWID=:b2";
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
                sqlstm.sqhstl[1] = (unsigned long )601;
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
                sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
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
                struct sqlexd sqlstm;

                sqlstm.sqlvsn = 8;
                sqlstm.arrsiz = 8;
                sqlstm.stmt = "update POSTDATA  set RESPCODE=:b0,POSTTIME=s\
ysdate ,CONTENT=:b1 where ROWID=:b2";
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
                sqlstm.sqhstl[1] = (unsigned long )601;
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
                sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
                if (sqlca.sqlcode == 1403) break;
                if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

    
           }
          /* EXEC SQL COMMIT; */ 

{
          struct sqlexd sqlstm;

          sqlstm.sqlvsn = 8;
          sqlstm.arrsiz = 8;
          sqlstm.iters = (unsigned int  )1;
          sqlstm.offset = (unsigned int  )232;
          sqlstm.cud = sqlcud0;
          sqlstm.sqlest = (unsigned char  *)&sqlca;
          sqlstm.sqlety = (unsigned short)0;
          sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
          if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

    
        } 
        if (null_loop>NULL_COUNT)
         { if (tflag == 'M' || null_loop>2*NULL_COUNT) 
            { /* EXEC SQL CLOSE outcur; */ 

{
              struct sqlexd sqlstm;

              sqlstm.sqlvsn = 8;
              sqlstm.arrsiz = 8;
              sqlstm.iters = (unsigned int  )1;
              sqlstm.offset = (unsigned int  )246;
              sqlstm.cud = sqlcud0;
              sqlstm.sqlest = (unsigned char  *)&sqlca;
              sqlstm.sqlety = (unsigned short)0;
              sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
              if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


              put_str(23,10, "Return to POSTDATA ....                ");
              if (tflag=='M')
                 null_loop = 0;
              else
                 null_loop = NULL_COUNT;
              out_count = 1;
            }
         }
        else
           /* EXEC SQL CLOSE postcur; */ 

{
           struct sqlexd sqlstm;

           sqlstm.sqlvsn = 8;
           sqlstm.arrsiz = 8;
           sqlstm.iters = (unsigned int  )1;
           sqlstm.offset = (unsigned int  )260;
           sqlstm.cud = sqlcud0;
           sqlstm.sqlest = (unsigned char  *)&sqlca;
           sqlstm.sqlety = (unsigned short)0;
           sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
           if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


        if (null_loop)
          { proc_act();  
            null_loop += 1;
            if (tflag=='M')
             { sleep(SLEEP_TIME_M);
               if (null_loop == NULL_COUNT - 1)
                   null_loop = 1;
             }
            else
               sleep(SLEEP_TIME_S);

            msysid[0]=sysid;
            msysid[1]=0x0;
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
    struct sqlexd sqlstm;

    sqlstm.sqlvsn = 8;
    sqlstm.arrsiz = 8;
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )274;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
    if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
    exit(0); 
} 


/****    Process BMS Transaction Record  *****/
void process_cs()
 { static  char tmp1[10], tmp2[10], tmp3[10], tmp4[11], tmp5[10];
   static  char cont[97], new_id[9], pager_id[11];
   static int status, fd, i;
   static Hook_Acc *tmp_str;

   memset(str_buf, 0x0, 700);
   memset(out_buf, 0x0, 700);
   memset(in_buf, 0x0, 700);
   status =0;
   for (i=0; i<sizeof(Hook_Acc); i++)
       if (mcontent[i] == 0x0)
          mcontent[i] = ' ';
   if (mactcode[0]=='W' || mactcode[0]=='M' || mactcode[0]=='D' ) 
     {  memcpy(str_buf, mcontent, sizeof(Hook_Acc)); 
        str_buf[sizeof(Hook_Acc)]=0x0;
        write(Log_Fd, mposttime,strlen(mposttime));
        write(Log_Fd, mactcode, strlen(mactcode));
        write(Log_Fd, moperator, strlen(moperator));
        write(Log_Fd, mpagerid, strlen(mpagerid));
        write(Log_Fd, mcontent, strlen(mcontent));
        write(Log_Fd, "\n", 1);
     }
   tmp_str = (Hook_Acc *) str_buf;
   switch(mactcode[0])
    { case 'R':      /* Read CDB  */
               status = hook_tran(mpagerid, 'R');
               
	       if (status==0)
                { modi_line_feed();
                  memcpy(mcontent, in_buf+16, sizeof(Hook_Acc));
                }
	       break;
      case 'M':  /*   modify CDB  */
               status = hook_tran(mpagerid, 'R');
	       if (status==0)
                { modi_line_feed();
                  modi_str_acc(in_buf+16, str_buf);
                  memset(in_buf, 0x0, 700);
                  memcpy((char *)(tmp_str->ips_pn),"1 ", 2);
                  status = hook_tran(mpagerid, 'C');
                }
               break; 
      case 'W':      /*write CDB    */
            if ((status=hook_tran(mpagerid, 'D'))!=7) 
             { memset(out_buf, 0x0, 700);
               memset(in_buf, 0x0, 700);
/*             memcpy((char *) (tmp_str->ips_pn),"1 ", 2); */
               if (!(status= hook_tran(mpagerid, 'A')))
                { memset(out_buf, 0x0, 700);
                  memset(in_buf, 0x0, 700);
                  memcpy(SAM_PAG.c_msg, GREET_N, strlen(GREET_N));
                  memcpy(SAM_PAG.f_msg, SAM_PAG.c_msg, 10);
                  memcpy(str_buf, &SAM_PAG, sizeof(Hook_Pag));
/*                hook_tran(mpagerid, 'P');  */
                }
             }
	    break;   
     case 'P':      /* Paging Customer */
/*             if (tflag == 'S')
                { proc_act(); 
                  if (cur_time >420 && cur_time < 800)
                     break;
                } */
               proc_act(); 
               status = 0;
               if (cur_time >420 && cur_time < 1300)
                { memcpy(str_buf, mcontent, sizeof(Hook_Pag));
                  str_buf[sizeof(Hook_Pag)]=0x0;
                  status = hook_tran(mpagerid, 'P');
                }
	       break;
     case 'D':      /* Dele Customer CDB   */
               status = hook_tran(mpagerid, 'D');
	       break;
     case 'U':      /* Reserve Customer CDB   */
               status = hook_tran(mpagerid, 'U');
	       break;
     case 'S':     /* Scan Station Customer */
            if (cur_time >420 && cur_time < 800)
               break;   
            sscanf(mcontent, "%s",tmp_buf);
	    if ((fd = open(tmp_buf, O_CREAT | O_WRONLY, 0777))<0)
	     { sprintf(tmp_buf, "Open Station File Failed ! %s\n", tmp_buf);
               put_str(23, 10, tmp_buf);
	       return;
	     }
	    lseek(fd, 0L, SEEK_END);
	    memset(cont, ' ', 80);
	    cont[80] = 0x0;
	    strcpy(pager_id, mpagerid);
            if (pager_id[0]=='A' || pager_id[1]=='8')
             { memcpy(cont, "000",3);
               memcpy(cont+3, pager_id+1, 2);
             }
            else
             { cont[0] = '0';
               memcpy(cont+1, pager_id, 4);
             }
	    for(i=1; i<=atoi(mpagerid+4); i++)
	      { sprintf(&pager_id[4], "%06d", i);
	        if ((status = hook_tran(pager_id, 'R')) == 0)
		 { modi_line_feed(); 
                   tmp_str = (Hook_Acc *)(in_buf+16);
                   if (tmp_str->status=='A')
                    { if (atoi(mpagerid+4)>9999) 
                         memcpy(cont+5, pager_id+5,5);
                      else
                         memcpy(cont+5, pager_id+6,4);
                      memcpy(&cont[10], &tmp_str->status, 1);
                      memcpy(&cont[12], tmp_str->capcode1, 6);
                      memcpy(&cont[19], tmp_str->page_type,2);
                      memcpy(&cont[22], "000",3);
                      memcpy(&cont[26], tmp_str->capcode2, 7);
                      memset(&cont[34], '\n', 1);
                      memset(&cont[35], '\0', 1);
		      write(fd, cont, strlen(cont));
                    }
		 }
                in_buf[35] = 0x0;
                put_scr_mem(en_no*4-1, 5, in_buf+1);  
               }
	    close(fd);
            status = 0;
            break;
     case 'N':     /* Match BMS Data */
            if (cur_time >420 && cur_time < 800)
               break;
	    strcpy(pager_id, mpagerid);
            sscanf(mcontent, "%d",&fd);
            memset(tmp1, 0x0, 10);
            memset(tmp2, 0x0, 10);
            memset(tmp3, 0x0, 10);
            memset(tmp4, 0x0, 11);
	    for(i=fd; i<=atoi(mpagerid+4); i++)
	      { sprintf(&pager_id[4], "%06d", i);
	        if ((status = hook_tran(pager_id, 'R')) == 0)
		 { modi_line_feed(); 
                   tmp_str = (Hook_Acc *)(in_buf+16);
                   if (tmp_str->status == 'A')
                    { tmp1[0] = tmp_str->status;
                      memcpy(tmp2, tmp_str->out_pwd, 4);
                      memcpy(tmp3, tmp_str->capcode1, 9);
                      memcpy(tmp4, tmp_str->actname1, 10);
/*                    EXEC SQL EXECUTE
                        BEGIN
                          SP_SCAN(:pager_id,:tmp1,:tmp2,:tmp3,:tmp4,:mrespcode);                        END;
                      END-EXEC;  */
                      put_scr_mem(en_no*4-1, 5, in_buf);
                      if (atoi(mrespcode) < 0)
                         break;
                    }
                 }
              }
              break;
     case 'O':      /* Capcode Paging    */
               memcpy(str_buf, mcontent, sizeof(Cap_Pag));
               str_buf[sizeof(Cap_Pag)]=0x0;
               status = hook_tran(pager_id, 'O'); 
               break;
    }
   Tot_Count++;
   put_scr_mem(en_no*4-1, 5, in_buf+1);  
   put_scr_mem(en_no*4-1, 5+abs(strlen(in_buf)-2), "                                                             ");  
   if (status) 
    { Err_Count++;
      write(Err_Fd, mposttime,strlen(mposttime));
      write(Err_Fd, mactcode, strlen(mactcode));
      write(Err_Fd, moperator, strlen(moperator));
      write(Err_Fd, mpagerid, strlen(mpagerid));
      write(Err_Fd, in_buf+5, strlen(in_buf+5));
      write(Err_Fd, "\n", 1);
    }
   else
    send_ctc();
   if (status == 7)
      strcpy(mrespcode,"-2");
   else
      sprintf(mrespcode, "%02d", status);
 }

void modi_line_feed()
 { int i,j;
   j = 0;
   for (i=0; i<700; i++)
       if (in_buf[i] != 0x0a)
        { tmp_buf[j] = in_buf[i];
          j += 1;
        }
   memcpy(in_buf, tmp_buf, 700);
 } 

void modi_str_acc(char *in_msg, char *out_msg)
 { Hook_Acc *tmp1;
   int i;
   for (i=0; i<sizeof(Hook_Acc); i++)
     {  if (out_msg[i] == '$')
           out_msg[i] = in_msg[i];  
     }
   tmp1 = (Hook_Acc *) out_msg;
/* memcpy(tmp1->ips_pn,"1 ", 2);*/
 } 

      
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
           sprintf(&out_buf[1],"%02d%02dC%s%s",seq_no,msg_no,pager_id,str_buf);
           break;
      case 'D':
           sprintf(&out_buf[1], "%02d%02dD%s", seq_no, msg_no, pager_id);
           break;
      case 'U':
           sprintf(&out_buf[1], "%02d%02dU%s", seq_no, msg_no, pager_id);
           break;
      case 'O':
           sprintf(&out_buf[1], "%02d%02dO%s", seq_no, msg_no, str_buf);
           break;               
      others: return 0;
    }
     send_msg_len = strlen(out_buf)+2;
     out_buf[send_msg_len-2]=check_sum(out_buf);
     out_buf[send_msg_len-1]=ETX;
     memcpy(msg_buf, out_buf, send_msg_len);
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
    memcpy(tmp_buf, in_buf, 700);
    i_sum = in_buf[in_len-2];
    tmp_buf[in_len-2] = 0x0;
    if (i_sum != check_sum(tmp_buf))
     { put_str(23,10, "Check_sum ..... !");
     }   
    if (type == 1)  
     { sscanf(chk_str+1, "%c%02d%c%c", &i_ack,&iseq_no,&i_acode, &i_sum);
       if (i_ack != ACK || iseq_no != seq_no || i_acode == 'E')
          return 0;
     }
    else
     { sscanf(chk_str+1, "%02d%02d%c", &iseq_no, &imsg_no, &i_acode);
       if (imsg_no != msg_no || iseq_no != seq_no || iseq_no != msg_no)
          return 0;
       else 
         if (i_acode=='E')
            return -1;
     }	  
    return 1; 
}
    	        
int init_para()
  { static FILE *ftr;
    static char err_file[50], log_file[50]; 
    static int num=0,i;
    if (open_msg_que(8))
     { printf("Connect message queue fail !\n");
       return(0);
     }
    if ((ftr = fopen("/usr/users/oracle/process/ctc_stat.ini", "r")) == NULL)
     { printf("Can't open file ctc_stat.ini !\n");
       return(0);
     }
    i = 0;
    while (fgets(in_buf, 80, ftr) != NULL)
      { sscanf(in_buf, "%d %d %s", &station[i].str, &station[i].no, station[i].ctc);
        i++;
      }
    max_station = i;
    fclose(ftr);
    if ((ftr = fopen("/usr/users/oracle/process/ctc_chan.ini", "r")) == NULL)
     { printf("Can't open file ctc_chan.ini !\n");
       return(0);
     }
    i = 0;
    while (fgets(in_buf, 80, ftr) != NULL)
      { sscanf(in_buf, "%c %4d", &channel[i].ctc, &channel[i].str);
        i++;
      }
    max_channel = i;
    fclose(ftr);
    if ((ftr = fopen(INIT_FILE, "r")) == NULL)
       return(0);
    for (num=0; num < en_no; num++)
       if (fgets(tmp_buf, 80, ftr) == NULL)
          { printf("Retry_No is greater than max-line-no of init_file. \n");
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
   if ((Ctc_Log_Fd = open("/usr/users/oracle/process/ctc.log", O_RDWR | O_CREAT, 0666)) < 0)
    { printf("Open Transaction Log File Failed: %s !\n", log_file);
      return(0);
    }
   lseek(Err_Fd, 0L, SEEK_END);
   lseek(Log_Fd, 0L, SEEK_END);

   Tot_Act = 0;
   if (en_no>6)
      en_no -= 6;
   
    init_scr_mem((en_no-1)*4, en_no*4 - 1);
    put_scr_mem(0, 15, " ** BMS TO Stratus Async_Hook MONITOR **");
    sprintf(tmp_buf, "(%1d) %s", en_no, tmp_buf);
    put_scr_mem(en_no*4-3, 0, tmp_buf);
    put_scr_mem(en_no*4-2, 0, "BMS:");
    put_scr_mem(en_no*4-1, 0, "RTN:                            CTC:         ");
    if (en_no != 6)
       put_scr_mem(en_no*4, 0, "_________________________________________________________________________");
    init_act();
    sprintf(mcontent, "86129     112886C01ASYN-%1d OK!                              ",en_no);
    put_str(23, 10, "Sync .....!");
    sync_hook();
    strcpy(msysid,"A");
    strcpy(mactcode,"O");
    strcpy(mpagerid,"          ");
/*  process_cs();  */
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
   put_scr_mem(en_no*4-3, 21, tmp_buf);
   cur_time = 60*tptr->tm_hour + tptr->tm_min;
   if (pre_time < cur_time)
      pre_time = cur_time;
   else
      return;
   for (i=Cur_Act; i<Tot_Act; i++)   
       { sscanf((char *)act_slot[i].time, "%02d:%02d", &hh, &mm);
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
 { /* com_flush_port(); */
   if (Port_Fd >= 0)
      close(Port_Fd);
   while (!com_open_port(dev_file))
    { put_scr_mem(en_no*4-1,5,"Open Port Error ! Restart .......");
      sleep(5);
      system(restart);
      sql_error("Open Port Error !");
    }
   memset(out_buf, '\0', 700);
   out_buf[0]=STX;
   out_buf[1]=SYN;
   out_buf[2]=check_sum(out_buf);
   out_buf[3]=ETX;
   put_str(23, 10, "Sync hook .......");
   if (!com_write_port_time(out_buf, strlen(out_buf), TIME_OUT))
    { put_scr_mem(en_no*4-1,5,"Write Port Error ! Restart .......");
      sleep(5);
      system(restart);
      sql_error("Write Port Error !");
    }
   sleep(45);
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
   if (Port_Fd <= 0)
      return 0;
   com_init_port(Port_Fd);
   return 1;
}

int com_close_port(void)
{
   /* reset port */
   ioctl(Port_Fd, TCSETA, &Tsaved);
   close(Port_Fd);
   return 1;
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
   return 1;
}

void com_flush_port(void)
{
    char ch;
   ioctl(Port_Fd,TCFLSH,2);
   return ;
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
      alarm(timeout);
      i = write(Port_Fd, &str[j], k);
      current = time(0);
      if (i)
 initial = current; 
      k -= i;
      j += i;
   } while (j < num && (current - initial) < timeout);
   alarm(0);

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

void put_str(int row, int col, char *str)
 { int i;
   char disp[81];
   if ((i=strlen(str))>80)
      i = 80;
   memcpy(disp,str,i); 
   disp[i] = 0x0;
/* move(row, col);
   addstr(disp); */
   refresh();
   if (row>=22)
    { put_scr_mem(en_no*4-1, 5, "                 ");
      put_scr_mem(en_no*4-1, 5, str);
    }
   return;
  }   



void sql_error(msg) 
char *msg;
{
  /* EXEC SQL WHENEVER SQLERROR CONTINUE; */ 

  put_scr_mem(23,0,msg);
  if (init_flag)
     printf("\nOracle Error:%s\n", msg);
  else
   { sleep(5);
     system(restart);
   }
  /* EXEC SQL ROLLBACK RELEASE; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 8;
  sqlstm.iters = (unsigned int  )1;
  sqlstm.offset = (unsigned int  )288;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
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
   struct sqlexd sqlstm;

   sqlstm.sqlvsn = 8;
   sqlstm.arrsiz = 8;
   sqlstm.iters = (unsigned int  )1;
   sqlstm.offset = (unsigned int  )302;
   sqlstm.cud = sqlcud0;
   sqlstm.sqlest = (unsigned char  *)&sqlca;
   sqlstm.sqlety = (unsigned short)0;
   sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}

 
   exit(1);
 } 


int str_to_ctc(char *pagerid, int capcode, int chan, int p_type, char status)
  { time_t clock;
    struct tm *tptr;
    int i;
    memset(tmp_buf, 0x0, 80);
    memcpy(tmp_buf, pagerid, 4);
    for (i=0; i<max_station; i++)
      if (station[i].str == atoi(tmp_buf))
         break;
    if (i==max_station)
       return(-1);
    memcpy(tmp_buf, pagerid+4, 6);
    if (station[i].no == 4)
       sprintf(msg_buf, "LF %s%04d ", station[i].ctc, atoi(tmp_buf));
    else
       sprintf(msg_buf, "LF %s%05d ", station[i].ctc, atoi(tmp_buf));
/*  for (i=0; i<max_channel; i++)
      if (channel[i].str == chan)
         break;
    if (i==max_channel)
       i=0;
    sprintf(msg_buf, "%s|1=%c|2=6C", msg_buf, channel[i].ctc); */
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

int send_ctc()
 { static char pagerid[11], capcode[11], chan[5], page[3], Status;
   static Hook_Acc *acc_ptr;
   memset(pagerid, 0x0, 11);
   memset(capcode, 0x0, 11);
   memset(chan,    0x0, 5);
   memset(page,    0x0, 3);
   if (msg_buf[5] == 'A' || msg_buf[5] == 'C' || msg_buf[5] == 'D')
    { acc_ptr = (Hook_Acc *) (msg_buf+16);
      memcpy(pagerid, msg_buf+6, 10);
      memcpy(capcode, acc_ptr->capcode1, 10);
      memcpy(chan,acc_ptr->reg_cha, 4);
      memcpy(page,acc_ptr->page_type, 2);
      Status = acc_ptr->status;
      if (msg_buf[5] == 'D')
         Status = 'S';
      memset(msg_buf, 0x0, 700);
      if (!str_to_ctc(pagerid,atoi(capcode),atoi(chan),atoi(page),Status)) 
      { put_scr_mem(en_no*4-1, 30, "  CTC: ");
        put_scr_mem(en_no*4-1, 36, msg_buf);
        if (!msg_send(8, msg_buf,0, 1L, 0) != 0) 
         { write(Ctc_Log_Fd, "#", 1);
           put_scr_mem(en_no*4-1, 36, "CTC task problem ....");
         }
        write(Ctc_Log_Fd, msg_buf, strlen(msg_buf));
        write(Ctc_Log_Fd, "\n",1);
       } 
     }
    return 1;
}
