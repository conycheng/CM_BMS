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
           char  filnam[19];
};
static const struct sqlcxp sqlfpn =
{
    18,
    "rel_net_pagenum.pc"
};


static unsigned int sqlctx = 20583635;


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
2,0,0,1,0,0,27,23,0,3,3,0,1,0,1,97,0,0,1,10,0,0,1,10,0,0,
28,0,0,2,38,0,6,28,0,0,0,0,1,0,
42,0,0,3,0,0,32,48,0,0,0,0,1,0,
};


/*********************************** 
Vantive_trans.pc
 -- for Vantive进程,30秒检查一次
Author:	 Robert Lu
Created: 98.12.11
***********************************/

#include <stdio.h>
#include <sqlca.h>

void sql_error();
static char buf1[100];

void main(int argc, char **argv[])
{
  char	username[40];
  int	if_goto = 0;

  system("echo Start ...");

  strcpy(username, "__SET_AT_DEPLOY__");
  /*EXEC SQL WHENEVER SQLERROR DO sql_error("ORACLE error--");*/
  /* EXEC SQL CONNECT __SET_AT_DEPLOY__; */ 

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
}


  printf("Connected to ORACLE as user: &s\n", username);

  while(! if_goto)
  {
	/* EXEC SQL EXECUTE
	BEGIN
		SP_CMNET_RELEASE_PAGENUM;
	END;
	END-EXEC; */ 

{
 struct sqlexd sqlstm;

 sqlstm.sqlvsn = 8;
 sqlstm.arrsiz = 3;
 sqlstm.stmt = "begin SP_CMNET_RELEASE_PAGENUM ; END ;";
 sqlstm.iters = (unsigned int  )1;
 sqlstm.offset = (unsigned int  )28;
 sqlstm.cud = sqlcud0;
 sqlstm.sqlest = (unsigned char  *)&sqlca;
 sqlstm.sqlety = (unsigned short)0;
 sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}


	sleep(60);

  }

}

void sql_error(msg)
char *msg;
{
    char err_msg[700];
    int buf_len, msg_len;

    /* EXEC SQL WHENEVER SQLERROR CONTINUE; */ 


    printf("\n%s\n", msg);
    /* EXEC SQL ROLLBACK RELEASE; */ 

{
    struct sqlexd sqlstm;

    sqlstm.sqlvsn = 8;
    sqlstm.arrsiz = 3;
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )42;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}


    exit(1);
}
