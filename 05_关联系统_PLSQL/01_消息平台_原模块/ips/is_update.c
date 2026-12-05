/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/* is_update.c
 CGI program, IS update message
 Modified History:
 George :99-05-05 add title
*/

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include "mysql.h"
#include "cgi.h"
#include "is.h"
#include "sec.h"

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
        char    *stnid,*pageno,*date,*time,*content,*message_id,*action;
	char	url[1024];
	int	year,month,day;
	char 	*code;
  html_header();
   printf("<HEAD><TITLE>润迅网络秘书-更改</TITLE></HEAD>");

  print_title();

   read_cgi_input(&entries);
   if ( !strcmp(cgi_val(entries,"stnid"),"") ||
	!strcmp(cgi_val(entries,"pageno"),"") ||
        !strcmp(cgi_val(entries,"code"),"") ||
	!strcmp(cgi_val(entries,"message_id"),"") ||
        !strcmp(cgi_val(entries,"date"),"")   ||
        !strcmp(cgi_val(entries,"action"),"")   ||
	!strcmp(cgi_val(entries,"time"),"")   ||
	!strcmp(cgi_val(entries,"content"),""))  {
        NullForm();
	//show_html_page("/nullform.htm");
        exit(0);
        }

   stnid=newstr(cgi_val(entries,"stnid"));
   pageno=newstr(cgi_val(entries,"pageno"));
   code=newstr(cgi_val(entries,"code"));
   date=newstr(cgi_val(entries,"date"));
   time=newstr(cgi_val(entries,"time"));
   action=newstr(cgi_val(entries,"action"));
   content=newstr(cgi_val(entries,"content"));
   message_id=newstr(cgi_val(entries,"message_id"));

//   printf("<META HTTP-EQUIV=Refresh CONTENT=3;URL='%s'></HEAD>", BACK);

   // legitimacy check for numeric pager.
//by george comment:99-04-19   if ( strcmp(action,"删除") && code[0]=='D' && !digit_msg(content) )    digit_alert();

   myData = mysql_real_connect(NULL, MYSQL_HOST, MYSQL_USER,
                                   MYSQL_PASSWD,MYSQL_PORT,NULL,0);

  if (myData < 0) {
      printf("Connect : Can't connect Oracle Database!");
      print_foot();
	//html_end();
      exit(1);
   }

   if (mysql_select_db(myData, MYSQL_DB) < 0) {
      printf( "Can't select the  database !\n" ) ;
      mysql_close( myData ) ;
      print_foot();
	//html_end();
      exit(0);
   }

// Certify access code
//by comment :99-04-19  
  certify(myData,stnid,pageno,code);

// check the action, according to pressed submit button.
   if ( !strcmp(action,"删除") ) 
      sprintf(sqlquery,
         "delete from message where message_id=%s",
         message_id);
   else
      sprintf(sqlquery,
         "update message set date='%s',time='%s',content='%s',called='N' 
	 where message_id=%s",date,time,content,message_id);

   n = mysql_query(myData, sqlquery);

// done? Then do a query to show the change.
   if (n < 0) 
      printf("<h2>%s失败！请与webmaster联系。</h2>",action);
   else {
      sscanf(date,"%d-%d-%d",&year,&month,&day);
      sprintf(url,"http://%s%sis_query?code=%s&stnid=%s&pageno=%s&year=%i&month=%i&day=%i",
                HTTP_SERVER,CGI_PATH,code,stnid,pageno,year,month,day);
      gotourl(url);
   }

   mysql_close( myData);
    print_foot();
	//html_end();
	exit(0);
}
