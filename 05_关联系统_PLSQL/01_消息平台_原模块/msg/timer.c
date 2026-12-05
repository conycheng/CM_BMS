/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/*
 *  post_gmcc.pc
 *
 *  The program similar as cront daemon. read timer.ini  format as follow:
 *  *  hh:min commands    -- every day  
 *  W? hh:min commands    -- every week ? day  
 *  M? hh:min commands    -- every month ?? day  
 *  #  hh:min commands    -- skip this line.  
 *  
 */       
typedef struct
 { char s_day[3];
   int  time[6];
   char command[70];
 } ACTION;    
#include <stdio.h> 
#include <stdio.h>
#include <fcntl.h>
#include <termio.h>
#include <termios.h>
#include <time.h>
#include <signal.h>

static ACTION act_slot[50];
static int act_time, cur_time, pre_time,Cur_Act,Tot_Act,log_fd;
void init_timer(), proc_act();
static char tmp[80];

main(int argc, char **argu) 
{ signal(SIGINT,  SIG_IGN);                     
  if ((log_fd = open("timer.log", O_RDWR | O_CREAT, 0666))<0)
   { printf("open Error Log File!\n");
     exit(1);
   }
  if (argc > 1)
   { printf("Usage: nohup timer 1>/dev/null 2>/dev/null &\n");
     if (argu[1][0]=='?')
      { printf("Read timer.ini File, Format is below:\n");
        printf("*  hh:min commands    -- every day \n");
        printf("W? hh:min commands    -- every week ? day\n");  
        printf("M? hh:min commands    -- every month ?? day \n"); 
        printf("#  hh:min commands    -- skip this line.\n");
      }  
     exit(1);
   }
  lseek(log_fd, 0L, SEEK_END);
  init_timer();
  while (1)
   { proc_act();  
     if (pre_time > cur_time)   /****   Next Day ******/
        { printf("Next Day\n");
          init_timer();  
        }
     sleep(60);
   } 
} 

void init_timer()  
{  FILE *ftr;
   time_t clock;
   struct tm *tptr;
   int hh,mm;

   Tot_Act = Cur_Act = 0;
   time(&clock);
   tptr = localtime(&clock);
   cur_time = 60*tptr->tm_hour + tptr->tm_min;
   pre_time = cur_time;
 
   if ((ftr = fopen("timer.ini", "r")) == NULL)
      printf("EMPTY ACTION FILE !\n");
   else
    { sprintf(tmp, "%02d-%02d %02d:%02d Begin Init Timer\n",tptr->tm_mon+1, tptr->tm_mday, tptr->tm_hour, tptr->tm_min);
      write(log_fd,tmp,strlen(tmp));
      while (fgets(tmp, 80, ftr) != NULL)
       { if (tmp[0] != '#')
	 { sscanf(tmp, "%s %s", act_slot[Tot_Act].s_day,act_slot[Tot_Act].time);
           strcpy(act_slot[Tot_Act].command, &tmp[9]);
           write(log_fd,tmp,strlen(tmp));
           sscanf((char *)act_slot[Tot_Act].time, "%02d:%02d", &hh, &mm);
	   act_time = 60 * hh + mm;
	   Tot_Act++;
	   if (cur_time > act_time)
		Cur_Act = Tot_Act;                    
	 }                                                       
       }
    }
   fclose(ftr);
}

void proc_act()  
{  time_t clock;
   struct tm *tptr;
   int hh,mm, do_flag;
   int i, act_time;
   time(&clock);
   tptr = localtime(&clock);
   cur_time = 60*tptr->tm_hour + tptr->tm_min;
   if (pre_time < cur_time)
      pre_time = cur_time;
   else
      return;
   for (i=Cur_Act; i<Tot_Act; i++)   
       { do_flag=1;
         strcpy(tmp, act_slot[i].s_day);
         printf("Tmp:%s \n", tmp);
         if (tmp[0]!='*')
          { if (tmp[0]=='W')
             { if (atoi(&tmp[1]) != tptr->tm_wday)
                   do_flag=0;
             }
            else
             { if (atoi(&tmp[1]) != tptr->tm_mday)
                   do_flag=0;
             }
          }
         sscanf((char *)act_slot[i].time, "%02d:%02d", &hh, &mm);
	 act_time = 60 * hh + mm;
	 if (act_time <= cur_time)
	  { if (do_flag) 
             { sprintf(tmp,"Running: %s %s\n",act_slot[i].time,act_slot[i].command); 
               write(log_fd,tmp, strlen(tmp));
               system((char *)act_slot[i].command);
               write(log_fd,tmp,strlen(tmp));
               write(log_fd,"\n",1);
             }
            else
             printf("Skip: %s %s\n",act_slot[i].time,act_slot[i].command); 
	    Cur_Act++;
	  } 
	 else
	  return;
     }
 }         
	    
