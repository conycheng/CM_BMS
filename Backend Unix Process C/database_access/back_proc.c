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
    "back_proc.pc"
};


static unsigned int sqlctx = 277347;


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
   unsigned char  *sqhstv[3];
   unsigned long  sqhstl[3];
            short *sqindv[3];
   unsigned long  sqharm[3];
   unsigned long  *sqharc[3];
} sqlstm = {8,3};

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

typedef struct { unsigned short len; unsigned char arr[1]; } VARCHAR;
typedef struct { unsigned short len; unsigned char arr[1]; } varchar;

/* cud (compilation unit data) array */
static const short sqlcud0[] =
{8,4130,
2,0,0,1,0,0,27,50,0,3,3,0,1,0,1,97,0,0,1,10,0,0,1,10,0,0,
28,0,0,2,43,0,6,58,0,1,1,0,1,0,2,97,0,0,
46,0,0,3,43,0,6,70,0,1,1,0,1,0,2,97,0,0,
64,0,0,4,45,0,6,82,0,1,1,0,1,0,2,97,0,0,
82,0,0,5,46,0,6,94,0,1,1,0,1,0,2,97,0,0,
100,0,0,6,45,0,6,106,0,1,1,0,1,0,2,97,0,0,
118,0,0,7,48,0,6,118,0,1,1,0,1,0,2,97,0,0,
136,0,0,8,42,0,6,130,0,1,1,0,1,0,2,97,0,0,
154,0,0,9,43,0,6,143,0,1,1,0,1,0,2,97,0,0,
172,0,0,10,33,0,6,155,0,0,0,0,1,0,
186,0,0,11,47,0,6,174,0,1,1,0,1,0,2,97,0,0,
204,0,0,12,47,0,6,186,0,1,1,0,1,0,2,97,0,0,
222,0,0,13,0,0,30,196,0,0,0,0,1,0,
236,0,0,14,0,0,32,218,0,0,0,0,1,0,
};


#include <stdio.h>
#include <sqlca.h>
#include <scr_mem.h>
#include <time.h>

static void sql_error();

main(int argc, char **argu)
{ char username[10], password[10];
  char rtn_ptr[20], disp_buf[40];
  time_t clock;
  struct tm *tptr;

  if (argc<2)
   { printf("Usage: back_proc <1-11>\n");
     printf("    1: customer request stop pager\n");
     printf("    2: customer request reopen pager \n");
     printf("    3: clear pager no    \n");
     printf("    4: late-payment call      \n");
     printf("    5: due stop pager         \n");
     printf("    6: Delete Over-Due Number \n");
     printf("    7: BMS match Stratus Data \n");
     printf("    8: HK scan data           \n");
     printf("    9: Report                 \n");
     printf("   10: Broadcast Msg.         \n");
     printf("   11: Due Stop Broadcast     \n");
     exit(1);
   }
  if (atoi(argu[1])<1 || atoi(argu[1])>11)
   { printf("Usage: back_pro <1-11>\n");
     exit(1);
   }
  strcpy(rtn_ptr, "          ");
  strcpy(username, "__SET_AT_DEPLOY__"); 
  open_scr_mem(3);
/*init_scr_mem(0,11);*/
  put_scr_mem(0, 20, "** BMS BackGround PROCESS MONITOR **                       "); 
  put_scr_mem(1, 0, "REQUEST STOP     :");
  put_scr_mem(2, 0, "REQUEST REOPEN   :");
  put_scr_mem(3, 0, "CLEAR PAGER NO   :");
  put_scr_mem(4, 0, "LATE-PAYMENT CALL:");
  put_scr_mem(5, 0, "DUE-STOP PAGER   :");
  put_scr_mem(6, 0, "DELETE DUE PAGER :");
  put_scr_mem(7, 0, "BMS match Stratus:");
  put_scr_mem(8, 0, "HKBMS Scanning   :");
  put_scr_mem(9, 0, "Report Process   :");
  put_scr_mem(10, 0, "Broadcast Msg.   :");
  put_scr_mem(11, 0, "Due Stop Broadcas:");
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
  sqlstm.sqhstl[0] = (unsigned long )10;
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

 
  time(&clock);
  tptr = localtime(&clock);
  switch(atoi(argu[1]))
  {
    case 1 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(1, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.stop_pager(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . stop_pager ( :rtn_ptr ) ; END ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )28;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(1, 40, disp_buf);
               break;
    case 2 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(2, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.reco_pager(:rtn_ptr);   
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . reco_pager ( :rtn_ptr ) ; END ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )46;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(2, 40, disp_buf);
               break;
    case 3 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(3, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.clear_pageno(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . clear_pageno ( :rtn_ptr ) ; END ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )64;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(3, 40, disp_buf);
               break;
    case 4 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(4, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.send_all_call(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . send_all_call ( :rtn_ptr ) ; END \
;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )82;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(4, 40, disp_buf);
               break;
    case 5 :
               sprintf(disp_buf,"START: %02d %02d:%02d ...............................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(5, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.service_stop(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . service_stop ( :rtn_ptr ) ; END ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )100;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

     
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(5, 40, disp_buf);
               break;
    case 6 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(6, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.release_page_no(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . release_page_no ( :rtn_ptr ) ; EN\
D ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )118;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(6, 40, disp_buf);
               break;
    case 7 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(7, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.scan_proc(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . scan_proc ( :rtn_ptr ) ; END ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )136;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(7, 40, disp_buf);
               break;
    case 8 :
               sprintf(disp_buf,"START: %02d %02d:%02d ...............................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(8, 20, disp_buf);
               system("rm -f /usr/users/oracle/process/hk_station.txt");
               /* EXEC SQL EXECUTE
                 BEGIN bms.sp_hk_scan(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . sp_hk_scan ( :rtn_ptr ) ; END ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )154;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

     
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(8, 40, disp_buf);
               break;
    case 9 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(9, 20, disp_buf);
               /* EXEC SQL EXECUTE 
                 BEGIN bms.sto_mas_pager;
                --   bms.sto_report; --97.05.29+
                   /o web report pony+ 97.05.20 o/
                 /o  bms.vol_report; 
                   bms.pager_report;
                   bms.sub_report;
                   bms.tran_pager_report;
                   bms.sp_copy_report;o/ /opony+ 97.06.06o/
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . sto_mas_pager ; END ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )172;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
               if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}


               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(9, 40, disp_buf);
               break;
    case 10 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(10, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.send_fina_call(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . send_fina_call ( :rtn_ptr ) ; END\
 ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )186;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(10, 40, disp_buf);
               break;
    case 11 :
               sprintf(disp_buf,"START: %02d %02d:%02d .................................", tptr->tm_mday,tptr->tm_hour, tptr->tm_min);
               put_scr_mem(11, 20, disp_buf);
               /* EXEC SQL EXECUTE
                 BEGIN bms.send_fina_stop(:rtn_ptr);
                 END;
               END-EXEC; */ 

{
               struct sqlexd sqlstm;

               sqlstm.sqlvsn = 8;
               sqlstm.arrsiz = 3;
               sqlstm.stmt = "begin bms . send_fina_stop ( :rtn_ptr ) ; END\
 ;";
               sqlstm.iters = (unsigned int  )1;
               sqlstm.offset = (unsigned int  )204;
               sqlstm.cud = sqlcud0;
               sqlstm.sqlest = (unsigned char  *)&sqlca;
               sqlstm.sqlety = (unsigned short)0;
               sqlstm.sqhstv[0] = (unsigned char  *)rtn_ptr;
               sqlstm.sqhstl[0] = (unsigned long )20;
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

    
               time(&clock);
               tptr = localtime(&clock);
               sprintf(disp_buf,"     END: %02d %02d:%02d  RTN:%s  ", tptr->tm_mday,tptr->tm_hour, tptr->tm_min, rtn_ptr);
               put_scr_mem(11, 40, disp_buf);
               break;
  }
  /* EXEC SQL COMMIT WORK RELEASE; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 3;
  sqlstm.iters = (unsigned int  )1;
  sqlstm.offset = (unsigned int  )222;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
  if (sqlca.sqlcode < 0) sql_error("ORACLE error--");
}

 
  exit(0);
}

void 
sql_error(msg) 
char *msg;
{ 
    char err_msg[512];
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
    struct sqlexd sqlstm;

    sqlstm.sqlvsn = 8;
    sqlstm.arrsiz = 3;
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )236;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}


    exit(1);
}
