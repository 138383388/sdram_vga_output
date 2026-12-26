//`timescale 1 ps/ 1 ps
//
//
//module shu_zi_char(
//   input         clk,
//    input         rst_n,
//    input         pre_frame_vsync,
//    input         pre_frame_href,
//    input         pre_frame_de,
//    input [15:0]  pre_rgb,
//	input  [7:0]  wide   , //宽度
//	
//	
//    input    [9:0]      plate_boarder_up,        // 目标框上边界
//    input    [9:0]      plate_boarder_down,      // 目标框下边界
//    input    [10:0]     plate_boarder_left,      // 目标框左边界
//    input    [10:0]     plate_boarder_right,     // 目标框右边界
//    output        post_frame_vsync,
//    output        post_frame_href,
//    output        post_frame_de,
//    output [15:0] post_rgb
//
//    );
//	reg [3:0] ten ;
//	reg [3:0] unit;
//	
//	always @(*) begin
//    ten = wide / 10;        // 24/10=2（自动扩展为10位）
//    unit = wide % 10;       // 24%10=4
//	end
//// 分辨率时序参数
//parameter H_SYNC    = 12'd40;   // 行同步
//parameter H_BACK    = 12'd220;  // 行时序后沿
//parameter H_VALID   = 12'd1280; // 行有效数据
//parameter H_FRONT   = 12'd110;  // 行时序前沿
//parameter H_TOTAL   = 12'd1650; // 行扫描周期
//parameter V_SYNC    = 12'd5;    // 场同步
//parameter V_BACK    = 12'd20;   // 场时序后沿
//parameter V_VALID   = 12'd720;  // 场有效数据
//parameter V_FRONT   = 12'd5;    // 场时序前沿
//parameter V_TOTAL   = 12'd750;  // 场扫描周期
//
//// 字符显示参数 - 添加放大因子
//parameter ZOOM_FACTOR = 3;       // 3倍放大
//parameter CHAR_W = 32;           // 字符原始宽度
//parameter CHAR_H = 16;           // 字符原始高度
//parameter CHAR_W_ZOOM = CHAR_W * ZOOM_FACTOR;  // 放大后宽度
//parameter CHAR_H_ZOOM = CHAR_H * ZOOM_FACTOR;  // 放大后高度
//
//// 字符颜色参数
//parameter CHAR_COLOR_RED    = 16'hF800;  // 字符颜色（红色）
///////定义数字0-9的字符
//reg [15:0] char_0 ;	
//reg [15:0] char_1 ;	
//reg [15:0] char_2 ;	
//reg [15:0] char_3 ;	
//reg [15:0] char_4 ;	
//reg [15:0] char_5 ;	
//reg [15:0] char_6 ;	
//reg [15:0] char_7 ;	
//reg [15:0] char_8 ;	
//reg [15:0] char_9 ;
//// 字符点阵ROM定义 - 0
////DB 00H 00H 00H 18H 24H 42H 42H 42H 42H 42H 42H 42H 24H 18H 00H 00H;"0",0
//
////"1"
//// 1(0)
//// DB 00H 00H 00H 08H 38H 08H 08H 08H 08H 08H 08H 08H 08H 3EH 00H 00H;"1",0
//
////"2"
//// 2(0)
////DB 00H 00H 00H 3CH 42H 42H 42H 02H 04H 08H 10H 20H 42H 7EH 00H 00H;"2",0
//
////"3"
////DB 00H 00H 00H 3CH 42H 42H 02H 04H 18H 04H 02H 42H 42H 3CH 00H 00H;"3",0
//
////"4"
////DB 00H 00H 00H 04H 0CH 0CH 14H 24H 24H 44H 7FH 04H 04H 1FH 00H 00H;"4",0
//
////"5"
////DB 00H 00H 00H 7EH 40H 40H 40H 78H 44H 02H 02H 42H 44H 38H 00H 00H;"5",0
//
////"6"
////DB 00H 00H 00H 18H 24H 40H 40H 5CH 62H 42H 42H 42H 22H 1CH 00H 00H;"6",0
//
////"7"
////DB 00H 00H 00H 7EH 42H 04H 04H 08H 08H 10H 10H 10H 10H 10H 00H 00H;"7",0
//
////"8"
////DB 00H 00H 00H 3CH 42H 42H 42H 24H 18H 24H 42H 42H 42H 3CH 00H 00H;"8",0
//
////"9"
////DB 00H 00H 00H 38H 44H 42H 42H 42H 46H 3AH 02H 02H 24H 18H 00H 00H;"9",0
//
////对ten 和 unit信号进行检测，输出对应的数字字符
//
//
//
//
//
//
//
//
//endmodule
//

`timescale 1 ps/ 1 ps

module shu_zi_char(
    input                clk                               ,
    input                rst_n                             ,
    input                pre_frame_vsync                    ,
    input                pre_frame_href                     ,
    input                pre_frame_de                        ,
    input [15:0]         pre_rgb                            ,
    input  [7:0]         wide                                ,   // 宽度值
    input    [9:0]      plate_boarder_up                 ,        // 目标框上边界
    input    [9:0]      plate_boarder_down             ,      // 目标框下边界
    input    [10:0]     plate_boarder_left             ,      // 目标框左边界
    input    [10:0]     plate_boarder_right            ,     // 目标框右边界
    output              post_frame_vsync                     ,
    output              post_frame_href                      ,
    output              post_frame_de                        ,
    output [15:0]       post_rgb                             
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

// 字符显示参数
parameter ZOOM_FACTOR = 3;       // 3倍放大
parameter CHAR_W = 8;           // 字符原始宽度
parameter CHAR_H = 16;           // 字符原始高度
// 修改字符显示参数 - 两个字符并排
parameter CHAR_W_ZOOM = (CHAR_W * ZOOM_FACTOR);  // 单个字符放大后宽度
parameter CHAR_H_ZOOM = CHAR_H * ZOOM_FACTOR;  // 字符放大后高度
parameter TOTAL_CHAR_WIDTH =  2*CHAR_W_ZOOM;  // 两个字符总宽度

// 字符颜色参数
parameter CHAR_COLOR = 16'hF800;  // 字符颜色（红色）

// 行/列计数器
reg [10:0] row_cnt;  // 0-719 (720行)
reg [10:0] col_cnt;  // 0-1279 (1280列)

// 十位和个位数字
reg [3:0] ten;   // 十位数
reg [3:0] unit;  // 个位数

// 计算十位和个位
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        ten <= 0;
        unit <= 0;
    end else begin
        ten <= wide / 10;   // 十位数
        unit <= wide % 10;  // 个位数
    end
end

// 定义数字0-9的字符点阵ROM
reg [15:0] char_rom [0:9][0:15]; // 10个字符，每个16行x16位

// 初始化字符点阵ROM
always@(*) begin
    // 数字0
    char_rom[0][0]  = 16'h0000;
    char_rom[0][1]  = 16'h0000;
    char_rom[0][2]  = 16'h0000;
    char_rom[0][3]  = 16'h1818;
    char_rom[0][4]  = 16'h2424;
    char_rom[0][5]  = 16'h4242;
    char_rom[0][6]  = 16'h4242;
    char_rom[0][7]  = 16'h4242;
    char_rom[0][8]  = 16'h4242;
    char_rom[0][9]  = 16'h4242;
    char_rom[0][10] = 16'h4242;
    char_rom[0][11] = 16'h2424;
    char_rom[0][12] = 16'h1818;
    char_rom[0][13] = 16'h0000;
    char_rom[0][14] = 16'h0000;
    char_rom[0][15] = 16'h0000;
    
    // 数字1
    char_rom[1][0]  = 16'h0000;
    char_rom[1][1]  = 16'h0000;
    char_rom[1][2]  = 16'h0000;
    char_rom[1][3]  = 16'h0808;
    char_rom[1][4]  = 16'h3838;
    char_rom[1][5]  = 16'h0808;
    char_rom[1][6]  = 16'h0808;
    char_rom[1][7]  = 16'h0808;
    char_rom[1][8]  = 16'h0808;
    char_rom[1][9]  = 16'h0808;
    char_rom[1][10] = 16'h0808;
    char_rom[1][11] = 16'h0808;
    char_rom[1][12] = 16'h3E3E;
    char_rom[1][13] = 16'h0000;
    char_rom[1][14] = 16'h0000;
    char_rom[1][15] = 16'h0000;
    
    // 数字2
    char_rom[2][0]  = 16'h0000;
    char_rom[2][1]  = 16'h0000;
    char_rom[2][2]  = 16'h0000;
    char_rom[2][3]  = 16'h3C3C;
    char_rom[2][4]  = 16'h4242;
    char_rom[2][5]  = 16'h4242;
    char_rom[2][6]  = 16'h0202;
    char_rom[2][7]  = 16'h0404;
    char_rom[2][8]  = 16'h0808;
    char_rom[2][9]  = 16'h1010;
    char_rom[2][10] = 16'h2020;
    char_rom[2][11] = 16'h4242;
    char_rom[2][12] = 16'h7E7E;
    char_rom[2][13] = 16'h0000;
    char_rom[2][14] = 16'h0000;
    char_rom[2][15] = 16'h0000;
    
    // 数字3
    char_rom[3][0]  = 16'h0000;
    char_rom[3][1]  = 16'h0000;
    char_rom[3][2]  = 16'h0000;
    char_rom[3][3]  = 16'h3C3C;
    char_rom[3][4]  = 16'h4242;
    char_rom[3][5]  = 16'h4242;
    char_rom[3][6]  = 16'h0202;
    char_rom[3][7]  = 16'h0404;
    char_rom[3][8]  = 16'h1818;
    char_rom[3][9]  = 16'h0404;
    char_rom[3][10] = 16'h0202;
    char_rom[3][11] = 16'h4242;
    char_rom[3][12] = 16'h3C3C;
    char_rom[3][13] = 16'h0000;
    char_rom[3][14] = 16'h0000;
    char_rom[3][15] = 16'h0000;
    
    // 数字4
    char_rom[4][0]  = 16'h0000;
    char_rom[4][1]  = 16'h0000;
    char_rom[4][2]  = 16'h0000;
    char_rom[4][3]  = 16'h0404;
    char_rom[4][4]  = 16'h0C0C;
    char_rom[4][5]  = 16'h0C0C;
    char_rom[4][6]  = 16'h1414;
    char_rom[4][7]  = 16'h2424;
    char_rom[4][8]  = 16'h2424;
    char_rom[4][9]  = 16'h4444;
    char_rom[4][10] = 16'h7F7F;
    char_rom[4][11] = 16'h0404;
    char_rom[4][12] = 16'h1F1F;
    char_rom[4][13] = 16'h0000;
    char_rom[4][14] = 16'h0000;
    char_rom[4][15] = 16'h0000;
    
    // 数字5
    char_rom[5][0]  = 16'h0000;
    char_rom[5][1]  = 16'h0000;
    char_rom[5][2]  = 16'h0000;
    char_rom[5][3]  = 16'h7E7E;
    char_rom[5][4]  = 16'h4040;
    char_rom[5][5]  = 16'h4040;
    char_rom[5][6]  = 16'h4040;
    char_rom[5][7]  = 16'h7878;
    char_rom[5][8]  = 16'h4444;
    char_rom[5][9]  = 16'h0202;
    char_rom[5][10] = 16'h0202;
    char_rom[5][11] = 16'h4242;
    char_rom[5][12] = 16'h3C3C;
    char_rom[5][13] = 16'h0000;
    char_rom[5][14] = 16'h0000;
    char_rom[5][15] = 16'h0000;
    
    // 数字6
    char_rom[6][0]  = 16'h0000;
    char_rom[6][1]  = 16'h0000;
    char_rom[6][2]  = 16'h0000;
    char_rom[6][3]  = 16'h1818;
    char_rom[6][4]  = 16'h2424;
    char_rom[6][5]  = 16'h4040;
    char_rom[6][6]  = 16'h4040;
    char_rom[6][7]  = 16'h5C5C;
    char_rom[6][8]  = 16'h6262;
    char_rom[6][9]  = 16'h4242;
    char_rom[6][10] = 16'h4242;
    char_rom[6][11] = 16'h2222;
    char_rom[6][12] = 16'h1C1C;
    char_rom[6][13] = 16'h0000;
    char_rom[6][14] = 16'h0000;
    char_rom[6][15] = 16'h0000;
    
    // 数字7
    char_rom[7][0]  = 16'h0000;
    char_rom[7][1]  = 16'h0000;
    char_rom[7][2]  = 16'h0000;
    char_rom[7][3]  = 16'h7E7E;
    char_rom[7][4]  = 16'h4242;
    char_rom[7][5]  = 16'h0404;
    char_rom[7][6]  = 16'h0404;
    char_rom[7][7]  = 16'h0808;
    char_rom[7][8]  = 16'h0808;
    char_rom[7][9]  = 16'h1010;
    char_rom[7][10] = 16'h1010;
    char_rom[7][11] = 16'h1010;
    char_rom[7][12] = 16'h1010;
    char_rom[7][13] = 16'h0000;
    char_rom[7][14] = 16'h0000;
    char_rom[7][15] = 16'h0000;
    
    // 数字8
    char_rom[8][0]  = 16'h0000;
    char_rom[8][1]  = 16'h0000;
    char_rom[8][2]  = 16'h0000;
    char_rom[8][3]  = 16'h3C3C;
    char_rom[8][4]  = 16'h4242;
    char_rom[8][5]  = 16'h4242;
    char_rom[8][6]  = 16'h4242;
    char_rom[8][7]  = 16'h2424;
    char_rom[8][8]  = 16'h1818;
    char_rom[8][9]  = 16'h2424;
    char_rom[8][10] = 16'h4242;
    char_rom[8][11] = 16'h4242;
    char_rom[8][12] = 16'h3C3C;
    char_rom[8][13] = 16'h0000;
    char_rom[8][14] = 16'h0000;
    char_rom[8][15] = 16'h0000;
    
    // 数字9
    char_rom[9][0]  = 16'h0000;
    char_rom[9][1]  = 16'h0000;
    char_rom[9][2]  = 16'h0000;
    char_rom[9][3]  = 16'h3838;
    char_rom[9][4]  = 16'h4444;
    char_rom[9][5]  = 16'h4242;
    char_rom[9][6]  = 16'h4242;
    char_rom[9][7]  = 16'h4242;
    char_rom[9][8]  = 16'h4646;
    char_rom[9][9]  = 16'h3A3A;
    char_rom[9][10] = 16'h0202;
    char_rom[9][11] = 16'h0202;
    char_rom[9][12] = 16'h2424;
    char_rom[9][13] = 16'h1818;
    char_rom[9][14] = 16'h0000;
    char_rom[9][15] = 16'h0000;
end

// HREF下降沿检测
reg pre_href;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) pre_href <= 0;
    else pre_href <= pre_frame_href;
end
wire href_falling = pre_href & ~pre_frame_href;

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

// 字符位置计算
wire [10:0] char_start_h;
wire [9:0]  char_start_v;
assign char_start_h = (plate_boarder_left + plate_boarder_right - TOTAL_CHAR_WIDTH) / 2; // 水平居中
assign char_start_v = (plate_boarder_up >= CHAR_H_ZOOM) ? (plate_boarder_up - CHAR_H_ZOOM) : 0; // 框上方

// 字符区域判断
wire in_char_area;
assign in_char_area = (row_cnt >= char_start_v) && 
                      (row_cnt < char_start_v + CHAR_H_ZOOM) &&
                      (col_cnt >= char_start_h) && 
                      (col_cnt < char_start_h + TOTAL_CHAR_WIDTH);

// 计算当前字符位置
wire is_first_char = (col_cnt - char_start_h) < CHAR_W_ZOOM;
wire [3:0] current_digit = is_first_char ? ten : unit;

// 计算原始点阵坐标
wire [3:0] char_x_origin = is_first_char ? 
                          ((col_cnt - char_start_h) / ZOOM_FACTOR) :
                          ((col_cnt - char_start_h - CHAR_W_ZOOM) / ZOOM_FACTOR);
wire [3:0] char_y_origin = (row_cnt - char_start_v) / ZOOM_FACTOR;

// 字符像素点判断
wire char_pixel;
assign char_pixel = in_char_area ? char_rom[current_digit][char_y_origin][15 - char_x_origin] : 1'b0;

// 延迟逻辑
reg in_char_area_dly [0:2];
reg char_pixel_dly [0:2];
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        in_char_area_dly[0] <= 0; in_char_area_dly[1] <= 0; in_char_area_dly[2] <= 0;
        char_pixel_dly[0] <= 0; char_pixel_dly[1] <= 0; char_pixel_dly[2] <= 0;
    end else begin
        in_char_area_dly[0] <= in_char_area; 
        in_char_area_dly[1] <= in_char_area_dly[0];
        in_char_area_dly[2] <= in_char_area_dly[1];
        
        char_pixel_dly[0] <= char_pixel;
        char_pixel_dly[1] <= char_pixel_dly[0];
        char_pixel_dly[2] <= char_pixel_dly[1];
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

// 字符显示逻辑
assign post_rgb = (in_char_area_dly[2] && char_pixel_dly[2]) ? 
                  CHAR_COLOR : rgb_dly[2];

endmodule