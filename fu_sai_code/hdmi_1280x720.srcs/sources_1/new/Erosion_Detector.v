`timescale 1ns/1ns
module Erosion_Detector

(
    // 全局时钟与复位
    input               clk,                // 像素时钟
    input               rst_n,              // 异步复位（低有效）

    // 输入图像接口
    input               per_frame_vsync,    // 输入场同步
    input               per_frame_href,     // 输入行有效
    input               per_frame_clken,    // 输入像素使能
    input       [7:0]   per_img_Y,          // 输入8位灰度像素

    // 输出图像接口
    output              post_frame_vsync,   // 输出场同步
    output              post_frame_href,    // 输出行有效
    output              post_frame_clken,   // 输出像素使能
    output      [7:0]   post_img_Y          // 输出腐蚀后像素
);

//----------------------------------------------------
// 生成8位3x3矩阵
wire            matrix_frame_vsync;
wire            matrix_frame_href;
wire            matrix_frame_clken;
wire    [7:0]   matrix_p11, matrix_p12, matrix_p13;
wire    [7:0]   matrix_p21, matrix_p22, matrix_p23;
wire    [7:0]   matrix_p31, matrix_p32, matrix_p33;

vip_matrix_generate_3x3_8bit   // 注意此处替换为8位矩阵生成模块

 u_matrix_3x3 (
    .clk                (clk),
    .rst_n              (rst_n),
    .pre_frame_vsync   (per_frame_vsync),
    .pre_frame_href    (per_frame_href),
    .pre_frame_clken   (per_frame_clken),
    .pre_img_y         (per_img_Y),          // 8位输入
    .matrix_frame_vsync  (matrix_frame_vsync),
    .matrix_frame_href  (matrix_frame_href),
    .matrix_frame_clken (matrix_frame_clken),
    .matrix_p11         (matrix_p11),
    .matrix_p12         (matrix_p12),
    .matrix_p13         (matrix_p13),
    .matrix_p21         (matrix_p21),
    .matrix_p22         (matrix_p22),
    .matrix_p23         (matrix_p23),
    .matrix_p31         (matrix_p31),
    .matrix_p32         (matrix_p32),
    .matrix_p33         (matrix_p33)
);

//----------------------------------------------------
// 腐蚀算法实现（取3x3窗口最小值）
reg [7:0] min_stage1, min_stage2, min_stage3;

// 第一级：行最小值
always @(posedge clk) begin
    min_stage1 <= (matrix_p11 < matrix_p12) ? 
                 ((matrix_p11 < matrix_p13) ? matrix_p11 : matrix_p13) : 
                 ((matrix_p12 < matrix_p13) ? matrix_p12 : matrix_p13);
    min_stage2 <= (matrix_p21 < matrix_p22) ? 
                 ((matrix_p21 < matrix_p23) ? matrix_p21 : matrix_p23) : 
                 ((matrix_p22 < matrix_p23) ? matrix_p22 : matrix_p23);
    min_stage3 <= (matrix_p31 < matrix_p32) ? 
                 ((matrix_p31 < matrix_p33) ? matrix_p31 : matrix_p33) : 
                 ((matrix_p32 < matrix_p33) ? matrix_p32 : matrix_p33);
end

// 第二级：列最小值
reg [7:0] min_col1, min_col2;
always @(posedge clk) begin
    min_col1 <= (min_stage1 < min_stage2) ? min_stage1 : min_stage2;
    min_col2 <= min_stage3; // 最后一行直接传递
end

// 第三级：最终最小值
reg [7:0] erosion_result;
always @(posedge clk) begin
    erosion_result <= (min_col1 < min_col2) ? min_col1 : min_col2;
end

//----------------------------------------------------
// 同步信号延迟（匹配3级流水线）
reg [2:0] vsync_dly, href_dly, clken_dly;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        vsync_dly <= 3'b0;
        href_dly  <= 3'b0;
        clken_dly <= 3'b0;
    end else begin
        vsync_dly <= {vsync_dly[1:0], matrix_frame_vsync};
        href_dly  <= {href_dly[1:0],  matrix_frame_href};
        clken_dly <= {clken_dly[1:0], matrix_frame_clken};
    end
end

assign post_frame_vsync = vsync_dly[2];
assign post_frame_href  = href_dly[2];
assign post_frame_clken = clken_dly[2];
assign post_img_Y       = (post_frame_href) ? erosion_result : 8'h0;

endmodule