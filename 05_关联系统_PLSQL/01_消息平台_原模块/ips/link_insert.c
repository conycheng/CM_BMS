/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */

/* link_insert.c
 CGI program, Make a form to do insert
 Modified History:

*/

#include <stdio.h>

#include "cgi.h"
#include "is.h"
#include "sec.h"

void NullForm()
{
//   html_begin("表格资料不全");
 printf("Content-type: text/html\n\n");
printf("
<html>

<head>
<title>表格资料不全</title>
<style type='text/css'>
small { font-family: 宋体,simsun; font-size: 9pt }
a{text-transform: none;text-decoration: none;}
a:hover {color:'#Effffff'}
</style>
<meta http-equiv='Content-Type' content='text/html; charset=gb2312'>
<meta name='GENERATOR' content='Microsoft FrontPage 3.0'>
</head>
");
}

int main()
{
   llist entries;
   char	*year,*month,*day;
   char *stnid,*pageno, *code;

   read_cgi_input(&entries);
   if ( !strcmp( cgi_val(entries,"stnid"),"" ) || 
	!strcmp( cgi_val(entries,"pageno"),"" ) || 
        !strcmp( cgi_val(entries,"code"),"" ) ||
	!strcmp( cgi_val(entries,"year"),"" ) || 
	!strcmp( cgi_val(entries,"month"),"" ) || 
	!strcmp( cgi_val(entries,"day"),"" )  ) {
      NullForm();	 
        exit(0);
        }
   stnid=cgi_val(entries,"stnid");
   pageno=cgi_val(entries,"pageno");
   code=cgi_val(entries,"code");
   year=cgi_val(entries,"year");
   month=cgi_val(entries,"month");
   day=cgi_val(entries,"day");

   html_header();
   printf("<HEAD><TITLE>润迅网络秘书</TITLE></HEAD>");
print_title();
      printf("<table border='0' width='516' height='292'><tr>
	   <td width='500' height='228' valign='top'>
	   <hr width='500' size='3'
	   color='#4A6A99' align='left'>");
   printf("
<table border='0' width='503'><tr>
<td width='311'><strong><font size='3'>&nbsp; 约会安排</font></strong><form
        method='POST' action='http://%s%s/is_insert'>",HTTP_SERVER,CGI_PATH);

         printf("<input type='hidden' name='stnid' value='%s'>\n",stnid);
 	 printf("<input type='hidden' name='pageno' value='%s'>\n",pageno);
	 printf("<input type='hidden' name='code' value='%s'>\n",code);

   printf("<p>&nbsp; 日期：<input type='text'
          name='date' size='9' value='%s-%s-%s'><br>
          &nbsp; 时间：<input type='text' name='time' size='9' value='hh:mm'> <br>
          &nbsp; 内容：<input type='text' name='content' size=28><br>
	  <input type=hidden name='code' value='%s'>
          <p>&nbsp; <input type='submit' value='保存到数据库' name='B1'><input type='reset'
          value='清除' name='B2'></p>
        </form>
        </td>
        <td width='184'>
        </td>
      </tr>
    </table>
    </td>
  </tr>
  <tr>
    <td width='500' height='18' valign='top'><a href='%s'>返回</a></td>
  </tr>
</table>",year,month,day,pageno,BACK);

//  html_end();
print_foot();

}
