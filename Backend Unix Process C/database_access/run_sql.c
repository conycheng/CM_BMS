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
           char  filnam[11];
};
static const struct sqlcxp sqlfpn =
{
    10,
    "run_sql.pc"
};


static unsigned long sqlctx = 84779;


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

typedef struct { unsigned short len; unsigned char arr[1]; } VARCHAR;
typedef struct { unsigned short len; unsigned char arr[1]; } varchar;

/* cud (compilation unit data) array */
static const short sqlcud0[] =
{8,4130,
2,0,0,1,0,0,27,78,0,3,3,0,1,0,1,97,0,0,1,10,0,0,1,10,0,0,
28,0,0,2,56,0,6,82,0,1,1,0,1,0,2,97,0,0,
46,0,0,3,0,0,27,94,0,3,3,0,1,0,1,97,0,0,1,10,0,0,1,10,0,0,
72,0,0,4,0,0,30,105,0,0,0,0,1,0,
86,0,0,5,0,0,32,122,0,0,0,0,1,0,
};


/******************************************************** 
run_sql.pc
Function: used to run sql script instead of using
          sqlplus __SET_AT_DEPLOY__ @ to run sql, 
          this will hide userid and password 
 Author : Jonson 
 Created: Jan 15, 1999 
 History:
*********************************************************/  

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <sqlca.h>
#include <fcntl.h>
#include <termio.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>

#define  F_CONN_STR    "__SET_AT_DEPLOY__"
#define  S_CONN_USER   "bms/"

/* Declare error handling function. */
void sql_error();

void str_cut(char *str, int s_len)
{ int i;
  for (i=s_len-1; i>=0; i--)
   if (str[i] == ' ' || str[i] == '\0')
      str[i] = '\0';
   else
      break;
   return;
}

void write_log(char *command_str)
{
  int log_fd;
  time_t clock;
  struct tm *tptr;
  char tmp[80];

  time(&clock);
  tptr = localtime(&clock);

  if ((log_fd = open("run_sql.log", O_RDWR | O_CREAT, 0666))<0)
  { printf("open Error Log File!\n");
     exit(1);
  }
  lseek(log_fd, 0L, SEEK_END);
  sprintf(tmp, "%02d-%02d %02d:%02d ",tptr->tm_mon+1,
                  tptr->tm_mday, tptr->tm_hour, tptr->tm_min);
  write(log_fd,tmp,strlen(tmp));
  strcpy(tmp,command_str);
  write(log_fd,tmp,strlen(tmp));
  write(log_fd,"\n",1);
  close(log_fd);
}

void main(int argc, char **argv)
{
  char ls_resptext[20];
  char F_Conn_Str[40];
  char S_Conn_Str[40];
  char SqlFileName[40],msg[40];
  char Exec_Command[500];

  if (argc != 2) {
     printf("Usage: run_sql <sql script> \n");
     printf("Example: run_sql sp_test.sql \n");
     exit(0);
  };
 
  strcpy(SqlFileName, argv[1]); 
  strcpy(F_Conn_Str, F_CONN_STR);  
  /* EXEC SQL WHENEVER SQLERROR DO sql_error("ORACLE error--\n"); */ 

  /* EXEC SQL CONNECT :F_Conn_Str; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 3;
  sqlstm.iters = (unsigned int  )10;
  sqlstm.offset = (unsigned int  )2;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlstm.sqhstv[0] = (unsigned char  *)F_Conn_Str;
  sqlstm.sqhstl[0] = (unsigned long )40;
  sqlstm.sqindv[0] = (         short *)0;
  sqlstm.sqharm[0] = (unsigned long )0;
  sqlstm.sqphsv = sqlstm.sqhstv;
  sqlstm.sqphsl = sqlstm.sqhstl;
  sqlstm.sqpind = sqlstm.sqindv;
  sqlstm.sqparm = sqlstm.sqharm;
  sqlstm.sqparc = sqlstm.sqharc;
  sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
  if (sqlca.sqlcode < 0) sql_error("ORACLE error--\n");
}



  /* get send connect string */

  /* EXEC SQL EXECUTE
    BEGIN
      bms.sp_get_bms_password(:ls_resptext); 
    END;
  END-EXEC; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 3;
  sqlstm.stmt = "begin bms . sp_get_bms_password ( :ls_resptext ) ; END ;";
  sqlstm.iters = (unsigned int  )1;
  sqlstm.offset = (unsigned int  )28;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlstm.sqhstv[0] = (unsigned char  *)ls_resptext;
  sqlstm.sqhstl[0] = (unsigned long )20;
  sqlstm.sqindv[0] = (         short *)0;
  sqlstm.sqharm[0] = (unsigned long )0;
  sqlstm.sqphsv = sqlstm.sqhstv;
  sqlstm.sqphsl = sqlstm.sqhstl;
  sqlstm.sqpind = sqlstm.sqindv;
  sqlstm.sqparm = sqlstm.sqharm;
  sqlstm.sqparc = sqlstm.sqharc;
  sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
  if (sqlca.sqlcode < 0) sql_error("ORACLE error--\n");
}


  
  strcpy(S_Conn_Str,S_CONN_USER);
  strcat(S_Conn_Str,ls_resptext);
  str_cut(S_Conn_Str,strlen(S_Conn_Str));

  /* second connect to oracle use bms */
  /* EXEC SQL WHENEVER SQLERROR DO sql_error("ORACLE error--\n"); */ 

  /* EXEC SQL CONNECT :S_Conn_Str; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 3;
  sqlstm.iters = (unsigned int  )10;
  sqlstm.offset = (unsigned int  )46;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlstm.sqhstv[0] = (unsigned char  *)S_Conn_Str;
  sqlstm.sqhstl[0] = (unsigned long )40;
  sqlstm.sqindv[0] = (         short *)0;
  sqlstm.sqharm[0] = (unsigned long )0;
  sqlstm.sqphsv = sqlstm.sqhstv;
  sqlstm.sqphsl = sqlstm.sqhstl;
  sqlstm.sqpind = sqlstm.sqindv;
  sqlstm.sqparm = sqlstm.sqharm;
  sqlstm.sqparc = sqlstm.sqharc;
  sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
  if (sqlca.sqlcode < 0) sql_error("ORACLE error--\n");
}


  
  strcpy(Exec_Command,"nohup sqlplus ");
  strcat(Exec_Command,S_Conn_Str);
  strcat(Exec_Command," @");
  strcat(Exec_Command, SqlFileName);
  strcat(Exec_Command, " 1>/dev/null 2>/dev/null &");

  write_log(Exec_Command);

  system(Exec_Command);
  /* EXEC SQL COMMIT WORK RELEASE; */ 

{
  struct sqlexd sqlstm;

  sqlstm.sqlvsn = 8;
  sqlstm.arrsiz = 3;
  sqlstm.iters = (unsigned int  )1;
  sqlstm.offset = (unsigned int  )72;
  sqlstm.cud = sqlcud0;
  sqlstm.sqlest = (unsigned char  *)&sqlca;
  sqlstm.sqlety = (unsigned short)0;
  sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
  if (sqlca.sqlcode < 0) sql_error("ORACLE error--\n");
}


  exit(0);
}

void sql_error(msg)
char *msg;
{
    char err_msg[128];
    int buf_len, msg_len;

    /* EXEC SQL WHENEVER SQLERROR CONTINUE; */ 


    printf("\n%s\n", msg);
    buf_len = sizeof (err_msg);
    sqlglm(err_msg, &buf_len, &msg_len);
    printf("%.*s\n", msg_len, err_msg);

    /* EXEC SQL ROLLBACK RELEASE; */ 

{
    struct sqlexd sqlstm;

    sqlstm.sqlvsn = 8;
    sqlstm.arrsiz = 3;
    sqlstm.iters = (unsigned int  )1;
    sqlstm.offset = (unsigned int  )86;
    sqlstm.cud = sqlcud0;
    sqlstm.sqlest = (unsigned char  *)&sqlca;
    sqlstm.sqlety = (unsigned short)0;
    sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}


    exit(1);
}

