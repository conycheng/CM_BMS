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

/* Object support */
struct sqltvn
{
  unsigned char *tvnvsn; 
  unsigned short tvnvsnl; 
  unsigned char *tvnnm;
  unsigned short tvnnml; 
  unsigned char *tvnsnm;
  unsigned short tvnsnml;
};
typedef struct sqltvn sqltvn;

struct sqladts
{
  unsigned int adtvsn; 
  unsigned short adtmode; 
  unsigned short adtnum;  
  sqltvn adttvn[1];       
};
typedef struct sqladts sqladts;

static struct sqladts sqladt = {
  1,1,0,
};

/* Binding to PL/SQL Records */
struct sqltdss
{
  unsigned int tdsvsn; 
  unsigned short tdsnum; 
  unsigned char *tdsval[1]; 
};
typedef struct sqltdss sqltdss;
static struct sqltdss sqltds =
{
  1,
  0,
};

/* File name & Package Name */
struct sqlcxp
{
  unsigned short fillen;
           char  filnam[14];
};
static const struct sqlcxp sqlfpn =
{
    13,
    "com_server.pc"
};


static unsigned int sqlctx = 603963;


static struct sqlexd {
   unsigned long  sqlvsn;
   unsigned int   arrsiz;
   unsigned int   iters;
   unsigned int   offset;
   unsigned short selerr;
   unsigned short sqlety;
   unsigned int   occurs;
      const short *cud;
   unsigned char  *sqlest;
      const char  *stmt;
   sqladts *sqladtp;
   sqltdss *sqltdsp;
   unsigned char  **sqphsv;
   unsigned long  *sqphsl;
            int   *sqphss;
            short **sqpind;
            int   *sqpins;
   unsigned long  *sqparm;
   unsigned long  **sqparc;
   unsigned short  *sqpadto;
   unsigned short  *sqptdso;
   unsigned char  *sqhstv[8];
   unsigned long  sqhstl[8];
            int   sqhsts[8];
            short *sqindv[8];
            int   sqinds[8];
   unsigned long  sqharm[8];
   unsigned long  *sqharc[8];
   unsigned short  sqadto[8];
   unsigned short  sqtdso[8];
} sqlstm = {10,8};

/* SQLLIB Prototypes */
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
{10,4130,0,0,0,
5,0,0,1,0,0,27,35,0,0,4,4,0,1,0,1,9,0,0,1,9,0,0,1,9,0,0,1,10,0,0,
36,0,0,2,109,0,6,778,0,0,8,8,0,1,0,1,97,0,0,1,97,0,0,1,97,0,0,1,97,0,0,1,97,0,
0,1,97,0,0,1,97,0,0,1,97,0,0,
83,0,0,3,0,0,32,789,0,0,0,0,0,1,0,
};


#include "msocket.h"
#include "tty.h"
#include <sqlca.h>
#include <sqlda.h>
#include <sqlcpr.h>
#define MAXLENGTH 1024
#define STARTLOG "start_log"
#define MSGLOG   "message_log"
#define ININAME "serial.ini"
/* EXEC SQL BEGIN DECLARE SECTION; */ 

/* VARCHAR username[20]; */ 
struct { unsigned short len; unsigned char arr[20]; } username;

/* VARCHAR password[20]; */ 
struct { unsigned short len; unsigned char arr[20]; } password;

/* VARCHAR servers[20]; */ 
struct { unsigned short len; unsigned char arr[20]; } servers;

/* EXEC SQL END DECLARE SECTION; */ 

/* EXEC SQL INCLUDE SQLCA;
 */ 
/*
 * $Header: sqlca.h,v 1.3 1994/12/12 19:27:27 jbasu Exp $ sqlca.h 
 */

/* Copyright (c) 1985,1986, 1998 by Oracle Corporation. */
 
/*
NAME
  SQLCA : SQL Communications Area.
FUNCTION
  Contains no code. Oracle fills in the SQLCA with status info
  during the execution of a SQL stmt.
NOTES
  **************************************************************
  ***                                                        ***
  *** This file is SOSD.  Porters must change the data types ***
  *** appropriately on their platform.  See notes/pcport.doc ***
  *** for more information.                                  ***
  ***                                                        ***
  **************************************************************

  If the symbol SQLCA_STORAGE_CLASS is defined, then the SQLCA
  will be defined to have this storage class. For example:
 
    #define SQLCA_STORAGE_CLASS extern
 
  will define the SQLCA as an extern.
 
  If the symbol SQLCA_INIT is defined, then the SQLCA will be
  statically initialized. Although this is not necessary in order
  to use the SQLCA, it is a good pgming practice not to have
  unitialized variables. However, some C compilers/OS's don't
  allow automatic variables to be init'd in this manner. Therefore,
  if you are INCLUDE'ing the SQLCA in a place where it would be
  an automatic AND your C compiler/OS doesn't allow this style
  of initialization, then SQLCA_INIT should be left undefined --
  all others can define SQLCA_INIT if they wish.

  If the symbol SQLCA_NONE is defined, then the SQLCA variable will
  not be defined at all.  The symbol SQLCA_NONE should not be defined
  in source modules that have embedded SQL.  However, source modules
  that have no embedded SQL, but need to manipulate a sqlca struct
  passed in as a parameter, can set the SQLCA_NONE symbol to avoid
  creation of an extraneous sqlca variable.
 
MODIFIED
    lvbcheng   07/31/98 -  long to int
    jbasu      12/12/94 -  Bug 217878: note this is an SOSD file
    losborne   08/11/92 -  No sqlca var if SQLCA_NONE macro set 
  Clare      12/06/84 - Ch SQLCA to not be an extern.
  Clare      10/21/85 - Add initialization.
  Bradbury   01/05/86 - Only initialize when SQLCA_INIT set
  Clare      06/12/86 - Add SQLCA_STORAGE_CLASS option.
*/
 
#ifndef SQLCA
#define SQLCA 1
 
struct   sqlca
         {
         /* ub1 */ char    sqlcaid[8];
         /* b4  */ int     sqlabc;
         /* b4  */ int     sqlcode;
         struct
           {
           /* ub2 */ unsigned short sqlerrml;
           /* ub1 */ char           sqlerrmc[70];
           } sqlerrm;
         /* ub1 */ char    sqlerrp[8];
         /* b4  */ int     sqlerrd[6];
         /* ub1 */ char    sqlwarn[8];
         /* ub1 */ char    sqlext[8];
         };

#ifndef SQLCA_NONE 
#ifdef   SQLCA_STORAGE_CLASS
SQLCA_STORAGE_CLASS struct sqlca sqlca
#else
         struct sqlca sqlca
#endif
 
#ifdef  SQLCA_INIT
         = {
         {'S', 'Q', 'L', 'C', 'A', ' ', ' ', ' '},
         sizeof(struct sqlca),
         0,
         { 0, {0}},
         {'N', 'O', 'T', ' ', 'S', 'E', 'T', ' '},
         {0, 0, 0, 0, 0, 0},
         {0, 0, 0, 0, 0, 0, 0, 0},
         {0, 0, 0, 0, 0, 0, 0, 0}
         }
#endif
         ;
#endif
 
#endif
 
/* end SQLCA */

char * Get_Sql_Error_String()
{
        sqlca.sqlerrm.sqlerrmc[sqlca.sqlerrm.sqlerrml]=0;
        return (char *)sqlca.sqlerrm.sqlerrmc;
}

int Get_Sql_No()
{
        return (int)sqlca.sqlcode;
}

int Ora_Login(char *user,char *pass,char *source)
{
        strcpy(username.arr,user);
        strcpy(password.arr,pass);
        username.len=strlen(username.arr);
        password.len=strlen(password.arr);
        strcpy(servers.arr,source);
        servers.len=strlen(servers.arr);
        /* EXEC SQL CONNECT :username IDENTIFIED BY :password USING :servers; */ 

{
        struct sqlexd sqlstm;

        sqlstm.sqlvsn = 10;
        sqlstm.arrsiz = 4;
        sqlstm.sqladtp = &sqladt;
        sqlstm.sqltdsp = &sqltds;
        sqlstm.iters = (unsigned int  )10;
        sqlstm.offset = (unsigned int  )5;
        sqlstm.cud = sqlcud0;
        sqlstm.sqlest = (unsigned char  *)&sqlca;
        sqlstm.sqlety = (unsigned short)256;
        sqlstm.occurs = (unsigned int  )0;
        sqlstm.sqhstv[0] = (unsigned char  *)&username;
        sqlstm.sqhstl[0] = (unsigned long )22;
        sqlstm.sqhsts[0] = (         int  )22;
        sqlstm.sqindv[0] = (         short *)0;
        sqlstm.sqinds[0] = (         int  )0;
        sqlstm.sqharm[0] = (unsigned long )0;
        sqlstm.sqadto[0] = (unsigned short )0;
        sqlstm.sqtdso[0] = (unsigned short )0;
        sqlstm.sqhstv[1] = (unsigned char  *)&password;
        sqlstm.sqhstl[1] = (unsigned long )22;
        sqlstm.sqhsts[1] = (         int  )22;
        sqlstm.sqindv[1] = (         short *)0;
        sqlstm.sqinds[1] = (         int  )0;
        sqlstm.sqharm[1] = (unsigned long )0;
        sqlstm.sqadto[1] = (unsigned short )0;
        sqlstm.sqtdso[1] = (unsigned short )0;
        sqlstm.sqhstv[2] = (unsigned char  *)&servers;
        sqlstm.sqhstl[2] = (unsigned long )22;
        sqlstm.sqhsts[2] = (         int  )22;
        sqlstm.sqindv[2] = (         short *)0;
        sqlstm.sqinds[2] = (         int  )0;
        sqlstm.sqharm[2] = (unsigned long )0;
        sqlstm.sqadto[2] = (unsigned short )0;
        sqlstm.sqtdso[2] = (unsigned short )0;
        sqlstm.sqphsv = sqlstm.sqhstv;
        sqlstm.sqphsl = sqlstm.sqhstl;
        sqlstm.sqphss = sqlstm.sqhsts;
        sqlstm.sqpind = sqlstm.sqindv;
        sqlstm.sqpins = sqlstm.sqinds;
        sqlstm.sqparm = sqlstm.sqharm;
        sqlstm.sqparc = sqlstm.sqharc;
        sqlstm.sqpadto = sqlstm.sqadto;
        sqlstm.sqptdso = sqlstm.sqtdso;
        sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}


        return Get_Sql_No();
}

pthread_mutex_t prod_cons_mutex=PTHREAD_MUTEX_INITIALIZER;
pthread_cond_t prod_cons_cond=PTHREAD_COND_INITIALIZER;
pthread_mutex_t read_ini_mutex=PTHREAD_MUTEX_INITIALIZER;
pthread_mutex_t prod_cons_mutex_sp=PTHREAD_MUTEX_INITIALIZER;
pthread_cond_t prod_cons_cond_sp=PTHREAD_COND_INITIALIZER;
pthread_mutex_t read_ini_mutex_sp=PTHREAD_MUTEX_INITIALIZER;

struct timespec outtime={4,0};
#define LOCKPC pthread_mutex_lock(&prod_cons_mutex)
#define UNLOCKPC pthread_mutex_unlock(&prod_cons_mutex)
#define LOCKINI pthread_mutex_lock(&read_ini_mutex)
#define UNLOCKINI pthread_mutex_unlock(&read_ini_mutex)

#define SENDCOND pthread_cond_signal(&prod_cons_cond)
/*#define SENDCOND pthread_cond_broadcast(&prod_cons_cond)*/
#define WAITCOND pthread_cond_wait(&prod_cons_cond,&prod_cons_mutex)
#define WAITTIMECOND pthread_cond_timedwait(&prod_cons_cond,&prod_cons_mutex,\
		&outtime)
#define LOCKPCp(x) pthread_mutex_lock(x)
#define UNLOCKPCp(x) pthread_mutex_unlock(x)
#define SENDCONDp(x) pthread_cond_signal(x)
#define WAITCONDp(x,y) pthread_cond_wait(y,x)
#define OUTTIME 5 
#define MAXSIZES 200
extern pthread_mutex_t glo_mutex;
extern pthread_mutex_t glo_mutex_write_file;
extern pthread_mutex_t sock_mutex;
int comfd=-1,fd=-1;
char buf[MAXLENGTH+100]={0,};
char MSGlog[80]={0,};
char STARTlog[80]={0,};
char INIname[80]={0,};
char dbuser[20]={0,};
char dbpass[20]={0,};
char dbserver[20]={0,};
char save[4]={0,};
typedef struct socknode socknode;
typedef struct INI INI;
typedef struct DATA DATA;
typedef struct RING RING;
typedef struct enca enca;
typedef struct SERVER SERVER;
int euid=-1;
struct SERVER
{
	int sfd;
	char ip[20];
	unsigned short int port;
};
struct enca
{
	pthread_mutex_t *mutex;
	pthread_cond_t *cond;
};
socknode *fdarr=NULL;
RING Ring,ring;
SERVER server[MAXSIZES];
/*struct INI ini[MAXSIZES];*/
struct termios oldts;
struct socknode
{
	socknode *prev;
	socknode *next;
	int fd;
	char cricle[10];
	char ip[20];
	unsigned short int port;
};
struct DATA
{
	char status[3];
	char date[7];
	char in_time[7];
	char re_time[7];
	char st_time[7];
	char circle[7];
	char posPhone[15];
	char pasPhone[16];
};
struct INI
{
	char circle[7];
	char ip[20];
	short int port;
};
struct RING
{
	char *head;
	char *tail;
	char *begin;
	char *end;
	char buf[MAXLENGTH];
};
struct INI arr[200]={{0,0,0},};
int ReadCONF(char *filename)
{
	FILE *file;
	char tmp[101]={0,},name[20]={0,},str[80]={0,};
	file=fopen("./serial.conf","r");
	if (file==NULL){
		file=fopen(filename,"r");
		if (file==NULL){
			PRINT("Read serial.conf file failed");
			return (FAILURE);
		}
	}
	memset(INIname,0,sizeof(INIname));
	memset(MSGlog,0,sizeof(MSGlog));
	memset(STARTlog,0,sizeof(STARTlog));
	memset(dbuser,0,sizeof(dbuser));
	memset(dbpass,0,sizeof(dbpass));
	memset(dbserver,0,sizeof(dbserver));
	memset(save,0,sizeof(save));
	while(fgets(tmp,100,file)!=NULL){
		if (tmp[0]=='#' ||tmp[0]=='!')
			continue;
		sscanf(tmp,"%s %s",name,str);
		if (strcmp(name,"INIFILE")==0)
			strcpy(INIname,str);
		if (strcmp(name,"MSGLOG")==0)
			strcpy(MSGlog,str);
		if (strcmp(name,"STARTLOG")==0)
			strcpy(STARTlog,str);
		if (strcmp(name,"DBUSER")==0)
			strcpy(dbuser,str);
		if (strcmp(name,"DBPASS")==0)
			strcpy(dbpass,str);
		if (strcmp(name,"DBSERVER")==0)
			strcpy(dbserver,str);
		if (strcmp(name,"SAVEYESORNO")==0)
			strncpy(save,str,4);
		memset(tmp,0,101);
		memset(name,0,20);
		memset(str,0,80);
	}
	if (strlen(INIname)==0)
		strcpy(INIname,ININAME);
	if (strlen(MSGlog)==0)
		strcpy(MSGlog,MSGLOG);
	if (strlen(STARTlog)==0)
		strcpy(STARTlog,STARTLOG);
	if (strlen(dbserver)==0)
		strcpy(dbserver,"");
	if (strlen(save)==0 || strncmp(save,"1",1)!=0 )
		strcpy(save,"0");
	fclose(file);
	return (SUCCESS);
}
INI ReadINI(char *circle)
{
	FILE *file;
	INI opt;
	int count=0;
	char tmp[101];
	memset(tmp,0,101);
	memset(&opt,0,sizeof(INI));
	/*memset((char *)ini,0,sizeof(INI)*MAXSIZES);*/
	file=fopen("./serial.ini","r+");
	if (!file){
		Logfile("Read INI file faild",MSGlog);
		file=fopen(INIname,"r+");
		if (!file)
			return opt;
	}
	while(fgets(tmp,100,file)!=NULL){
		if (tmp[0]=='#')
			continue;
		if (tmp[0]=='!'){
			sscanf(tmp,"%s %s",MSGlog,STARTlog);
			continue;
		}		
		memset(&opt,0,sizeof(INI));
		sscanf(tmp,"%s %s %d",opt.circle,opt.ip,&opt.port);
		if (strcmp(circle,opt.circle)==0){
			fclose(file);
			return opt;
		}
		/*ini[count]=opt;
		//count++;*/
	}
	memset(&opt,0,sizeof(INI));
	fclose(file);
	return opt;
}
int GetINI()
{
	FILE *file;
	int count=0;
	char tmp[101],err[200]={0,};
	memset(tmp,0,101);
	/*memset((char *)ini,0,sizeof(INI)*MAXSIZES);*/
	file=fopen("./serial.ini","r");
	if (!file){
		file=fopen(INIname,"r");
		if (!file){
			sprintf(err,"Read ./serial.ini file failed and Read %s INI file failed",INIname);
			Logfile(err,MSGlog);
			return -1;
		}
		else{
			sprintf(err,"Read ./serial.ini file failed but Read %s INI file success",INIname);
			Logfile(err,MSGlog);
		}
	}
	LOCKINI;
	memset((char *)arr,0,sizeof(arr));
	while(fgets(tmp,100,file)!=NULL){
		if (tmp[0]=='#')
			continue;
		if (tmp[0]=='!'){
			sscanf(tmp,"%s %s",MSGlog,STARTlog);
			continue;
		}		
		sscanf(tmp,"%6s %19s %6d",arr[count].circle,arr[count].ip,&arr[count].port);
		if (strlen(arr[count].circle)==0||strlen(arr[count].ip)==0||arr[count].port<=0)
			memset((char *)&arr[count],0,sizeof(INI));
		else
			count++;
	}
	fclose(file);
	UNLOCKINI;
	return 1;
}
INI Lookup(char *circle)
{
	INI opt={0,0,0};
	int count=0;
	/*memset((char *)ini,0,sizeof(INI)*MAXSIZES);*/
	LOCKINI;
	for (;count<=200 && arr[count].port>0;count++){
		if (strcmp(circle,arr[count].circle)==0){
			UNLOCKINI;
			return arr[count];
		}
	}
	UNLOCKINI;
	return opt;
}
int LookUpCon(char *ip,unsigned short int port)
{
	socknode *tmp;
	int i=0;
	LOCKS;
	if (!fdarr){
		UNLOCKS;
		return -1;
	}
	memset((char *)server,0,sizeof(SERVER)*MAXSIZES);
	for (i=0,tmp=fdarr;i<MAXSIZES && tmp!=NULL;tmp=tmp->next,i++)
	{
		server[i].sfd=tmp->fd;
		server[i].port=tmp->port;
		strcpy(server[i].ip,tmp->ip);
	}
	for (tmp=fdarr;tmp!=NULL;tmp=tmp->next){
		if (strcmp(tmp->ip,ip)==0,tmp->port==port){
			UNLOCKS;
			return (tmp->fd);
		}
	}
	UNLOCKS;
	return -2;
}
int DeleteSocket(int sfd)
{
	int i=0;
	socknode *tmp,*pretmp;
	LOCKS;
	if (!fdarr){
		UNLOCKS;
		return (FAILURE);
	}
	for (pretmp=tmp=fdarr;tmp!=NULL;tmp=tmp->next,i=1){
	/*	if (tmp==fdarr && tmp->next==NULL)
		{
			if (tmp->fd==sfd){
				free((void *)tmp);
				fdarr=NULL;
			}
			else{
				UNLOCKS;
				return (SUCCESS);
			}
		}
		if (sfd!=tmp->fd && tmp->next!=NULL){
			tmp=tmp->next;
			if (i!=0)
				pretmp=pretmp->next;
		}*/
		if (sfd==tmp->fd){
		/*	pretmp->next=tmp->next;*/
			Shutdown(tmp->fd,2);
			Close(tmp->fd);
			tmp->fd=-1;
		/*	free((void *)tmp);*/
			UNLOCKS;
			return (SUCCESS);
		}
	}
	UNLOCKS;
	return (FAILURE);
}
			
void AddArray(socknode *newfd)
{
	socknode *tmp;
	LOCKS;
	if (fdarr==NULL){
		fdarr=newfd;
		UNLOCKS;
		return ;
	}
	for (tmp=fdarr;tmp->next!=NULL;tmp=tmp->next)
		;
	tmp->next=newfd;
	UNLOCKS;
}
void DeleteArray()
{
	socknode *tmp;
	LOCKS;
	for (tmp=NULL;fdarr!=NULL;tmp=NULL){
		tmp=fdarr;
		fdarr=fdarr->next;
		Shutdown(tmp->fd,2);
		Close(tmp->fd);
		free((void *)tmp);
	}
	UNLOCKS;
}	
int WriteRing(RING *Ring,char *bufs,int len,pthread_mutex_t *x,pthread_cond_t *y)
{
	int length=-1,tmplen=-1,spacelen=-1,offset=0;
/*	length=strlen(bufs);
//	if (length<len)
//		return -1;*/
	if (len<=0)
		return -2;
loop:	
	LOCKPCp(x);
	if ((Ring->tail==Ring->end-1 && Ring->head==Ring->begin)||\
		(Ring->tail<Ring->head &&Ring->tail+1==Ring->head))
	{
		WAITCONDp(x,y);
		UNLOCKPCp(x);
		goto loop;
	}
	if (Ring->tail>=Ring->head){
		if ((spacelen=(Ring->head-Ring->begin+Ring->end-Ring->tail))>len){
			if ((tmplen=(Ring->end-Ring->tail))>len){
				strncpy(Ring->tail,bufs+offset,len);
				Ring->tail=Ring->tail+len;
			}
			else{
				strncpy(Ring->tail,bufs+offset,tmplen);
				Ring->tail=Ring->begin;
				strncpy(Ring->tail,bufs+tmplen+offset,len-tmplen);
				Ring->tail=Ring->tail+(len-tmplen);
			}
			SENDCONDp(y);	
		}	
		else {
			/*add by hj*/
			if (spacelen>1){
				if (Ring->head==Ring->begin){
					strncpy(Ring->tail,bufs+offset,spacelen-1);
					Ring->tail=Ring->end-1;
				}
				else{
					tmplen=Ring->end-Ring->tail;
					strncpy(Ring->tail,bufs+offset,tmplen);
					
					strncpy(Ring->begin,bufs+offset+tmplen,spacelen-1-tmplen);
					Ring->tail=Ring->head-1;
				}
				len=len-(spacelen-1);
				offset=offset+spacelen-1;
			}	
				SENDCONDp(y);				
	/*			sleep(2);*/
				WAITCONDp(x,y);
				UNLOCKPCp(x);
				goto loop;
/*			}
			WAITCONDp(x,y);
			UNLOCKPCp(x);
			goto loop;*/
		}
	}
	else{
		if ((spacelen=(Ring->head-Ring->tail))>len){
			strncpy(Ring->tail,bufs+offset,len);
			Ring->tail=Ring->tail+len;
			SENDCONDp(y);
		}
		else {
			if (spacelen>1)
			{
				strncpy(Ring->tail,bufs+offset,spacelen-1);
				Ring->tail=Ring->head-1;
				offset=offset+spacelen-1;
				len=len-(spacelen-1);
			}
				SENDCONDp(y);
/*				sleep(2);*/
				WAITCONDp(x,y);
				UNLOCKPCp(x);
				goto loop;
/*			}
//			WAITCOND;
//	i		UNLOCKPC;
//			goto loop;*/
		}
	}
	UNLOCKPCp(x);
	return len;
}
int ReadRing(RING *Ring,char *bufs,int length,void *arg,pthread_mutex_t *x,pthread_cond_t *y)
{
	unsigned int len=-1,tmplen=-1,factlen=-1;
	char tmpbuf[MAXLENGTH]={0,};
	if (length<0)
		return (FAILURE);
	if (length==0)
		return 0;
label:	
	LOCKPCp(x);
	
	if (Ring->tail==Ring->head){
		WAITCONDp(x,y);
		UNLOCKPCp(x);
		goto label;
	}
	else {
		if (Ring->tail<Ring->head){
			len=Ring->end-Ring->head;
			tmplen=Ring->tail-Ring->begin;
			if (length<=len+tmplen){
				if (len>=length){
					strncpy(bufs,Ring->head,length);
					if (len==length)
						Ring->head=Ring->begin;
					else Ring->head=Ring->head+length;
				}
				else{
					strncpy(bufs,Ring->head,len);
					strncpy(bufs+len,Ring->begin,length-len);
					Ring->head=Ring->begin+length-len;
				}
				factlen=length;
			}
			else{
				factlen=len+tmplen;
				strncpy(bufs,Ring->head,len);
				if (tmplen>0)
					strncpy(bufs+len,Ring->begin,tmplen);
				Ring->head=Ring->tail;
			}
		}
		else{
			len=Ring->tail-Ring->head;
			if (len>=length){
				factlen=length;
				strncpy(bufs,Ring->head,length);
				Ring->head=Ring->head+length;
			}
			else{
				factlen=len;
				strncpy(bufs,Ring->head,len);
				Ring->head=Ring->tail;
			}
		}
	}
	SENDCONDp(y);
	UNLOCKPCp(x);
	bufs[factlen]=0;
	return factlen;	
}
void sig_term(int sig)
{
	SetAttr(fd,&oldts);
	UNLOCKS;
	DeleteArray();
	Shutdown(fd,2);
	Close(fd);
	PRINT("Exit success....");
	Logfile("Exit success....",STARTlog);
	if (euid>=0);
		seteuid(euid);
	exit(0);
}	
void sig_pipe(int sig)
{
	Logfile("Receive SIGPIPE signal",MSGlog);
}
void sig_hup(int sig)
{
/*	ReadINI(NULL);*/
	Logfile("Recv HUP",MSGlog);
}
void sig_reload(int sig)
{
/*	ReadINI(NULL);*/
	Logfile("Recv HUP",MSGlog);
        if (ReadCONF("/etc/serial.conf")>=0)
		Logfile("re-read serial.conf success",MSGlog);
	else
		Logfile("re-read serial.conf failed",MSGlog);	
	if (GetINI()>0){
		Logfile("re-read INI success",MSGlog);
	}
	else
		Logfile("re-read INI failed",MSGlog);
}
int XX=-1;
void sig_alarm(int sig)
{
	Logfile("Receive ALARM signal",MSGlog);
	if (XX>0)
		Close(XX);
	XX=-1;
}	
void help(char *name)
{
	printf("Usage :%s [tty] [daemon]",name);
	printf("tty   :tty is ttyS[0-4]");
	printf("daemon:put the program in the background,fg foreground");
	return ;
}
int CreateSocket(char *ip,unsigned short int port)
{
	int sfd=-1;
	XX=sfd=Create(AF_INET,SOCK_STREAM,0);
        if (sfd<0){
		/*Logfile(GetErrorString(),MSGLOG);*/
		return (FAILURE);							}
	alarm(1);
        if (Connect(sfd,ip,port,AF_INET)!=0){
                /*Logfile(GetErrorString(),MSGLOG);*/
                Close(sfd);
		XX=-1;
		alarm(0);
                return (FAILURE);
        }
	XX=-1;
	alarm(0);
	return sfd;
}
int SendData(char *,char *,unsigned short int);
void *routine(void *arg)
{
	int len=-1,stringlen=-1,length=0,i,ii=0,iii=0,count=0;
	char test[20]={0,},buffer[MAXLENGTH*2]={0,},bufdata[sizeof(DATA)*2+1],tmpbuf[MAXLENGTH+1]={0,},errstr[200]={0,},
		status[3],dates[7],in_time[7],re_time[7],st_time[7],circle[7],posPhone[15],pasPhone[16];
	DATA data;
	INI  option;
/*	signal(SIGHUP,sig_reload);*/
	memset(bufdata,0,sizeof(DATA)*2+1);
	while(1){
		memset(buffer,0,MAXLENGTH*2);
		stringlen=strlen(bufdata);
		len=ReadRing(&Ring,buffer+stringlen,MAXLENGTH,arg,&prod_cons_mutex,&prod_cons_cond);
		 if (strncmp(save,"1",1)==0)
			WriteRing(&ring,buffer,strlen(buffer),&prod_cons_mutex_sp,&prod_cons_cond_sp);
		/*sprintf(test,"%d",len);
		Logfile(test,MSGlog);
		Logfile(buffer,MSGlog);*/
		if (len<=0)
			continue;
		if (stringlen>0){
			strncpy(buffer,bufdata,stringlen);
			memset(bufdata,0,sizeof(DATA)*2+1);
		}
		for (i=length=0;i<len+stringlen;i++){
			if (buffer[i]=='\n'){

				memset(tmpbuf,0,MAXLENGTH+1);
				if (i-length+1==sizeof(DATA)){
					memset(&data,0,sizeof(DATA));
					strncpy((char *)&data,buffer+length,sizeof(DATA));
					data.circle[sizeof(data.circle)-1]=0;
					data.pasPhone[sizeof(data.pasPhone)-1]=0;
					for (iii=sizeof(data.pasPhone)-3;iii>=0;iii--){
						if((data.pasPhone[iii]!='-') && (data.posPhone[iii]!='-'))
							break;
						if (data.pasPhone[iii]=='-')
							data.pasPhone[iii]=0;
						if(data.posPhone[iii]=='-')
							data.posPhone[iii]=0;
					}
					if (/*data.pasPhone[0]!='1' ||data.pasPhone[1]!='3' ||strlen(data.pasPhone)!=11*/data.pasPhone[0]=='-' || strlen(data.pasPhone)==0) 
					{

					/*	option=ReadINI(data.circle);*/
						option=Lookup(data.circle);
LOOP:
						if (strlen(option.ip)>0)
							SendData(data.posPhone,option.ip,option.port);			
						else
							Logfile("Not find this circle",MSGlog);	
LOOP1:
;					}
					else{
						sprintf(tmpbuf,"Omit %d byte(s)--",sizeof(DATA));
						ii=strlen(tmpbuf);
						strncpy(tmpbuf+ii,buffer+length,sizeof(DATA));
						Logfile(tmpbuf,MSGlog);
					}
					memset(errstr,0,sizeof(errstr));
					memset(status,0,sizeof(status));
					memset(dates,0,sizeof(dates));
					memset(in_time,0,sizeof(in_time));
					memset(re_time,0,sizeof(re_time));
					memset(st_time,0,sizeof(st_time));
					memset(circle,0,sizeof(circle));
					memset(posPhone,0,sizeof(posPhone));
					memset(pasPhone,0,sizeof(pasPhone));
					strncpy(status,data.status,sizeof(status)-1);
					strncpy(dates,data.date,sizeof(dates)-1);
					strncpy(in_time,data.in_time,sizeof(in_time)-1);
					strncpy(re_time,data.re_time,sizeof(re_time)-1);
					strncpy(st_time,data.st_time,sizeof(st_time)-1);
					strncpy(circle,data.circle,sizeof(circle)-1);
					strncpy(posPhone,data.posPhone,sizeof(posPhone)-1);
					strncpy(pasPhone,data.pasPhone,sizeof(pasPhone)-1);
/*				  	EXEC SQL EXECUTE
						BEGIN
						SP_1258(:status,:dates,:in_time,:re_time,:st_time,:circle,:posPhone,:pasPhone);
						END;
					END-EXEC;
					if (sqlca.sqlcode!=0){
						sprintf(errstr,"%s",Get_Sql_Error_String());
						Logfile(errstr,MSGlog);
						if (sqlca.sqlcode==-1)
							continue;
						if (sqlca.sqlcode==-3113 ||sqlca.sqlcode==-1041){
							EXEC SQL ROLLBACK WORK RELEASE;
							Ora_Login(dbuser,dbpass,dbserver);
							if (sqlca.sqlcode<0){
								Logfile("Reconnect failed!!",MSGlog);
							}
							else Logfile("Reconnect success!!",MSGlog);
						}	
					}
					else
						Logfile("Insert into Success!!",MSGlog);*/
			/*		if (length>0){
						sprintf(tmpbuf,"Invalidate data and throw it.%d byte(s) size--");
						ii=strlen(tmpbuf);
						strncpy(tmpbuf+ii,buffer,length);
						Logfile(tmpbuf,MSGlog);
					}
					strcpy(bufdata,buffer+i+1);
					break;*/
				}
				else{
					/*length=i+1;
					  if (length==len+stringlen){*/
						sprintf(tmpbuf,"Invalidate data and throw it.%d bytes(s) size--",i-length+1);	

						ii=strlen(tmpbuf);
						strncpy(tmpbuf+ii,buffer+length,i-length+1);

						Logfile(tmpbuf,MSGlog);
					/*}*/
				}

				length=i+1;
			}

		}
		if (i-length>=sizeof(DATA)){
					/*if (i-length+1>=sizeof(DATA)){*/
			sprintf(tmpbuf,"Invalidate data and throw it:%d byte(s)--%s",i-length+1,buffer+length);
			Logfile(tmpbuf,MSGlog);
		}

		else if (i-length>0){
			strcpy(bufdata,buffer+length);
		}
	}
}

void *sproutine(void *arg)
{
	int len=-1,stringlen=-1,length=0,i,ii=0,iii=0,count=0;
	char test[20]={0,},buffer[MAXLENGTH*2]={0,},bufdata[sizeof(DATA)*2+1],tmpbuf[MAXLENGTH+1]={0,},errstr[200]={0,},
		status[3],dates[7],in_time[7],re_time[7],st_time[7],circle[7],posPhone[15],pasPhone[16];
	DATA data;
	INI  option;

	memset(bufdata,0,sizeof(DATA)*2+1);
	while(1){
		memset(buffer,0,MAXLENGTH*2);
		stringlen=strlen(bufdata);
		len=ReadRing(&ring,buffer+stringlen,MAXLENGTH,arg,&prod_cons_mutex_sp,&prod_cons_cond_sp);
		/*sprintf(test,"%d",len);
		Logfile(test,MSGlog);
		Logfile(buffer,MSGlog);*/
		if (len<=0)
			continue;
		if (stringlen>0){
			strncpy(buffer,bufdata,stringlen);
			memset(bufdata,0,sizeof(DATA)*2+1);
		}
		for (i=length=0;i<len+stringlen;i++){
			if (buffer[i]=='\n'){

				memset(tmpbuf,0,MAXLENGTH+1);
				if (i-length+1==sizeof(DATA)){
					memset(&data,0,sizeof(DATA));
					strncpy((char *)&data,buffer+length,sizeof(DATA));
					data.circle[sizeof(data.circle)-1]=0;
					data.pasPhone[sizeof(data.pasPhone)-1]=0;
					for (iii=sizeof(data.pasPhone)-3;iii>=0;iii--){
						if((data.pasPhone[iii]!='-') && (data.posPhone[iii]!='-'))
							break;
						if (data.pasPhone[iii]=='-')
							data.pasPhone[iii]=0;
						if(data.posPhone[iii]=='-')
							data.posPhone[iii]=0;
					}
					memset(errstr,0,sizeof(errstr));
					memset(status,0,sizeof(status));
					memset(dates,0,sizeof(dates));
					memset(in_time,0,sizeof(in_time));
					memset(re_time,0,sizeof(re_time));
					memset(st_time,0,sizeof(st_time));
					memset(circle,0,sizeof(circle));
					memset(posPhone,0,sizeof(posPhone));
					memset(pasPhone,0,sizeof(pasPhone));
					strncpy(status,data.status,sizeof(status)-1);
					strncpy(dates,data.date,sizeof(dates)-1);
					strncpy(in_time,data.in_time,sizeof(in_time)-1);
					strncpy(re_time,data.re_time,sizeof(re_time)-1);
					strncpy(st_time,data.st_time,sizeof(st_time)-1);
					strncpy(circle,data.circle,sizeof(circle)-1);
					strncpy(posPhone,data.posPhone,sizeof(posPhone)-1);
					strncpy(pasPhone,data.pasPhone,sizeof(pasPhone)-1);
				  	/* EXEC SQL EXECUTE
						BEGIN
						SP_1258(:status,:dates,:in_time,:re_time,:st_time,:circle,:posPhone,:pasPhone);
						END;
					END-EXEC; */ 

{
       struct sqlexd sqlstm;

       sqlstm.sqlvsn = 10;
       sqlstm.arrsiz = 8;
       sqlstm.sqladtp = &sqladt;
       sqlstm.sqltdsp = &sqltds;
       sqlstm.stmt = "begin SP_1258 ( :status , :dates , :in_time , :re_tim\
e , :st_time , :circle , :posPhone , :pasPhone ) ; END ;";
       sqlstm.iters = (unsigned int  )1;
       sqlstm.offset = (unsigned int  )36;
       sqlstm.cud = sqlcud0;
       sqlstm.sqlest = (unsigned char  *)&sqlca;
       sqlstm.sqlety = (unsigned short)256;
       sqlstm.occurs = (unsigned int  )0;
       sqlstm.sqhstv[0] = (unsigned char  *)status;
       sqlstm.sqhstl[0] = (unsigned long )3;
       sqlstm.sqhsts[0] = (         int  )0;
       sqlstm.sqindv[0] = (         short *)0;
       sqlstm.sqinds[0] = (         int  )0;
       sqlstm.sqharm[0] = (unsigned long )0;
       sqlstm.sqadto[0] = (unsigned short )0;
       sqlstm.sqtdso[0] = (unsigned short )0;
       sqlstm.sqhstv[1] = (unsigned char  *)dates;
       sqlstm.sqhstl[1] = (unsigned long )7;
       sqlstm.sqhsts[1] = (         int  )0;
       sqlstm.sqindv[1] = (         short *)0;
       sqlstm.sqinds[1] = (         int  )0;
       sqlstm.sqharm[1] = (unsigned long )0;
       sqlstm.sqadto[1] = (unsigned short )0;
       sqlstm.sqtdso[1] = (unsigned short )0;
       sqlstm.sqhstv[2] = (unsigned char  *)in_time;
       sqlstm.sqhstl[2] = (unsigned long )7;
       sqlstm.sqhsts[2] = (         int  )0;
       sqlstm.sqindv[2] = (         short *)0;
       sqlstm.sqinds[2] = (         int  )0;
       sqlstm.sqharm[2] = (unsigned long )0;
       sqlstm.sqadto[2] = (unsigned short )0;
       sqlstm.sqtdso[2] = (unsigned short )0;
       sqlstm.sqhstv[3] = (unsigned char  *)re_time;
       sqlstm.sqhstl[3] = (unsigned long )7;
       sqlstm.sqhsts[3] = (         int  )0;
       sqlstm.sqindv[3] = (         short *)0;
       sqlstm.sqinds[3] = (         int  )0;
       sqlstm.sqharm[3] = (unsigned long )0;
       sqlstm.sqadto[3] = (unsigned short )0;
       sqlstm.sqtdso[3] = (unsigned short )0;
       sqlstm.sqhstv[4] = (unsigned char  *)st_time;
       sqlstm.sqhstl[4] = (unsigned long )7;
       sqlstm.sqhsts[4] = (         int  )0;
       sqlstm.sqindv[4] = (         short *)0;
       sqlstm.sqinds[4] = (         int  )0;
       sqlstm.sqharm[4] = (unsigned long )0;
       sqlstm.sqadto[4] = (unsigned short )0;
       sqlstm.sqtdso[4] = (unsigned short )0;
       sqlstm.sqhstv[5] = (unsigned char  *)circle;
       sqlstm.sqhstl[5] = (unsigned long )7;
       sqlstm.sqhsts[5] = (         int  )0;
       sqlstm.sqindv[5] = (         short *)0;
       sqlstm.sqinds[5] = (         int  )0;
       sqlstm.sqharm[5] = (unsigned long )0;
       sqlstm.sqadto[5] = (unsigned short )0;
       sqlstm.sqtdso[5] = (unsigned short )0;
       sqlstm.sqhstv[6] = (unsigned char  *)posPhone;
       sqlstm.sqhstl[6] = (unsigned long )15;
       sqlstm.sqhsts[6] = (         int  )0;
       sqlstm.sqindv[6] = (         short *)0;
       sqlstm.sqinds[6] = (         int  )0;
       sqlstm.sqharm[6] = (unsigned long )0;
       sqlstm.sqadto[6] = (unsigned short )0;
       sqlstm.sqtdso[6] = (unsigned short )0;
       sqlstm.sqhstv[7] = (unsigned char  *)pasPhone;
       sqlstm.sqhstl[7] = (unsigned long )16;
       sqlstm.sqhsts[7] = (         int  )0;
       sqlstm.sqindv[7] = (         short *)0;
       sqlstm.sqinds[7] = (         int  )0;
       sqlstm.sqharm[7] = (unsigned long )0;
       sqlstm.sqadto[7] = (unsigned short )0;
       sqlstm.sqtdso[7] = (unsigned short )0;
       sqlstm.sqphsv = sqlstm.sqhstv;
       sqlstm.sqphsl = sqlstm.sqhstl;
       sqlstm.sqphss = sqlstm.sqhsts;
       sqlstm.sqpind = sqlstm.sqindv;
       sqlstm.sqpins = sqlstm.sqinds;
       sqlstm.sqparm = sqlstm.sqharm;
       sqlstm.sqparc = sqlstm.sqharc;
       sqlstm.sqpadto = sqlstm.sqadto;
       sqlstm.sqptdso = sqlstm.sqtdso;
       sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}


					if (sqlca.sqlcode!=0){
						sprintf(errstr,"%s",Get_Sql_Error_String());
						Logfile(errstr,MSGlog);
						if (sqlca.sqlcode==-1)
							continue;
						if (sqlca.sqlcode==-3113 ||sqlca.sqlcode==-1041){
							/* EXEC SQL ROLLBACK WORK RELEASE; */ 

{
       struct sqlexd sqlstm;

       sqlstm.sqlvsn = 10;
       sqlstm.arrsiz = 8;
       sqlstm.sqladtp = &sqladt;
       sqlstm.sqltdsp = &sqltds;
       sqlstm.iters = (unsigned int  )1;
       sqlstm.offset = (unsigned int  )83;
       sqlstm.cud = sqlcud0;
       sqlstm.sqlest = (unsigned char  *)&sqlca;
       sqlstm.sqlety = (unsigned short)256;
       sqlstm.occurs = (unsigned int  )0;
       sqlcxt((void **)0, &sqlctx, &sqlstm, &sqlfpn);
}


							Ora_Login(dbuser,dbpass,dbserver);
							if (sqlca.sqlcode<0){
								Logfile("Reconnect failed!!",MSGlog);
							}
							else Logfile("Reconnect success!!",MSGlog);
						}	
					}
					else
						Logfile("Insert into Success!!",MSGlog);
				}
				else{
					sprintf(tmpbuf,"Invalidate data and throw it.%d bytes(s) size--",i-length+1);	
					ii=strlen(tmpbuf);
					strncpy(tmpbuf+ii,buffer+length,i-length+1);
					Logfile(tmpbuf,MSGlog);
				}
				length=i+1;
			}

		}
		if (i-length>=sizeof(DATA)){
			sprintf(tmpbuf,"Invalidate data and throw it:%d byte(s)--%s",i-length+1,buffer+length);
			Logfile(tmpbuf,MSGlog);
		}

		else if (i-length>0){
			strcpy(bufdata,buffer+length);
		}
	}
}
int SendData(char *data,char *ip,unsigned short int port)
{
	int sfd=-1,len=-1,i=0;
/*	static count=0;*/
	char tmpdata[MAXLENGTH],tmpbuf[MAXLENGTH]={0,};
	socknode *newSock=NULL;
/*	signal(SIGPIPE,sig_pipe);*/
/*	for (i=0;i<MAXSIZES && server[i].port>0 &&server[i].sfd>0;i++){
		if (strcmp(server[i].ip,ip)==0 &&server[i].port==port){
			if ((sfd=server[i].sfd)>0)
				goto Begin;
		}
	}
	count++;
	sprintf(tmpbuf,"LOOKUPCON %d",count);
	Logfile(tmpbuf,MSGLOG);
	sfd=LookUpCon(ip,port);*/
	if (sfd<0){
		sfd=CreateSocket(ip,port);
		if (sfd<0){
			sprintf(tmpbuf,"!!FAILURE:Connect %s(%d) failed",ip,port);
			Logfile(tmpbuf,MSGlog);
			return (FAILURE);
		}
/*		newSock=malloc(sizeof(socknode));
		if (!newSock){
			Logfile("Call Malloc function failed",MSGlog);
			Close(sfd);
			return (FAILURE);
		}*/
		SetOutTime(sfd,OUTTIME,0,SO_RCVTIMEO);
		SetOutTime(sfd,OUTTIME,0,SO_SNDTIMEO);
/*		memset(newSock,0,sizeof(socknode));
		//newSock->next=newSock->prev=NULL;
		newSock->fd=sfd;
		strcpy(newSock->ip,ip);
		newSock->port=port;
		AddArray(newSock);*/	
		/*begin connect*/
	}
Begin:
	len=Send(sfd,data,strlen(data),0);
	if (len<0){
		sprintf(tmpbuf,"!!FAILURE Send to Server:%s(%d)--%s",ip,port,GetErrorString());
		Logfile(tmpbuf,MSGlog);
/*		memset(&server,0,sizeof(SERVER)*MAXSIZES);
		//DeleteSocket(sfd);
		switch(errno){
			case EBADF:
			case ENOTSOCK:
			case EPIPE:
				memset(&server,0,sizeof(SERVER)*MAXSIZES);
				DeleteSocket(sfd);
				break;
			default:
		//		DeleteSocket(sfd);
				break;
		}*/
	}
	else{
		sprintf(tmpbuf,"!!SUCCESS Send %d bytes to Server:%s(%d)--%s",len,ip,port,data);
		Logfile(tmpbuf,MSGlog);
	/*	len=Recv(sfd,tmpdata,MAXLENGTH-1,0);
		if (len<=0){*/
/*//		memset(&server,0,sizeof(SERVER)*MAXSIZES);
			//DeleteSocket(sfd);
			if (len==0)
				goto DeleteLable;
			switch(errno){
				case EBADF:
				case ENOTSOCK:
				case EPIPE:
					memset(&server,0,sizeof(SERVER)*MAXSIZES);
DeleteLable:				DeleteSocket(sfd);
					break;
				default:
			//		DeleteSocket(sfd);
					break;
			}*/
			/*sprintf(tmpbuf,"!!FAILURE Receive from Server:%s(%d)--Receive data failed",ip,port);
			Logfile(tmpbuf,MSGlog);
		}
		else {
			tmpdata[len]=0;
			sprintf(tmpbuf,"!!SUCCESS Receive from Server:%s(%d)--%s",ip,port,tmpdata);
			Logfile(tmpbuf,MSGlog);
		}*/
	}
	Shutdown(sfd,2);
	Close(sfd);
}
int main(int argc,char *argv[])
{
	char com[10],bg[10],tmpbuf[MAXLENGTH+200]={0,};
	pthread_t thread,thread_sp;
	socknode *newfd;
/*	enca sem;*/
	struct termios ts;
	fd_set rset;
	int flag=0,count=0,i=0;
	DATA buffer;
	INI option;
/*	void (*sig)(int sigs);*/
	if (geteuid()!=0){
		printf("Must run com_server.sh as root before run it at first!!");
		return -4;
	}
	memset(&option,0,sizeof(INI));
	memset(com,0,10);
	memset(bg,0,10);
	memset(buf,0,MAXLENGTH+100);
	memset((char *)&buffer,0,sizeof(DATA));
	if (ReadCONF("/etc/serial.conf")==FAILURE){
		return -1;
	}
	if (GetINI()>0)
		Logfile("read INI success!!",MSGlog);
	else
		Logfile("read INI failed!!",MSGlog);
/*	sig=sig_hup;*/
	if (argc>3)
		help(argv[0]);
	if (argc==2 && *(argv[1])=='?')
		help(argv[0]);
	if (argc==3 && strcmp(argv[2],"fg")==0)
		;
	else	go_daemon(argv[0],sig_hup);
	signal(SIGTERM,sig_term);
	signal(SIGPIPE,sig_pipe);
	signal(SIGHUP,sig_reload);
	signal(SIGALRM,sig_alarm);
	PRINT("Beging Starting.....");
	Logfile("Beging starting....",STARTlog);
	if (argc==1)
		strcpy(com,"ttyS1");
	else
		strcpy(com,argv[1]);
	euid=geteuid();
	seteuid(0);
	fd=Open_tty(com);
	if (fd<0){
		PRINT(GetErrorString());
		PRINT("Start failed");
		Logfile("Start failed",STARTlog);
		seteuid(euid);
		return -1;
	}	
	GetAttr(fd,&ts);
	oldts=ts;
	ts.c_iflag|=(/**/IGNCR/**//*ICRNL*/|INPCK|IGNBRK|IGNPAR);
	ts.c_iflag&=~IMAXBEL;
#ifdef CRTSCTS
	ts.c_cflag|=(CREAD|CLOCAL|CRTSCTS);
#else
	ts.c_cflag|=(CREAD|CLOCAL);
#endif
/*	ts.c_cflag&=~OPOST;*/
	ts.c_lflag&=~ISIG;
	SetAttr(fd,&ts);
	PRINT("Start success");
	Logfile("Start success",STARTlog);
	Ring.head=Ring.tail=Ring.begin=&Ring.buf[0];
	Ring.end=&Ring.buf[0]+MAXLENGTH;
	ring.head=ring.tail=ring.begin=&ring.buf[0];
	ring.end=&ring.buf[0]+MAXLENGTH;

/*	sem.mutex=&prod_cons_mutex;
	sem.cond=&prod_cons_cond;*/
	memset((char *)server,0,sizeof(SERVER)*MAXSIZES);
/*	memset((char *)ini,0,sizeof(INI)*MAXSIZES);
	ReadINI(NULL);*/
	if (strncmp(save,"1",1)==0){
		Ora_Login(dbuser,dbpass,dbserver);
		if (Get_Sql_No()!=0){
			Logfile("Start failed:when connect __SET_AT_DEPLOY__;
			Logfile(Get_Sql_Error_String(),MSGlog);
/*		return -1;*/
		}
	}
	pthread_create(&thread,NULL,routine,(void *)&Ring);
	
	if (strncmp(save,"1",1)==0)
		pthread_create(&thread_sp,NULL,sproutine,(void *)&ring);
	while(1){
		FD_ZERO(&rset);
		FD_SET(fd,&rset);
		flag=Select(fd+1,&rset,NULL,NULL,-1);
		if (flag<0 &&errno==EINTR)
			continue;
		if (FD_ISSET(fd,&rset)){
			memset(buf,0,MAXLENGTH);
			
			count=Recv_tty(fd,buf,MAXLENGTH-1);
			if (count>0){
				sprintf(tmpbuf,"Receive data %d byte(s) from tty*:",count);
				strcat(tmpbuf,buf);
				if (tmpbuf[strlen(tmpbuf)-1]=='\n')
					tmpbuf[strlen(tmpbuf)-1]==0;
				Logfile(tmpbuf,MSGlog);
				/*if (buf[53]=='-')*/
				WriteRing(&Ring,buf,count,&prod_cons_mutex,&prod_cons_cond);
			/*	if (strncmp(save,"1",1)==0){
					WriteRing(&ring,buf,count,&prod_cons_mutex_sp,&prod_cons_cond_sp);
				}*/
			}
		}
	}		
	return 0;
}
