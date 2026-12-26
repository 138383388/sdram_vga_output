`timescale 1 ps/ 1 ps
module char_shape(
    input         clk,
    input         rst_n,
    input         pre_frame_vsync,
    input         pre_frame_href,
    input         pre_frame_de,
    input [15:0]  pre_rgb,
    input       exist_flag_ban   ,
    input       exist_flag_xin   ,
    input       exist_flag_jing  ,
    input       exist_flag_yuan  ,
    input       exist_flag_fang  ,
    input    [9:0]      plate_boarder_up,        // 目标框上边界
    input    [9:0]      plate_boarder_down,      // 目标框下边界
    input    [10:0]     plate_boarder_left,      // 目标框左边界
    input    [10:0]     plate_boarder_right,     // 目标框右边界
    output        post_frame_vsync,
    output        post_frame_href,
    output        post_frame_de,
    output [15:0] post_rgb
);
wire exist_flag_red    ; 
wire exist_flag_blue   ;   
wire exist_flag_green  ;   
wire exist_flag_cyan   ;    
wire exist_flag_yellow ;    
assign  exist_flag_red    =  exist_flag_ban  ;
assign  exist_flag_blue   =  exist_flag_xin  ;
assign  exist_flag_green  =  exist_flag_jing ;
assign  exist_flag_cyan   =  exist_flag_yuan ;
assign  exist_flag_yellow =  exist_flag_fang ;

// 分辨率时序参数
parameter H_SYNC    = 12'd40;   // 行同步
parameter H_BACK    = 12'd220;  // 行时序后沿
parameter H_VALID   = 12'd1280; // 行有效数据
parameter H_FRONT   = 12'd110;  // 行时序前沿
parameter H_TOTAL   = 12'd1650; // 行扫描周期
parameter V_SYNC    = 12'd5;    // 场同步
parameter V_BACK    = 12'd20;   // 场时序后沿
parameter V_VALID   = 12'd720;  // 场有效数据
parameter V_FRONT   = 12'd5;    // 场时序前沿
parameter V_TOTAL   = 12'd750;  // 场扫描周期

// 字符显示参数 - 添加放大因子
parameter ZOOM_FACTOR = 3;       // 3倍放大
parameter CHAR_W = 32;           // 字符原始宽度
parameter CHAR_H = 16;           // 字符原始高度
parameter CHAR_W_ZOOM = CHAR_W * ZOOM_FACTOR;  // 放大后宽度
parameter CHAR_H_ZOOM = CHAR_H * ZOOM_FACTOR;  // 放大后高度

// 字符颜色参数
parameter CHAR_COLOR_RED    = 16'hFFE0;  
parameter CHAR_COLOR_BLUE   = 16'hFFE0;  
parameter CHAR_COLOR_GREEN  = 16'hFFE0;  
parameter CHAR_COLOR_YELLOW = 16'hFFE0;  
parameter CHAR_COLOR_CYAN   = 16'hFFE0;  
// 行/列计数器
reg [10:0] row_cnt;  // 0-719 (720行)
reg [10:0] col_cnt;  // 0-1279 (1280列)

// 字符点阵ROM定义 - 红色
// 字符点阵ROM定义 - 红色（现存储"半"和"圆"）

reg [31:0] char_rom_red [0:15];
always @(*) begin
    // "红"字符数据（前8个条目 = 16行）
    char_rom_red[0]  = 32'h0100_0000;  //banyuam
    char_rom_red[1]  = 32'h2108_7FFC;  //banyuam
    char_rom_red[2]  = 32'h1108_4004;  //banyuam
    char_rom_red[3]  = 32'h0910_4FE4;  //banyuam
    char_rom_red[4]  = 32'h0920_4824;  //banyuam
    char_rom_red[5]  =  32'h0100_4FE4; //  banyuam11
    char_rom_red[6]  = 32'h3FF8_4004;  //banyuam
    char_rom_red[7]  = 32'h0100_5FF4;  //banyuam
    char_rom_red[8]  = 32'h0100_5014;  //banyuam
    char_rom_red[9]  = 32'h0100_5114;  //banyuam
    char_rom_red[10] = 32'hFFFE_5114;  //banyuam
    char_rom_red[11] = 32'h0100_5294;  //banyuam
    char_rom_red[12] = 32'h0100_4444;  //banyuam
    char_rom_red[13] = 32'h0100_4824;  //banyuam
    char_rom_red[14] = 32'h0100_7FFC;  //banyuam
    char_rom_red[15] = 32'h0100_4004;  //banyuam
end

// 字符点阵ROM定义 - 蓝色（"心"和"形"）
reg [31:0] char_rom_blue [0:15];
always @(*) begin
    // "心"字符数据（高16位） + "形"字符数据（低16位）
    char_rom_blue[0]  = 32'h0000_0000;  // 心:00H 00H, 形:00H 00H
    char_rom_blue[1]  = 32'h0200_7F84;  // 心:02H 00H, 形:7FH 84H
    char_rom_blue[2]  = 32'h0100_1204;  // 心:01H 00H, 形:12H 04H
    char_rom_blue[3]  = 32'h0080_1208;  // 心:00H 80H, 形:12H 08H
    char_rom_blue[4]  = 32'h0080_1210;  // 心:00H 80H, 形:12H 10H
    char_rom_blue[5]  = 32'h0400_1222;  // 心:04H 00H, 形:12H 22H
    char_rom_blue[6]  = 32'h0408_1202;  // 心:04H 08H, 形:12H 02H
    char_rom_blue[7]  = 32'h2404_FFC4;  // 心:24H 04H, 形:FFH C4H
    char_rom_blue[8]  = 32'h2404_1208;  // 心:24H 04H, 形:12H 08H
    char_rom_blue[9]  = 32'h2402_1210;  // 心:24H 02H, 形:12H 10H
    char_rom_blue[10] = 32'h4402_1222;  // 心:44H 02H, 形:12H 22H
    char_rom_blue[11] = 32'h4412_1202;  // 心:44H 12H, 形:12H 02H
    char_rom_blue[12] = 32'h8410_2204;  // 心:84H 10H, 形:22H 04H
    char_rom_blue[13] = 32'h0410_2208;  // 心:04H 10H, 形:22H 08H
    char_rom_blue[14] = 32'h03F0_4210;  // 心:03H F0H, 形:42H 10H
    char_rom_blue[15] = 32'h0000_8260;  // 心:00H 00H, 形:82H 60H
end
// 字符点阵ROM定义 - 绿色（"井"和"号"）
reg [31:0] char_rom_green [0:15];
always @(*) begin
    // "井"字符数据（高16位） + "号"字符数据（低16位）
    char_rom_green[0]  = 32'h0820_0000;  // 井:08H 20H, 号:00H 00H
    char_rom_green[1]  = 32'h0820_1FF0;  // 井:08H 20H, 号:1FH F0H
    char_rom_green[2]  = 32'h0820_1010;  // 井:08H 20H, 号:10H 10H
    char_rom_green[3]  = 32'h0820_1010;  // 井:08H 20H, 号:10H 10H
    char_rom_green[4]  = 32'h7FFC_1010;  // 井:7FH FCH, 号:10H 10H
    char_rom_green[5]  = 32'h0820_1FF0;  // 井:08H 20H, 号:1FH F0H
    char_rom_green[6]  = 32'h0820_0000;  // 井:08H 20H, 号:00H 00H
    char_rom_green[7]  = 32'h0820_FFFE;  // 井:08H 20H, 号:FFH FEH
    char_rom_green[8]  = 32'h0820_0800;  // 井:08H 20H, 号:08H 00H
    char_rom_green[9]  = 32'hFFFE_1000;  // 井:FFH FEH, 号:10H 00H
    char_rom_green[10] = 32'h0820_1FF0;  // 井:08H 20H, 号:1FH F0H
    char_rom_green[11] = 32'h0820_0010;  // 井:08H 20H, 号:00H 10H
    char_rom_green[12] = 32'h1020_0010;  // 井:10H 20H, 号:00H 10H
    char_rom_green[13] = 32'h1020_0010;  // 井:10H 20H, 号:00H 10H
    char_rom_green[14] = 32'h2020_00A0;  // 井:20H 20H, 号:00H A0H
    char_rom_green[15] = 32'h4020_0040;  // 井:40H 20H, 号:00H 40H
end
// 字符点阵ROM定义 - 黄色（"方"和"形"）
reg [31:0] char_rom_yellow [0:15];
always @(*) begin
    // "方"字符数据（高16位） + "形"字符数据（低16位）
    char_rom_yellow[0]  = 32'h0200_0000;  // 方:02H 00H, 形:00H 00H
    char_rom_yellow[1]  = 32'h0100_7F84;  // 方:01H 00H, 形:7FH 84H
    char_rom_yellow[2]  = 32'h0100_1204;  // 方:01H 00H, 形:12H 04H
    char_rom_yellow[3]  = 32'hFFFE_1208;  // 方:FFH FEH, 形:12H 08H
    char_rom_yellow[4]  = 32'h0400_1210;  // 方:04H 00H, 形:12H 10H
    char_rom_yellow[5]  = 32'h0400_1222;  // 方:04H 00H, 形:12H 22H
    char_rom_yellow[6]  = 32'h0400_1202;  // 方:04H 00H, 形:12H 02H
    char_rom_yellow[7]  = 32'h07F0_FFC4;  // 方:07H F0H, 形:FFH C4H
    char_rom_yellow[8]  = 32'h0410_1208;  // 方:04H 10H, 形:12H 08H
    char_rom_yellow[9]  = 32'h0410_1210;  // 方:04H 10H, 形:12H 10H
    char_rom_yellow[10] = 32'h0410_1222;  // 方:04H 10H, 形:12H 22H
    char_rom_yellow[11] = 32'h0810_1202;  // 方:08H 10H, 形:12H 02H
    char_rom_yellow[12] = 32'h0810_2204;  // 方:08H 10H, 形:22H 04H
    char_rom_yellow[13] = 32'h1010_2208;  // 方:10H 10H, 形:22H 08H
    char_rom_yellow[14] = 32'h20A0_4210;  // 方:20H A0H, 形:42H 10H
    char_rom_yellow[15] = 32'h4040_8260;  // 方:40H 40H, 形:82H 60H
end
// 字符点阵ROM定义 - 青色（"圆"和"形"）
reg [31:0] char_rom_cyan [0:15];
always @(*) begin
    // "圆"字符数据（高16位） + "形"字符数据（低16位）
    char_rom_cyan[0]  = 32'h0000_0000;  // 圆:00H 00H, 形:00H 00H
    char_rom_cyan[1]  = 32'h7FFC_7F84;  // 圆:7FH FCH, 形:7FH 84H
    char_rom_cyan[2]  = 32'h4004_1204;  // 圆:40H 04H, 形:12H 04H
    char_rom_cyan[3]  = 32'h4FE4_1208;  // 圆:4FH E4H, 形:12H 08H
    char_rom_cyan[4]  = 32'h4824_1210;  // 圆:48H 24H, 形:12H 10H
    char_rom_cyan[5]  = 32'h4FE4_1222;  // 圆:4FH E4H, 形:12H 22H
    char_rom_cyan[6]  = 32'h4004_1202;  // 圆:40H 04H, 形:12H 02H
    char_rom_cyan[7]  = 32'h5FF4_FFC4;  // 圆:5FH F4H, 形:FFH C4H
    char_rom_cyan[8]  = 32'h5014_1208;  // 圆:50H 14H, 形:12H 08H
    char_rom_cyan[9]  = 32'h5114_1210;  // 圆:51H 14H, 形:12H 10H
    char_rom_cyan[10] = 32'h5114_1222;  // 圆:51H 14H, 形:12H 22H
    char_rom_cyan[11] = 32'h5294_1202;  // 圆:52H 94H, 形:12H 02H
    char_rom_cyan[12] = 32'h4444_2204;  // 圆:44H 44H, 形:22H 04H
    char_rom_cyan[13] = 32'h4824_2208;  // 圆:48H 24H, 形:22H 08H
    char_rom_cyan[14] = 32'h7FFC_4210;  // 圆:7FH FCH, 形:42H 10H
    char_rom_cyan[15] = 32'h4004_8260;  // 圆:40H 04H, 形:82H 60H
end
// HREF下降沿检测
reg pre_href;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) pre_href <= 0;
    else pre_href <= pre_frame_href;
end
wire  href_falling;
assign href_falling = pre_href & ~pre_frame_href;

// 计数器逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        row_cnt <= 0;
        col_cnt <= 0;
    end else begin
        if (pre_frame_vsync) begin
            row_cnt <= 0;
            col_cnt <= 0;
        end 
        else if (href_falling) begin
            row_cnt <= (row_cnt == V_VALID-1) ? 0 : row_cnt + 1;
        end
        else if (pre_frame_de) begin
            col_cnt <= (col_cnt == H_VALID-1) ? 0 : col_cnt + 1;
        end
    end
end

// 字符位置计算 - 使用放大后的尺寸
wire [10:0] char_start_h;
wire [9:0]  char_start_v;
assign char_start_h = (plate_boarder_left + plate_boarder_right - CHAR_W_ZOOM) / 2; // 水平居中
assign char_start_v = (plate_boarder_up >= CHAR_H_ZOOM) ? (plate_boarder_up - CHAR_H_ZOOM) : 0; // 框上方

// 字符区域判断 - 使用放大后的尺寸
wire in_char_area;
assign in_char_area = (row_cnt >= char_start_v) && 
                      (row_cnt < char_start_v + CHAR_H_ZOOM) &&
                      (col_cnt >= char_start_h) && 
                      (col_cnt < char_start_h + CHAR_W_ZOOM);
                   
// 计算原始点阵坐标
wire [4:0] char_x_origin = (col_cnt - char_start_h) / ZOOM_FACTOR;
wire [3:0] char_y_origin = (row_cnt - char_start_v) / ZOOM_FACTOR;

// 根据检测到的颜色选择对应的字符点阵
wire char_pixel_red, char_pixel_blue, char_pixel_green, char_pixel_yellow, char_pixel_cyan;
assign char_pixel_red    = in_char_area ? char_rom_red[char_y_origin][31 - char_x_origin] : 1'b0;
assign char_pixel_blue   = in_char_area ? char_rom_blue[char_y_origin][31 - char_x_origin] : 1'b0;
assign char_pixel_green  = in_char_area ? char_rom_green[char_y_origin][31 - char_x_origin] : 1'b0;
assign char_pixel_yellow = in_char_area ? char_rom_yellow[char_y_origin][31 - char_x_origin] : 1'b0;
assign char_pixel_cyan   = in_char_area ? char_rom_cyan[char_y_origin][31 - char_x_origin] : 1'b0;

// 延迟逻辑
reg in_char_area_dly [0:2];
reg char_pixel_red_dly    [0:2];
reg char_pixel_blue_dly   [0:2];
reg char_pixel_green_dly  [0:2];
reg char_pixel_yellow_dly [0:2];
reg char_pixel_cyan_dly   [0:2];

reg exist_flag_red_dly    [0:2];
reg exist_flag_blue_dly   [0:2];
reg exist_flag_green_dly  [0:2];
reg exist_flag_yellow_dly [0:2];
reg exist_flag_cyan_dly   [0:2];

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        in_char_area_dly[0] <= 0; in_char_area_dly[1] <= 0; in_char_area_dly[2] <= 0;
        
        char_pixel_red_dly[0] <= 0; char_pixel_red_dly[1] <= 0; char_pixel_red_dly[2] <= 0;
        char_pixel_blue_dly[0] <= 0; char_pixel_blue_dly[1] <= 0; char_pixel_blue_dly[2] <= 0;
        char_pixel_green_dly[0] <= 0; char_pixel_green_dly[1] <= 0; char_pixel_green_dly[2] <= 0;
        char_pixel_yellow_dly[0] <= 0; char_pixel_yellow_dly[1] <= 0; char_pixel_yellow_dly[2] <= 0;
        char_pixel_cyan_dly[0] <= 0; char_pixel_cyan_dly[1] <= 0; char_pixel_cyan_dly[2] <= 0;
        
        exist_flag_red_dly[0] <= 0; exist_flag_red_dly[1] <= 0; exist_flag_red_dly[2] <= 0;
        exist_flag_blue_dly[0] <= 0; exist_flag_blue_dly[1] <= 0; exist_flag_blue_dly[2] <= 0;
        exist_flag_green_dly[0] <= 0; exist_flag_green_dly[1] <= 0; exist_flag_green_dly[2] <= 0;
        exist_flag_yellow_dly[0] <= 0; exist_flag_yellow_dly[1] <= 0; exist_flag_yellow_dly[2] <= 0;
        exist_flag_cyan_dly[0] <= 0; exist_flag_cyan_dly[1] <= 0; exist_flag_cyan_dly[2] <= 0;
    end else begin
        in_char_area_dly[0] <= in_char_area; 
        in_char_area_dly[1] <= in_char_area_dly[0];
        in_char_area_dly[2] <= in_char_area_dly[1];
        
        char_pixel_red_dly[0] <= char_pixel_red;
        char_pixel_red_dly[1] <= char_pixel_red_dly[0];
        char_pixel_red_dly[2] <= char_pixel_red_dly[1];
        
        char_pixel_blue_dly[0] <= char_pixel_blue;
        char_pixel_blue_dly[1] <= char_pixel_blue_dly[0];
        char_pixel_blue_dly[2] <= char_pixel_blue_dly[1];
        
        char_pixel_green_dly[0] <= char_pixel_green;
        char_pixel_green_dly[1] <= char_pixel_green_dly[0];
        char_pixel_green_dly[2] <= char_pixel_green_dly[1];
        
        char_pixel_yellow_dly[0] <= char_pixel_yellow;
        char_pixel_yellow_dly[1] <= char_pixel_yellow_dly[0];
        char_pixel_yellow_dly[2] <= char_pixel_yellow_dly[1];
        
        char_pixel_cyan_dly[0] <= char_pixel_cyan;
        char_pixel_cyan_dly[1] <= char_pixel_cyan_dly[0];
        char_pixel_cyan_dly[2] <= char_pixel_cyan_dly[1];
        
        exist_flag_red_dly[0] <= exist_flag_red;
        exist_flag_red_dly[1] <= exist_flag_red_dly[0];
        exist_flag_red_dly[2] <= exist_flag_red_dly[1];
        
        exist_flag_blue_dly[0] <= exist_flag_blue;
        exist_flag_blue_dly[1] <= exist_flag_blue_dly[0];
        exist_flag_blue_dly[2] <= exist_flag_blue_dly[1];
        
        exist_flag_green_dly[0] <= exist_flag_green;
        exist_flag_green_dly[1] <= exist_flag_green_dly[0];
        exist_flag_green_dly[2] <= exist_flag_green_dly[1];
        
        exist_flag_yellow_dly[0] <= exist_flag_yellow;
        exist_flag_yellow_dly[1] <= exist_flag_yellow_dly[0];
        exist_flag_yellow_dly[2] <= exist_flag_yellow_dly[1];
        
        exist_flag_cyan_dly[0] <= exist_flag_cyan;
        exist_flag_cyan_dly[1] <= exist_flag_cyan_dly[0];
        exist_flag_cyan_dly[2] <= exist_flag_cyan_dly[1];
    end
end

// 视频信号延迟
reg [2:0] vsync_dly, href_dly, de_dly;
reg [15:0] rgb_dly [0:2];
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        vsync_dly <= 0;
        href_dly <= 0;
        de_dly <= 0;
        rgb_dly[0] <= 0; rgb_dly[1] <= 0; rgb_dly[2] <= 0;
    end else begin
        vsync_dly <= {vsync_dly[1:0], pre_frame_vsync};
        href_dly <= {href_dly[1:0], pre_frame_href};
        de_dly <= {de_dly[1:0], pre_frame_de};
        rgb_dly[0] <= pre_rgb;
        rgb_dly[1] <= rgb_dly[0];
        rgb_dly[2] <= rgb_dly[1];
    end
end

// 输出信号
assign post_frame_vsync = vsync_dly[2];
assign post_frame_href = href_dly[2];
assign post_frame_de = de_dly[2];

// 根据检测到的颜色选择输出字符和颜色
wire red_active, blue_active, green_active, yellow_active, cyan_active;

assign red_active    = exist_flag_red_dly[2]    && in_char_area_dly[2] && char_pixel_red_dly[2];
assign blue_active   = exist_flag_blue_dly[2]   && in_char_area_dly[2] && char_pixel_blue_dly[2];
assign green_active  = exist_flag_green_dly[2]  && in_char_area_dly[2] && char_pixel_green_dly[2];
assign yellow_active = exist_flag_yellow_dly[2] && in_char_area_dly[2] && char_pixel_yellow_dly[2];
assign cyan_active   = exist_flag_cyan_dly[2]   && in_char_area_dly[2] && char_pixel_cyan_dly[2];

assign post_rgb = red_active    ? CHAR_COLOR_RED    :
                  blue_active   ? CHAR_COLOR_BLUE   :
                  green_active  ? CHAR_COLOR_GREEN  :
                  yellow_active ? CHAR_COLOR_YELLOW :
                  cyan_active   ? CHAR_COLOR_CYAN   : 
                  rgb_dly[2]; // 如果没有颜色被检测到，输出原始像素

endmodule