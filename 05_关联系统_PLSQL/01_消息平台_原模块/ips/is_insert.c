/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/* is_insert.c
  Modified by George:99-04-19
 CGI program, insert records to IS message table

*/

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include "mysql.h"
#include "cgi.h"
#include "is.h"


void NullForm()
{
//   html_begin("表格资料不全");
// printf("Content-type: text/html\n\n");
//print_title();
printf("没填完表格资料，请重输入!");
print_foot();
}

int main()
{
	 llist entries;
	 int	n;

        MYSQL           *myData;
        MYSQL_RES       *res;
        MYSQL_ROW       myrow;

        char    sqlquery[1024];
        char    *stnid,*pageno,*date,*time,*content, *code;
	char	url[1024];
	int	year,month,day;

   read_cgi_input(&entries);
   html_header();
   printf("<HEAD><TITLE>润迅网络秘书-增加</TITLE></HEAD>");
	print_title();
   if ( !strcmp(cgi_val(entries,"stnid"),"") ||
        !strcmp(cgi_val(entries,"pageno"),"")   ||
        !strcmp(cgi_val(entries,"code"),"")   ||
        !strcmp(cgi_val(entries,"date"),"")   ||
	!strcmp(cgi_val(entries,"time"),"")   ||
	!strcmp(cgi_val(entries,"content"),""))  {
 		NullForm();
	exit(0);
        }

   stnid=newstr(cgi_val(entries,"stnid"));
   pageno=newstr(cgi_val(entries,"pageno"));
   code=newstr(cgi_val(entries,"code"));
   date=newstr(cgi_val(entries,"date"));
   time=newstr(cgi_val(entries,"time"));
   content=newstr(cgi_val(entries,"content"));

	// legitimacy check for numeric pager.
// by george comment :990419	if ( code[0]=='D' && !digit_msg(content) )	 digit_alert();

// Connect mysql Server and select database
   myData = mysql_real_connect(NULL, MYSQL_HOST, MYSQL_USER,
                                   MYSQL_PASSWD,MYSQL_PORT,NULL,0);

  if (myData < 0) {
      printf("Connect : Oracle Database Error!");
      print_foot();
	//html_end();
      exit(1);
   }

   if (mysql_select_db(myData, MYSQL_DB) < 0) {
      printf( "Can't select the Oracle database !\n" ) ;
      mysql_close( myData ) ;
	 print_foot();
//html_end();
      exit(0);
   }

// Certify access code of the user
//by george 990419   
  certify(myData,stnid,pageno,code);

// Certify pass, doing insert....
// message_id is an auto increment field, 
// so we fill 0 and mysql will give a correct value.
   sprintf(sqlquery,
      "insert into message values ('%s','%s','%s','%s','%s',0,'N')",
      stnid,pageno,date,time,content);
   n = mysql_query(myData, sqlquery);
   if (n < 0) {
      printf("error in select query!");
      print_foot();
	 //html_end();
      exit(0);
   }
   
// insert finised, then we do a query according to the message,
// so the user can see the change.
   sscanf(date,"%d-%d-%d",&year,&month,&day);
   sprintf(url,"http://%s%sis_query?stnid=%s&pageno=%s&code=%s&year=%i&month=%i&day=%i",
		HTTP_SERVER,CGI_PATH,stnid,pageno,code,year,month,day);
   gotourl(url);
   print_foot();
// html_end();
	exit(0);
}
