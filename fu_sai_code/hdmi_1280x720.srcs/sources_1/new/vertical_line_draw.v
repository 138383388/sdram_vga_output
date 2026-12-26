`timescale 1ns/1ns

module vertical_line_draw #(
    parameter BOX_COLOR  = 16'hF800,   // RGB565红色
    parameter IMG_WIDTH  = 1280,        // 图像宽度
    parameter IMG_HEIGHT = 720       // 图像高度
)(
    input               clk,           // 像素时钟
    input               rst_n,         // 异步复位（低有效）
    // 输入视频信号
    input               i_vsync,       // 输入场同步
    input               i_hsync,       // 输入行同步
    input               i_clken,       // 输入像素使能
    input       [7:0]  i_data,        // 输入RGB565数据
    // 竖线坐标输入（4组左/右边沿）
    input       [39:0]  vertical_left, // 左边界坐标 [39:30]=第4列, [29:20]=第3列, [19:10]=第2列, [9:0]=第1列
    input       [39:0]  vertical_right,// 右边界坐标（格式同上）
    // 输出视频信号
    output reg          o_vsync,       // 输出场同步
    output reg          o_hsync,       // 输出行同步
    output reg          o_clken,       // 输出像素使能
    output reg  [7:0]  o_data         // 输出RGB565数据
);

//-------------------------------------------------------
// X坐标计数器
reg [10:0] x_cnt;  // 支持最大2048像素宽度

// 行同步下降沿检测
reg i_hsync_r;
wire i_hsync_neg = ~i_hsync && i_hsync_r;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        i_hsync_r <= 1'b0;
        x_cnt <= 11'd0;
    end else begin
        i_hsync_r <= i_hsync;
        x_cnt <= i_hsync_neg ? 11'd0 : (i_clken ? x_cnt + 1'b1 : x_cnt);
    end
end

//-------------------------------------------------------
// 坐标解码与条件判断
wire [9:0] left1  = vertical_left[9:0];
wire [9:0] right1 = vertical_right[9:0];
wire [9:0] left2  = vertical_left[19:10];
wire [9:0] right2 = vertical_right[19:10];
wire [9:0] left3  = vertical_left[29:20];
wire [9:0] right3 = vertical_right[29:20];
wire [9:0] left4  = vertical_left[39:30];
wire [9:0] right4 = vertical_right[39:30];

// 检查当前X坐标是否在任意竖线区域内
wire draw_line1 = (x_cnt >= left1) && (x_cnt <= right1);
wire draw_line2 = (x_cnt >= left2) && (x_cnt <= right2);
wire draw_line3 = (x_cnt >= left3) && (x_cnt <= right3);
wire draw_line4 = (x_cnt >= left4) && (x_cnt <= right4);
wire draw_red   = draw_line1 | draw_line2 | draw_line3 | draw_line4;

//-------------------------------------------------------
// 输出逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        o_vsync <= 1'b0;
        o_hsync <= 1'b0;
        o_clken <= 1'b0;
        o_data  <= 8'd0;
    end else begin
        o_vsync <= i_vsync;    // 直通同步信号
        o_hsync <= i_hsync;
        o_clken <= i_clken;
        o_data  <= draw_red ? BOX_COLOR : i_data;  // 绘制红色或透传
    end
end

endmodule