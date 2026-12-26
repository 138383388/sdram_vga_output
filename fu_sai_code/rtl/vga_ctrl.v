`timescale  1ns/1ns
////////////////////////////////////////////////////////////////////////
//sdram1
module  vga_ctrl
(
    input flag_ban      , //半圆
    input flag_xin      , //心形
    input flag_jing     , // 井号
    input flag_fang     , // 方形

    input   wire            vga_clk     ,   // 输入工作时钟,频率25MHz
    input   wire            sys_rst_n   ,   // 输入复位信号,低电平有效
    input   wire    [15:0]  pix_data    ,   // 输入像素点色彩信息

    output  wire            pix_data_req,
    output  wire            hsync       ,   // 输出行同步信号
    output  wire            vsync       ,   // 输出场同步信号
    output  wire    [15:0]  rgb             // 输出像素点色彩信息
);

//********************************************************************//
//****************** Parameter and Internal Signal *******************//
//********************************************************************//
//parameter define
//1280 * 720
parameter H_SYNC    =   12'd40  ,   // 行同步
          H_BACK    =   12'd220 ,   // 行时序后沿
          H_LEFT    =   12'd0   ,   // 行时序左边框
          H_VALID   =   12'd1280,   // 行有效数据
          H_RIGHT   =   12'd0   ,   // 行时序右边框
          H_FRONT   =   12'd110 ,   // 行时序前沿
          H_TOTAL   =   12'd1650;   // 行扫描周期
parameter V_SYNC    =   12'd5   ,   // 场同步
          V_BACK    =   12'd20  ,   // 场时序后沿
          V_TOP     =   12'd0   ,   // 场时序上边框
          V_VALID   =   12'd720 ,   // 场有效数据
          V_BOTTOM  =   12'd0   ,   // 场时序下边框
          V_FRONT   =   12'd5   ,   // 场时序前沿
          V_TOTAL   =   12'd750 ;   // 场扫描周期

// 字符显示参数
parameter CHAR_W = 32;         // 字符总宽度
parameter CHAR_H = 16;         // 字符高度
parameter CHAR_X = (H_VALID - CHAR_W) / 2; // 字符水平居中位置
parameter CHAR_Y = (V_VALID - CHAR_H) / 2; // 字符垂直居中位置
parameter CHAR_COLOR_GREEN  = 16'h07E0;  // 字符颜色（绿色）

// 字符点阵ROM定义 - 半圆
reg [31:0] char_rom_ban [0:15];
always @(*) begin
    // "半"字符数据（前8个条目 = 16行）
    char_rom_ban[0]  = 32'h0100_0000;  // 半 行0-1
    char_rom_ban[1]  = 32'h2108_7FFC;  // 半 行2-3
    char_rom_ban[2]  = 32'h1108_4004;  // 半 行4-5
    char_rom_ban[3]  = 32'h0910_4FE4;  // 半 行6-7
    char_rom_ban[4]  = 32'h0920_4824;  // 半 行8-9
    char_rom_ban[5]  = 32'h0100_4FE4;  // 半 行10-11
    char_rom_ban[6]  = 32'h3FF8_4004;  // 半 行12-13
    char_rom_ban[7]  = 32'h0100_5FF4;  // 半 行14-15
    char_rom_ban[8]  = 32'h0100_5014;  // 半 行16-17
    char_rom_ban[9]  = 32'h0100_5114;  // 半 行18-19
    char_rom_ban[10] = 32'hFFFE_5114;  // 半 行20-21
    char_rom_ban[11] = 32'h0100_5294;  // 半 行22-23
    char_rom_ban[12] = 32'h0100_4444;  // 半 行24-25
    char_rom_ban[13] = 32'h0100_4824;  // 半 行26-27
    char_rom_ban[14] = 32'h0100_7FFC;  // 半 行28-29
    char_rom_ban[15] = 32'h0100_4004;  // 半 行30-31
end

// 字符点阵ROM定义 - 心形
reg [31:0] char_rom_xin [0:15];
always @(*) begin
    // "心"字符数据（高16位） + "形"字符数据（低16位）
    char_rom_xin[0]  = 32'h0000_0000;  // 心:00H 00H, 形:00H 00H
    char_rom_xin[1]  = 32'h0200_7F84;  // 心:02H 00H, 形:7FH 84H
    char_rom_xin[2]  = 32'h0100_1204;  // 心:01H 00H, 形:12H 04H
    char_rom_xin[3]  = 32'h0080_1208;  // 心:00H 80H, 形:12H 08H
    char_rom_xin[4]  = 32'h0080_1210;  // 心:00H 80H, 形:12H 10H
    char_rom_xin[5]  = 32'h0400_1222;  // 心:04H 00H, 形:12H 22H
    char_rom_xin[6]  = 32'h0408_1202;  // 心:04H 08H, 形:12H 02H
    char_rom_xin[7]  = 32'h2404_FFC4;  // 心:24H 04H, 形:FFH C4H
    char_rom_xin[8]  = 32'h2404_1208;  // 心:24H 04H, 形:12H 08H
    char_rom_xin[9]  = 32'h2402_1210;  // 心:24H 02H, 形:12H 10H
    char_rom_xin[10] = 32'h4402_1222;  // 心:44H 02H, 极狐形:12H 22H
    char_rom_xin[11] = 32'h4412_1202;  // 心:44H 12H, 形:12H 02H
    char_rom_xin[12] = 32'h8410_2204;  // 心:84H 10H, 形:22H 04H
    char_rom_xin[13] = 32'h0410_2208;  // 心:04H 10H, 形:22H 08H
    char_rom_xin[14] = 32'h03F0_4210;  // 心:03H F0H, 形:42H 10H
    char_rom_xin[15] = 32'h0000_8260;  // 心:00H 00H, 形:82H 60H
end

// 字符点阵ROM定义 - 井号
reg [31:0] char_rom_jing [0:15];
always @(*) begin
    // "井"字符数据（高16位） + "号"字符数据（低16位）
    char_rom_jing[0]  = 32'h0820_0000;  // 井:08H 20H, 号:00H 00H
    char_rom_jing[1]  = 32'h0820_1FF0;  // 井:08H 20H, 号:1FH F0H
    char_rom_jing[2]  = 32'h0820_1010;  // 井:08H 20H, 号:10H 10H
    char_rom_jing[3]  = 32'h0820_1010;  // 井:08H 20H, 号:10H 10H
    char_rom_jing[4]  = 32'h7FFC_1010;  // 井:7FH FCH, 号:10H 10H
    char_rom_jing[5]  = 32'h0820_1FF0;  // 井:08H 20H, 号:1FH F0H
    char_rom_jing[6]  = 32'h0820_0000;  // 井:08H 20H, 号:00H 00H
    char_rom_jing[7]  = 32'h0820_FFFE;  // 井:08H 20H, 号:FFH FEH
    char_rom_jing[8]  = 32'h0820_0800;  // 井:08H 20H, 号:08H 00H
    char_rom_jing[9]  = 32'hFFFE_1000;  // 井:FFH FEH, 号:10H 00H
    char_rom_jing[10] = 32'h0820_1FF0;  // 井:08H 20H, 号:1FH F0H
    char_rom_jing[11] = 32'h0820_0010;  // 井:08H 20H, 号:00H 10H
    char_rom_jing[12] = 32'h1020_0010;  // 井:10H 20H, 号:00H 10H
    char_rom_jing[13] = 32'h1020_0010;  // 井:10H 20H, 号:00H 10H
    char_rom_jing[14] = 32'h2020_00A0;  // 井:20H 20H, 号:00H A0H
    char_rom_jing[15] = 32'h4020_0040;  // 井:40H 20H, 号:00H 40H
end

// 字符点阵ROM定义 - 方形
reg [31:0] char_rom_fang [0:15];
always @(*) begin
    // "方"字符数据（高16位） + "形"字符数据（低16位）
    char_rom_fang[0]  = 32'h0200_0000;  // 方:02H 00H, 形:00H 00H
    char_rom_fang[1]  = 32'h0100_7F84;  // 方:01H 00H, 形:7FH 84H
    char_rom_fang[2]  = 32'h0100_1204;  // 方:01H 00H, 形:12H 04H
    char_rom_fang[3]  = 32'hFFFE_1208;  // 方:FFH FEH, 形:12H 08H
    char_rom_fang[4]  = 32'h0400_1210;  // 方:04H 00H, 形:12H 10H
    char_rom_fang[5]  = 32'h0400_1222;  // 方:04H 00H, 形:12H 22H
    char_rom_fang[6]  = 32'h0400_1202;  // 方:04H 00H, 形:12H 02H
    char_rom_fang[7]  = 32'h07F0_FFC4;  // 方:07H F0H, 形:FFH C4H
    char_rom_fang[8]  = 32'h0410_1208;  // 方:04H 10H, 形:12H 08H
    char_rom_fang[9]  = 32'h0410_1210;  // 方:04H 10H, 形:12H 10H
    char_rom_fang[10] = 32'h0410_1222;  // 方:04H 10H, 形:12H 22H
    char_rom_fang[11] = 32'h0810_1202;  // 方:08H 10H, 形:12H 02H
    char_rom_fang[12] = 32'h0810_2204;  // 方:08H 10H, 形:22H 04H
    char_rom_fang[13] = 32'h1010_2208;  // 方:10H 10H, 形:22H 08H
    char_rom_fang[14] = 32'h20A0_4210;  // 方:20H A0H, 形:42H 10H
    char_rom_fang[15] = 32'h4040_8260;  // 方:40H 40H, 形:82H 60H
end

//wire  define
wire            rgb_valid       ;   // VGA有效显示区域
wire            char_valid      ;   // 字符显示区域
wire            char_pixel      ;   // 字符像素点
		  
//reg   define
reg     [11:0]   cnt_h           ;   // 行同步信号计数器
reg     [11:0]   cnt_v           ;   // 场同步信号计数器
reg     [4:0]    char_x          ;   // 字符内部X坐标
reg     [3:0]    char_y          ;   // 字符内部Y坐标

// 当前选择的字符ROM
// 修改当前字符ROM选择逻辑
reg [31:0] current_char_rom [0:15];
integer i;

always @(posedge vga_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        // 默认不输出字符（全部设为0）
        for (i = 0; i < 16; i = i + 1)
            current_char_rom[i] <= 32'h00000000;
    end else begin
        for (i = 0; i < 16; i = i + 1) begin
            if (flag_ban)
                current_char_rom[i] <= char_rom_ban[i];
            else if (flag_xin)
                current_char_rom[i] <= char_rom_xin[i];
            else if (flag_jing)
                current_char_rom[i] <= char_rom_jing[i];
            else if (flag_fang)
                current_char_rom[i] <= char_rom_fang[i];
            else
                current_char_rom[i] <= 32'h00000000; // 默认空白
        end
    end
end
//********************************************************************//
//***************************** Main Code ****************************//
//********************************************************************//

//cnt_h:行同步信号计数器
always@(posedge vga_clk or  negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        cnt_h   <=  12'd0   ;
    else    if(cnt_h == H_TOTAL - 1'd1)
        cnt_h   <=  12'd0   ;
    else
        cnt_h   <=  cnt_h + 1'd1   ;

//hsync:行同步信号
assign  hsync = (cnt_h  <=  H_SYNC - 1'd1) ? 1'b1 : 1'b0  ;

//cnt_v:场同步信号计数器
always@(posedge vga_clk or  negedge sys_rst_n)
    if(sys_rst_n == 1'b0)
        cnt_v   <=  12'd0 ;
    else    if((cnt_v == V_TOTAL - 1'd1) &&  (cnt_h == H_TOTAL-1'd1))
        cnt_v   <=  12'd0 ;
    else    if(cnt_h == H_TOTAL - 1'd1)
        cnt_v   <=  cnt_v + 1'd1 ;
    else
        cnt_v   <=  cnt_v ;

//vsync:场同步信号
assign  vsync = (cnt_v  <=  V_SYNC - 1'd1) ? 1'b1 : 1'b0  ;

//rgb_valid:VGA有效显示区域
assign  rgb_valid = (((cnt_h >= H_SYNC + H_BACK + H_LEFT)
                    && (cnt_h < H_SYNC + H_BACK + H_LEFT + H_VALID))
                    &&((cnt_v >= V_SYNC + V_BACK + V_TOP)
                    && (cnt_v < V_SYNC + V_BACK + V_TOP + V_VALID)))
                    ? 1'b1 : 1'b0;

//pix_data_req:像素点色彩信息请求信号,超前rgb_valid信号一个时钟周期
assign  pix_data_req = (((cnt_h >= H_SYNC + H_BACK + H_LEFT - 1'b1)
                    && (cnt_h < H_SYNC + H_BACK + H_LEFT + H_VALID - 1'b1))
                    &&((cnt_v >= V_SYNC + V_BACK + V_TOP)
                    && (cnt_v < V_SYNC + V_BACK + V_TOP + V_VALID)))
                    ? 1'b1 : 1'b0;

// 字符显示区域判断
assign char_valid = (cnt_h >= H_SYNC + H_BACK + CHAR_X) && 
                    (cnt_h < H_SYNC + H_BACK + CHAR_X + CHAR_W) &&
                    (cnt_v >= V_SYNC + V_BACK + CHAR_Y) && 
                    (cnt_v < V_SYNC + V_BACK + CHAR_Y + CHAR_H);

// 字符内部坐标计算
always @(posedge vga_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        char_x <= 0;
        char_y <= 0;
    end else begin
        if (char_valid) begin
            char_x <= cnt_h - (H_SYNC + H_BACK + CHAR_X);
            char_y <= cnt_v - (V_SYNC + V_BACK + CHAR_Y);
        end else begin
            char_x <= 0;
            char_y <= 0;
        end
    end
end

// 字符像素点判断
assign char_pixel = char_valid ? current_char_rom[char_y][31 - char_x] : 1'b0;

//rgb:输出像素点色彩信息
assign rgb = (rgb_valid == 1'b1) ? 
             ((flag_ban || flag_xin || flag_jing || flag_fang) && char_valid && char_pixel) ? 
             CHAR_COLOR_GREEN : pix_data 
             : 16'b0;

endmodule