`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
module multi_box_draw#(
    parameter DW = 24, // 图像数据位宽
    parameter CW = 12  // 坐标位宽
)(
    input              clk,
    input              rst_n,

    input              i_vsync,
    input              i_hsync,
    input              i_clken,
    input  [DW-1:0]    i_rgb_data, // 原图

    // 8个目标的bbox参数
    input [CW-1:0]     x_min0, x_max0, y_min0, y_max0,
    input [CW-1:0]     x_min1, x_max1, y_min1, y_max1,
    input [CW-1:0]     x_min2, x_max2, y_min2, y_max2,
    input [CW-1:0]     x_min3, x_max3, y_min3, y_max3,
    input [CW-1:0]     x_min4, x_max4, y_min4, y_max4,
    input [CW-1:0]     x_min5, x_max5, y_min5, y_max5,
    input [CW-1:0]     x_min6, x_max6, y_min6, y_max6,
    input [CW-1:0]     x_min7, x_max7, y_min7, y_max7,
    input              valid0, valid1, valid2, valid3,
    input              valid4, valid5, valid6, valid7,

    output             o_vsync,
    output             o_hsync,
    output             o_clken,
    output [DW-1:0]    o_rgb_data // 叠加后的输出图
);

//----------------------------------------------
// 8个make_box实例
wire [DW-1:0] box0_data, box1_data, box2_data, box3_data;
wire [DW-1:0] box4_data, box5_data, box6_data, box7_data;

make_box u_box0(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(i_rgb_data),
    .i_x_min(x_min0), .i_x_max(x_max0), .i_y_min(y_min0), .i_y_max(y_max0),
    .i_valid(valid0),
    .o_rgb_data(box0_data)
);

make_box u_box1(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(box0_data),
    .i_x_min(x_min1), .i_x_max(x_max1), .i_y_min(y_min1), .i_y_max(y_max1),
    .i_valid(valid1),
    .o_rgb_data(box1_data)
);

make_box u_box2(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(box1_data),
    .i_x_min(x_min2), .i_x_max(x_max2), .i_y_min(y_min2), .i_y_max(y_max2),
    .i_valid(valid2),
    .o_rgb_data(box2_data)
);

make_box u_box3(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(box2_data),
    .i_x_min(x_min3), .i_x_max(x_max3), .i_y_min(y_min3), .i_y_max(y_max3),
    .i_valid(valid3),
    .o_rgb_data(box3_data)
);

make_box u_box4(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(box3_data),
    .i_x_min(x_min4), .i_x_max(x_max4), .i_y_min(y_min4), .i_y_max(y_max4),
    .i_valid(valid4),
    .o_rgb_data(box4_data)
);

make_box u_box5(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(box4_data),
    .i_x_min(x_min5), .i_x_max(x_max5), .i_y_min(y_min5), .i_y_max(y_max5),
    .i_valid(valid5),
    .o_rgb_data(box5_data)
);

make_box u_box6(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(box5_data),
    .i_x_min(x_min6), .i_x_max(x_max6), .i_y_min(y_min6), .i_y_max(y_max6),
    .i_valid(valid6),
    .o_rgb_data(box6_data)
);

make_box u_box7(
    .clk(clk), .rst_n(rst_n),
    .i_vsync(i_vsync), .i_hsync(i_hsync), .i_clken(i_clken),
    .i_rgb_data(box6_data),
    .i_x_min(x_min7), .i_x_max(x_max7), .i_y_min(y_min7), .i_y_max(y_max7),
    .i_valid(valid7),
    .o_rgb_data(box7_data)
);

//----------------------------------------------
// 输出最后一层
assign o_vsync    = i_vsync;
assign o_hsync    = i_hsync;
assign o_clken    = i_clken;
assign o_rgb_data = box7_data;

endmodule

