`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//// 多目标检测器 - 支持最多8个物体框
// Vivado兼容版（端口打平展开）

module detect_xy#(
    parameter CW = 12  // 坐标位宽
)(
    input         clk,
    input         rst_n,
    input         i_vsync,
    input         i_hsync,
    input         i_clken,
    input  [15:0] i_binary_data,  // 输入二值化数据（0或24'hffffff）

    // 输出，每个目标一组坐标和valid信号
    output reg [CW-1:0] x_min0, x_max0, y_min0, y_max0, valid0,
    output reg [CW-1:0] x_min1, x_max1, y_min1, y_max1, valid1,
    output reg [CW-1:0] x_min2, x_max2, y_min2, y_max2, valid2,
    output reg [CW-1:0] x_min3, x_max3, y_min3, y_max3, valid3,
    output reg [CW-1:0] x_min4, x_max4, y_min4, y_max4, valid4,
    output reg [CW-1:0] x_min5, x_max5, y_min5, y_max5, valid5,
    output reg [CW-1:0] x_min6, x_max6, y_min6, y_max6, valid6,
    output reg [CW-1:0] x_min7, x_max7, y_min7, y_max7, valid7,

    output reg         frame_done  // 帧完成信号
);

//----------------------------------------------
// 内部寄存器（打平成组）
reg [CW-1:0] x_cnt, y_cnt; // 当前像素坐标

reg detecting;             // 正在检测某个物体
reg [2:0] obj_idx;          // 当前检测的是第几个物体 (0~7)

reg [CW-1:0] x_min [0:7];
reg [CW-1:0] x_max [0:7];
reg [CW-1:0] y_min [0:7];
reg [CW-1:0] y_max [0:7];
reg         valid [0:7];

reg i_vsync_r;
wire i_vsync_neg;

//----------------------------------------------
// vsync下降沿检测
always @(posedge clk or negedge rst_n) begin
    if(~rst_n)
        i_vsync_r <= 1'b0;
    else
        i_vsync_r <= i_vsync;
end

assign i_vsync_neg = ~i_vsync & i_vsync_r;

//----------------------------------------------
// x_cnt, y_cnt计数
always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        x_cnt <= 0;
        y_cnt <= 0;
    end else if(i_vsync_neg) begin
        x_cnt <= 0;
        y_cnt <= 0;
    end else if(i_clken) begin
        if(i_hsync)
            x_cnt <= x_cnt + 1'b1;
        else begin
            x_cnt <= 0;
            y_cnt <= y_cnt + 1'b1;
        end
    end
end

//----------------------------------------------
// 多目标检测逻辑
always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        integer i;
        for(i=0; i<8; i=i+1) begin
            x_min[i] <= {CW{1'b1}};
            x_max[i] <= 0;
            y_min[i] <= {CW{1'b1}};
            y_max[i] <= 0;
            valid[i] <= 1'b0;
        end
        detecting <= 1'b0;
        obj_idx <= 0;
        frame_done <= 1'b0;
    end else begin
        frame_done <= 1'b0; // 默认不拉高

        if(i_vsync_neg) begin
            frame_done <= 1'b1; // 帧结束，拉一拍frame_done
            detecting <= 1'b0;  // 结束检测
            obj_idx <= 0;       // 下一帧从0开始
        end else if(i_clken) begin
            if(i_binary_data == 16'hffffff) begin
                // 有白点，物体区域
                if(~detecting) begin
                    // 切换到检测新物体
                    detecting <= 1'b1;
                    if(obj_idx < 7) begin
                        obj_idx <= obj_idx + 1'b1;
                    end
                end

                // 更新当前物体的边界
                if(x_cnt < x_min[obj_idx]) x_min[obj_idx] <= x_cnt;
                if(x_cnt > x_max[obj_idx]) x_max[obj_idx] <= x_cnt;
                if(y_cnt < y_min[obj_idx]) y_min[obj_idx] <= y_cnt;
                if(y_cnt > y_max[obj_idx]) y_max[obj_idx] <= y_cnt;

                valid[obj_idx] <= 1'b1; // 只要有白点，置valid
            end else begin
                // 黑色背景
                detecting <= 1'b0; // 等待新的物体
            end
        end
    end
end

//----------------------------------------------
// 将内部数组展开到端口输出
always @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        {x_min0,x_max0,y_min0,y_max0,valid0} <= 0;
        {x_min1,x_max1,y_min1,y_max1,valid1} <= 0;
        {x_min2,x_max2,y_min2,y_max2,valid2} <= 0;
        {x_min3,x_max3,y_min3,y_max3,valid3} <= 0;
        {x_min4,x_max4,y_min4,y_max4,valid4} <= 0;
        {x_min5,x_max5,y_min5,y_max5,valid5} <= 0;
        {x_min6,x_max6,y_min6,y_max6,valid6} <= 0;
        {x_min7,x_max7,y_min7,y_max7,valid7} <= 0;
    end else begin
        x_min0 <= x_min[0]; x_max0 <= x_max[0]; y_min0 <= y_min[0]; y_max0 <= y_max[0]; valid0 <= valid[0];
        x_min1 <= x_min[1]; x_max1 <= x_max[1]; y_min1 <= y_min[1]; y_max1 <= y_max[1]; valid1 <= valid[1];
        x_min2 <= x_min[2]; x_max2 <= x_max[2]; y_min2 <= y_min[2]; y_max2 <= y_max[2]; valid2 <= valid[2];
        x_min3 <= x_min[3]; x_max3 <= x_max[3]; y_min3 <= y_min[3]; y_max3 <= y_max[3]; valid3 <= valid[3];
        x_min4 <= x_min[4]; x_max4 <= x_max[4]; y_min4 <= y_min[4]; y_max4 <= y_max[4]; valid4 <= valid[4];
        x_min5 <= x_min[5]; x_max5 <= x_max[5]; y_min5 <= y_min[5]; y_max5 <= y_max[5]; valid5 <= valid[5];
        x_min6 <= x_min[6]; x_max6 <= x_max[6]; y_min6 <= y_min[6]; y_max6 <= y_max[6]; valid6 <= valid[6];
        x_min7 <= x_min[7]; x_max7 <= x_max[7]; y_min7 <= y_min[7]; y_max7 <= y_max[7]; valid7 <= valid[7];
    end
end

endmodule


