/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/* is_query.c
 CGI program, query IS message
  Modified History:
  George :99-05-05 add print title
  George :99-05-05 change login manner
  Made by kenny.Xu	98.9.3
*/
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>

#include "mysql.h"
#include "cgi.h"
#include "is.h"

#include "sec.h"

/*
#define MYSQL_USER      "ips"
#define MYSQL_PASSWD    "CM$release"
#define MYSQL_HOST      "192.168.101.26"
#define MYSQL_DB        "ips"
*/
int main()
{
        llist           entries;
        int             n;

        MYSQL           *myData;
        MYSQL_RES       *res;
        MYSQL_ROW       myrow;

        char    sqlquery[1024],buffer[1024];
	char	*stnid,*pageno,*code;
        char    *year,*month,*day;
	int	i,grids=0;
	
	struct md	cal;

   read_cgi_input(&entries);
   if ( !strcmp(cgi_val(entries,"stnid"),"") ||
        !strcmp(cgi_val(entries,"pageno"),"") ||
        !strcmp(cgi_val(entries,"code"),"") ||
        !strcmp(cgi_val(entries,"year"),"") /* ||
        !strcmp(cgi_val(entries,"month"),"") ||
        !strcmp(cgi_val(entries,"day"),"")*/  )  {  
        show_html_page("/nullform.htm");
        exit(0);
        }

   stnid=newstr(cgi_val(entries,"stnid"));
   pageno=newstr(cgi_val(entries,"pageno"));
   code=newstr(cgi_val(entries,"code"));
   year=newstr(cgi_val(entries,"year"));
   month=newstr(cgi_val(entries,"month"));
   day=newstr(cgi_val(entries,"day"));
   
   html_header();
/*   printf("<HEAD><TITLE>润迅网络秘书 new</TITLE><SCRIPT LANGUAGE='JavaScript' SRC='/scripts/is_jm.js'>
           </SCRIPT></HEAD>");
*/

 printf("<HEAD><TITLE>润迅网络秘书</TITLE><SCRIPT LANGUAGE='JavaScript' >");
 printf("<!--\n");
 printf("function jm(dir)
{
  if (dir=='f' && ++document.query.month.value > 12 )  {
        document.query.month.value=1;
        document.query.year.value++;
  }
  if ( dir=='b' && --document.query.month.value < 1 ) {
        document.query.month.value=12;
        document.query.year.value--;
  }
  document.query.B1.click();
}

function cal(day)
{
  document.query.day.value=day;
  if ( document.cal.R1[0].checked==true )
     location='link_insert?stnid='+document.query.stnid.value+'&pageno='+
           document.query.pageno.value+'&year='+document.query.year.value+
           '&code='+document.query.code.value+
           '&month='+document.query.month.value+'&day='+document.query.day.value;
  if ( document.cal.R1[1].checked==true )
     document.query.B1.click();
}
");
printf("\n");
printf("//-->");
printf("</script></head>");

print_title();

//   printf("<BODY bgcolor=#F0F8FF>");

// Connect mysql
   myData = mysql_real_connect(NULL, MYSQL_HOST, MYSQL_USER,
                                   MYSQL_PASSWD,MYSQL_PORT,NULL,0);

  if (myData < 0) {
      printf("Connect :Can't connect Oracke Database! ");
      html_end();
      exit(1);
   }

   if (mysql_select_db(myData, MYSQL_DB) < 0) {
      printf( "Can't select the  database !\n" ) ;
      mysql_close( myData ) ;
      html_end();
      exit(0);
   }

// Certify access code, a random string build by is_logind.
//by comment george 990419   
   certify(myData,stnid,pageno,code);

   printf("<H2>");
   if (now().tm_hour < 12)  printf("Good Morning!");
   else  printf("Good Afternoon!");
//   printf("%s</H2><BR>",stnid);

   printf("<table border='0' width='425'><tr>");
   printf("<td width='421' ><strong>%i年%i月%i日</strong></td>
           </tr></table>",fyear(year),fmonth(month),fday(day));

   printf("<table border='1' width='421' cellspacing='1' cellpadding='0'
           bgcolor='#FEEBEF'> <tr><td width='80' bgcolor='#C0C0C0'
           align='center'><font color='#000000'>提醒时间</font></td>
           <td width='347' bgcolor='#C0C0C0' align='center'>
           约会内容</td></tr>");

   sprintf(sqlquery,
      "select stnid ,date, time, content, message_id, called from message where stnid='%s' and pageno='%s' and date='%i-%i-%i' order by time",
      stnid,pageno,fyear(year),fmonth(month),fday(day));

   n = mysql_query(myData, sqlquery);
   if (n < 0) {
      printf("error in select query!");
      html_end();
      exit(0);
   }
   res=mysql_store_result( myData );
   while ( (myrow=mysql_fetch_row(res)) != NULL )  {
        myrow[2][5]='\0';
	printf("<tr><td align='center'><a href=http://%s%supdate_form?stnid=%s&pageno=%s&code=%s&message_id=%s&date=%s&time=%s&content=%s>%s</a></td><td>%s</td></tr>", 
		HTTP_SERVER,CGI_PATH,stnid,pageno,code,myrow[4],myrow[1],myrow[2],encode(buffer,myrow[3]),myrow[2],myrow[3]);
   }
   printf("</table>");

printf("<p><br><form method='POST' name='cal'>
	    <input type='radio' value='add' name=R1 checked>安排
	    <input type='radio' value='check' name=R1>查看</form>
    <table border='0' width='421' >
      <tr>
        <td width='419' align='center'><table border='0' width='418'>
          <tr> <font size='3'> 
            <td width='100%' bgcolor='#E2E2E2'><p align='right'><strong><font
            face='Times New Roman'>%s</font> %s月<font color='#0000FF'>
	    <a href='javascript:jm(\"b\")'>＜</a><a href='javascript:jm(\"f\")'>＞</a></font></strong></font></td>
          </tr></table>",e_month(fmonth(month)),c_number(fmonth(month)));

// Make a calendar
printf("
<table border='1' width='411' cellspacing='1' cellpadding='0'
        bgcolor='#ECFBEF'>
          <tr>
            <td width='58' bgcolor='#C0C0C0'><font color='#FF0000'>星期日</font></td>
            <td width='58' bgcolor='#C0C0C0'>星期一</td>
            <td width='59' bgcolor='#C0C0C0'>星期二</td>
            <td width='59' bgcolor='#C0C0C0'>星期三</td>
            <td width='59' bgcolor='#C0C0C0'>星期四</td>
            <td width='59' bgcolor='#C0C0C0'>星期五</td>
            <td width='59' bgcolor='#C0C0C0'><font color='#FF0000'>星期六</font></td>
          </tr><tr>");

// find out first_day's day_of_week and total days of queried month
  cal=query_md( fyear(year),fmonth(month) );

// print the previous grids before day 1.
  for ( i=0;i<cal.week;i++) printf("<td></td>");
  grids+=cal.week;
  for ( i=1;i<=cal.days;i++) {

	// make saturday and sunday fonts red.
	if ( (++grids%7==0) || (grids%7==1) )
	   printf("<td align='center'><a href='javascript:cal(%i)'><font color='#FF0000'>%i</font></a></td>",i,i);
	else
	   printf("<td align='center'><a href='javascript:cal(%i)'>%i</a></td>",i,i);

	// Sunday? So printf </tr> <tr> to make a new line in table.
	// But if it's the last day, there's some more things to do!
	if ( grids%7==0 ) printf( "</tr>%s",i==cal.days?"":"<tr>" );
      }

// print grids after last day, make it an entrity table.
  if ( grids%7 )  {
     for (i=0;i<7-grids%7;i++) printf("<td>  </td>");
     printf("</tr>");
  }
printf("</table></table>");


   printf("<form method='POST' name='query' action='http://%s%sis_query'><p>",
               HTTP_SERVER,CGI_PATH);

   hidden("stnid",stnid);
   hidden("pageno",pageno);
   hidden("code",code);
   printf("<input type='text' name='year' size='4' value='%i' maxlength='4'>年",fyear(year));
   printf("<input type='text' name='month' size='2' value='%i',maxlength='2'>月",fmonth(month));
   printf("<input type='text' name='day' size='2' value='%i' maxlength='2'>日",fday(day));
   printf("<input type='submit' value='查询' name='B1'></p></form>");
   printf("<a href='%s' target='_top'>退出</a><p>",QUIT_URL);

        mysql_close( myData );
   //     html_end();
   print_foot();
        exit(0);

}
