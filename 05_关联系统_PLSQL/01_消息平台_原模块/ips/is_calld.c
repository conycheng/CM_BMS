/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
// is_calld.c
// Internet Secretary Call Daemond
// Made by kenny.Xu	98.9.3

#define MAX_MSG_LEN 220		//Max output message length

// If connect Mysql server error, I'll try reconnect every RETRY_DELAY seconds.
// And sleep SLEEP_SEC after doing calls.
// So the total seconds between twice (check & call) is SLEEP_SEC + RETRY_DELAY 
#define SLEEP_SEC   9		
#define RETRY_DELAY 1

// Underline define log_file,you'd make the directory first.
#define LOG_FILE "/home/ips/log/is_calld.log"

// Head message before Chinese or Digit pager.
// Does 1515 looks like IS on digit pager?
#define C_HEAD "Õ¯¬Á√ÿ È: "
#define D_HEAD "1515 "

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>
#include <signal.h>

#include "mysql.h"
#include "sock_tools.h"
#include "is.h"

// functions make inital of daemon and process SIGTERM
// copied from relay.c
void terminate();
void daemoninit();

int notconnect = 1;

// function send message to relay server, copied from webpaging.c
int send_gateway(char *outmsg);


int main()
{
   char outmsg[1024];
   int  i, result;
   struct tm curr;
   time_t mytime;

   char sqlquery[1024];
   int m, n;
 
   /* mysql */
   MYSQL        *myData;
   MYSQL_RES    *res,*cmmail_res;
   MYSQL_ROW    myrow,cmmail_row;

   // shield some signals
   signal(SIGINT,  SIG_IGN);
   signal(SIGHUP,  SIG_IGN);
   signal(SIGQUIT, SIG_IGN);
   signal(SIGPIPE, SIG_IGN);
   signal(SIGTTOU, SIG_IGN);
   signal(SIGTTIN, SIG_IGN);
   signal(SIGCHLD, SIG_IGN);
   signal(SIGTERM, terminate);

   // fork child process
   if (fork()) exit(0);
	daemoninit();

  // Loop and loop,never quit,until kill -9 !
  while (1)  {		
   // Take a rest at first,ok? 
   sleep(RETRY_DELAY);

   // Get current time
   curr=now();
   time(&mytime);

   // Connect mysql server and select database.
	if (notconnect) {
		printf("Connecting mysql server.....\n");
   		myData = mysql_real_connect(NULL, MYSQL_HOST, MYSQL_USER, 
                               MYSQL_PASSWD, MYSQL_PORT, NULL, 0);
		if ( myData == NULL ) {
		      printf("ERR: Can't not connect mysql server!\n");
		      write_log(LOG_FILE,"  ERR: Can't not connect mysql server!");
		      mysql_close(myData);
		      continue;
		}
		printf("Connected.\n");
		notconnect=0;
	}


   if (mysql_select_db(myData, MYSQL_DB) < 0) {
	  write_log(LOG_FILE,"Can't select Database");
	  mysql_close(myData);
	  notconnect=1;
      continue;
   }

   // fetch uncalled message in this minute.
   sprintf(sqlquery, 
      "select stnid,pageno,content,message_id from message where called='N' 
	and date='%i-%i-%i' and time>='%i:%i:0' and time<='%i:%i:59'", 
	curr.tm_year,curr.tm_mon+1,curr.tm_mday,curr.tm_hour,curr.tm_min - 1 ,
	curr.tm_hour,curr.tm_min);
//printf("%s\n",sqlquery);

   n = mysql_query(myData, sqlquery);

   if (n < 0) {
	write_log(LOG_FILE,"  error in query database" );
	mysql_close(myData);
	notconnect=1;
	continue;
   }


   res = mysql_store_result( myData ); 
//   if (mysql_num_rows(res) > 0 ) write_log(LOG_FILEctime(&mytime)) ;
   while ( (myrow=mysql_fetch_row(res)) != NULL )  {

   //     head_msg = ( strcmp(cmmail_row[2],"C" ) ? D_HEAD : C_HEAD);
	sprintf(outmsg, "sec %s %s Õ¯¬Á»’¿˙:%s",myrow[0],myrow[1],myrow[2] );

	if (strlen(outmsg) > MAX_MSG_LEN) 
	outmsg[MAX_MSG_LEN] = '\0';
  
  result = send_gateway(outmsg);
  if (result == 0) {

	// Update called flags,or else we'll make duplicate call.
	sprintf(sqlquery,"update message set called='Y' where message_id=%s",
		myrow[3]);
	if ( mysql_query(myData,sqlquery) < 0 )
		write_log(LOG_FILE,"  Update_error");
    }
   else {
	write_log(LOG_FILE," Send_ERR");
    }

  }

 //check session table ,if user login time >=15 min ,then delete the record.
   sprintf(sqlquery,
      "delete from session where time <= '%i-%i-%i %i:%i:00'",  
 curr.tm_year,curr.tm_mon+1,curr.tm_mday,curr.tm_hour,curr.tm_min - 15 );

//  printf("sqlquery:%s\n",sqlquery);
   if ( mysql_query(myData, sqlquery) < 0) {
	 write_log(LOG_FILE,"  error in query delete session table" );
   }
   else {
	write_log(LOG_FILE, sqlquery);
   }

  // free result is necessary, or it'll fill your whole memory at last.
  // but mysql_close do this work too?
  mysql_free_result(res);
  sleep(SLEEP_SEC);
}
  
  mysql_close(myData);
}


int send_gateway(char *outmsg)
{
  char bufferout[1024]="";
  char buffer[1024];
  int sock;

  memset(bufferout, 0, 1024);
  memset(buffer, 0, 1024);

  sprintf(bufferout, "%s\n", outmsg);

  sock = make_connection("9903", SOCK_STREAM, "relayserver");
  if (sock == -1) {
     printf("make_connection error!\n");
     return -1;
  }

  sock_puts(sock,bufferout);

  if (sock_gets(sock, buffer, sizeof(buffer)) == -1) {
     return -1;
  }
  close(sock);
  return atoi(buffer);
}


void terminate()
{
// exit immediatly while receive a termination signal.
// exit(0);
}

void daemoninit()
{
  int fd;

  if (setsid() == -1)
     exit(1);
  // for(fd=0;fd<NOFILE;fd++) close(fd);
  chdir("/");
  umask(0);
}


