/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
program DATA_PRG {
   version DATA_VERS {
    string READ_CUS(string)=1;
    string READ_ROAM(string)=2;
    string ROAM_CUS(string)=3;
    string PAG_CUS(string)=4;
    string BMS_FUNC5(string)=5;
    string BMS_FUNC6(string)=6;
    string BMS_FUNC7(string)=7;
   }=1;
} =0x31234567;
