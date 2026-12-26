`timescale 1 ps/ 1 ps
module add_char(
    input         clk,
    input         rst_n,
    input         pre_frame_vsync,
    input         pre_frame_href,
    input         pre_frame_de,
    input [15:0]  pre_rgb,
    input       exist_flag_red,
    input       exist_flag_blue,
    input       exist_flag_green,
    input       exist_flag_cyan,
    input       exist_flag_yellow,
    input    [9:0]      plate_boarder_up,        // 目标框上边界
    input    [9:0]      plate_boarder_down,      // 目标框下边界
    input    [10:0]     plate_boarder_left,      // 目标框左边界
    input    [10:0]     plate_boarder_right,     // 目标框右边界
    output        post_frame_vsync,
    output        post_frame_href,
    output        post_frame_de,
    output [15:0] post_rgb
);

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
parameter CHAR_COLOR_RED    = 16'hF800;  // 字符颜色（红色）
parameter CHAR_COLOR_BLUE   = 16'h001F;  // 字符颜色（蓝色）
parameter CHAR_COLOR_GREEN  = 16'h07E0;  // 字符颜色（绿色）
parameter CHAR_COLOR_YELLOW = 16'hFFE0;  // 字符颜色（黄色）
parameter CHAR_COLOR_CYAN   = 16'h07FF;  // 字符颜色（青色）
// 行/列计数器
reg [10:0] row_cnt;  // 0-719 (720行)
reg [10:0] col_cnt;  // 0-1279 (1280列)

// 字符点阵ROM定义 - 红色
reg [31:0] char_rom_red [0:15];
always @(*) begin
    char_rom_red[0]  = 32'h10001000;
    char_rom_red[1]  = 32'h10001000;
    char_rom_red[2]  = 32'h21FC1FE0;
    char_rom_red[3]  = 32'h24202020;
    char_rom_red[4]  = 32'h44204040;
    char_rom_red[5]  = 32'hF820BFF8;
    char_rom_red[6]  = 32'h10202108;
    char_rom_red[7]  = 32'h20202108;
    char_rom_red[8]  = 32'h40202108;
    char_rom_red[9]  = 32'hFC203FF8;
    char_rom_red[10] = 32'h40202000;
    char_rom_red[11] = 32'h00202002;
    char_rom_red[12] = 32'h1C202002;
    char_rom_red[13] = 32'hE0202002;
    char_rom_red[14] = 32'h43FE1FFE;
    char_rom_red[15] = 32'h00000000;
end

// 字符点阵ROM定义 - 蓝色
reg [31:0] char_rom_blue [0:15];
always @(*) begin
    char_rom_blue[0]  = 32'h08200800;
    char_rom_blue[1]  = 32'h08200800;
    char_rom_blue[2]  = 32'hFFFE1FE0;
    char_rom_blue[3]  = 32'h08202020;
    char_rom_blue[4]  = 32'h04804040;
    char_rom_blue[5]  = 32'h2480BFF8;
    char_rom_blue[6]  = 32'h24FC2108;
    char_rom_blue[7]  = 32'h24A02108;
    char_rom_blue[8]  = 32'h25102108;
    char_rom_blue[9]  = 32'h00003FF8;
    char_rom_blue[10] = 32'h3FF82000;
    char_rom_blue[11] = 32'h24482002;
    char_rom_blue[12] = 32'h24482002;
    char_rom_blue[13] = 32'h24482002;
    char_rom_blue[14] = 32'hFFFE1FFE;
    char_rom_blue[15] = 32'h00000000;
end

// 字符点阵ROM定义 - 绿色
reg [31:0] char_rom_green [0:15];
always @(*) begin
    char_rom_green[0]  = 32'h10000800;
    char_rom_green[1]  = 32'h11F80800;
    char_rom_green[2]  = 32'h20081FE0;
    char_rom_green[3]  = 32'h20082020;
    char_rom_green[4]  = 32'h49F84040;
    char_rom_green[5]  = 32'hF808BFF8;
    char_rom_green[6]  = 32'h10082108;
    char_rom_green[7]  = 32'h23FE2108;
    char_rom_green[8]  = 32'h40202108;
    char_rom_green[9]  = 32'hFA223FF8;
    char_rom_green[10] = 32'h41742000;
    char_rom_green[11] = 32'h00A82002;
    char_rom_green[12] = 32'h19242002;
    char_rom_green[13] = 32'hE2222002;
    char_rom_green[14] = 32'h40A01FFE;
    char_rom_green[15] = 32'h00400000;
end

// 字符点阵ROM定义 - 黄色（"黄"和"色"）
reg [31:0] char_rom_yellow [0:15];
always @(*) begin
    // "黄"字符数据（高16位） + "色"字符数据（低16位）
    char_rom_yellow[0]  = 32'h0440_0800;  // 黄:04H 40H, 色:08H 00H
    char_rom_yellow[1]  = 32'h3FF8_0800;  // 黄:3FH F8H, 色:08H 00H
    char_rom_yellow[2]  = 32'h0440_1FE0;  // 黄:04H 40H, 色:1FH E0H
    char_rom_yellow[3]  = 32'h0440_2020;  // 黄:04H 40H, 色:20H 20H
    char_rom_yellow[4]  = 32'hFFFE_4040;  // 黄:FFH FEH, 色:40H 40H
    char_rom_yellow[5]  = 32'h0100_BFF8;  // 黄:01H 00H, 色:BFH F8H
    char_rom_yellow[6]  = 32'h1FF0_2108;  // 黄:1FH F0H, 色:21H 08H
    char_rom_yellow[7]  = 32'h1110_2108;  // 黄:11H 10H, 色:21H 08H
    char_rom_yellow[8]  = 32'h1110_2108;  // 黄:11H 10H, 色:21H 08H
    char_rom_yellow[9]  = 32'h1FF0_3FF8;  // 黄:1FH F0H, 色:3FH F8H
    char_rom_yellow[10] = 32'h1110_2000;  // 黄:11H 10H, 色:20H 00H
    char_rom_yellow[11] = 32'h1110_2002;  // 黄:11H 10H, 色:20H 02H
    char_rom_yellow[12] = 32'h1FF0_2002;  // 黄:1FH F0H, 色:20H 02H
    char_rom_yellow[13] = 32'h0440_2002;  // 黄:04H 40H, 色:20H 02H
    char_rom_yellow[14] = 32'h0820_1FFE;  // 黄:08H 20H, 色:1FH FEH
    char_rom_yellow[15] = 32'h1010_0000;  // 黄:10H 10H, 色:00H 00H
end

// 字符点阵ROM定义 - 青色
reg [31:0] char_rom_cyan [0:15];
always @(*) begin
    char_rom_cyan[0]  = 32'h01000100;
    char_rom_cyan[1]  = 32'h01007FFC;
    char_rom_cyan[2]  = 32'h7FFC0100;
    char_rom_cyan[3]  = 32'h01003FF8;
    char_rom_cyan[4]  = 32'h3FF80100;
    char_rom_cyan[5]  = 32'h0100FFFE;
    char_rom_cyan[6]  = 32'hFFFE0000;
    char_rom_cyan[7]  = 32'h00001FF0;
    char_rom_cyan[8]  = 32'h1FF01010;
    char_rom_cyan[9]  = 32'h10101FF0;
    char_rom_cyan[10] = 32'h1FF01010;
    char_rom_cyan[11] = 32'h10101FF0;
    char_rom_cyan[12] = 32'h1FF01010;
    char_rom_cyan[13] = 32'h10101050;
    char_rom_cyan[14] = 32'h10501020;
    char_rom_cyan[15] = 32'h10200000;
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