/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

void main(int argc, char **argv)
{
  char *fname; 
  FILE *fp;
  char temp[1024];
  int x=0;

  if (argc != 2) {
     printf("Usage: fread file_name \n");
     printf("Example: fread temp.log \n");
     exit(0);
  };
 
  strcpy(fname,argv[1]); 
  if ((fp=fopen(fname,"r")) == NULL) {
    printf("open file error!\n");
    exit(0);
  }

  while(x<30){
     fgets(temp,200,fp);
     printf("<p> %s",temp);
     x+=1;
  }
  fclose(fp);
  exit(0);
}
