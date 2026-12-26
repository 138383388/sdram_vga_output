module make_box #(
    parameter BOX_COLOR  = 16'hF800,   // 包围盒颜色（RGB565红色）
    parameter CW         = 10          // 每个坐标的位宽（默认10位）
)(
    input               clk,
    input               rst_n,
    input               i_vsync,
    input               i_hsync,
    input               i_clken,
    input      [15:0]   i_data,     // 输入16位数据（RGB565）
    
    // 物体1坐标
    input [CW-1:0]      obj1_x_min, 
    input [CW-1:0]      obj1_x_max,
    input [CW-1:0]      obj1_y_min,
    input [CW-1:0]      obj1_y_max,
    
    // 物体2坐标
    input [CW-1:0]      obj2_x_min,
    input [CW-1:0]      obj2_x_max,
    input [CW-1:0]      obj2_y_min,
    input [CW-1:0]      obj2_y_max,
    
    // 物体3坐标
    input [CW-1:0]      obj3_x_min,
    input [CW-1:0]      obj3_x_max,
    input [CW-1:0]      obj3_y_min,
    input [CW-1:0]      obj3_y_max,
    
    // 物体4坐标
    input [CW-1:0]      obj4_x_min,
    input [CW-1:0]      obj4_x_max,
    input [CW-1:0]      obj4_y_min,
    input [CW-1:0]      obj4_y_max,
    
    output reg          o_vsync,
    output reg          o_hsync,
    output reg          o_clken,
    output reg [15:0]   o_data     // 输出16位数据
);

//------------------------ 坐标计数器 ------------------------//
reg [CW-1:0] x_cnt, y_cnt;
reg i_vsync_r, i_hsync_r;

// 同步信号边沿检测
wire i_vsync_neg = ~i_vsync && i_vsync_r;
wire i_hsync_neg = ~i_hsync && i_hsync_r;

// 同步信号打拍
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        i_vsync_r <= 1'b0;
        i_hsync_r <= 1'b0;
    end else begin
        i_vsync_r <= i_vsync;
        i_hsync_r <= i_hsync;
    end
end

// 坐标计数器逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        x_cnt <= 'd0;
        y_cnt <= 'd0;
    end else if (i_vsync_neg) begin
        x_cnt <= 'd0;
        y_cnt <= 'd0;
    end else begin
        x_cnt <= i_hsync_neg ? 'd0 : (i_clken ? x_cnt + 1'b1 : x_cnt);
        y_cnt <= i_hsync_neg ? y_cnt + 1'b1 : y_cnt;
    end
end

//------------------------ 包围盒绘制逻辑 ------------------------//
wire draw_box1, draw_box2, draw_box3, draw_box4;

// 物体1绘制条件
assign draw_box1 = 
    // 垂直边框（左右）
    (((x_cnt + 3 >= obj1_x_min && x_cnt <= obj1_x_min) || 
      (x_cnt <= obj1_x_max + 3 && x_cnt >= obj1_x_max)) && 
     (y_cnt + 3 >= obj1_y_min && y_cnt <= obj1_y_max + 3)) || 
    // 水平边框（上下）
    (((y_cnt + 3 >= obj1_y_min && y_cnt <= obj1_y_min) || 
      (y_cnt <= obj1_y_max + 3 && y_cnt >= obj1_y_max)) && 
     (x_cnt + 3 >= obj1_x_min && x_cnt <= obj1_x_max + 3));

// 物体2绘制条件（结构同物体1）
assign draw_box2 = 
    (((x_cnt + 3 >= obj2_x_min && x_cnt <= obj2_x_min) || 
      (x_cnt <= obj2_x_max + 3 && x_cnt >= obj2_x_max)) && 
     (y_cnt + 3 >= obj2_y_min && y_cnt <= obj2_y_max + 3)) || 
    (((y_cnt + 3 >= obj2_y_min && y_cnt <= obj2_y_min) || 
      (y_cnt <= obj2_y_max + 3 && y_cnt >= obj2_y_max)) && 
     (x_cnt + 3 >= obj2_x_min && x_cnt <= obj2_x_max + 3));

// 物体3绘制条件（结构同物体1）
assign draw_box3 = 
    (((x_cnt + 3 >= obj3_x_min && x_cnt <= obj3_x_min) || 
      (x_cnt <= obj3_x_max + 3 && x_cnt >= obj3_x_max)) && 
     (y_cnt + 3 >= obj3_y_min && y_cnt <= obj3_y_max + 3)) || 
    (((y_cnt + 3 >= obj3_y_min && y_cnt <= obj3_y_min) || 
      (y_cnt <= obj3_y_max + 3 && y_cnt >= obj3_y_max)) && 
     (x_cnt + 3 >= obj3_x_min && x_cnt <= obj3_x_max + 3));

// 物体4绘制条件（结构同物体1）
assign draw_box4 = 
    (((x_cnt + 3 >= obj4_x_min && x_cnt <= obj4_x_min) || 
      (x_cnt <= obj4_x_max + 3 && x_cnt >= obj4_x_max)) && 
     (y_cnt + 3 >= obj4_y_min && y_cnt <= obj4_y_max + 3)) || 
    (((y_cnt + 3 >= obj4_y_min && y_cnt <= obj4_y_min) || 
      (y_cnt <= obj4_y_max + 3 && y_cnt >= obj4_y_max)) && 
     (x_cnt + 3 >= obj4_x_min && x_cnt <= obj4_x_max + 3));

// 输出数据逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        o_vsync <= 1'b0 ;
        o_hsync <= 1'b0 ;
        o_clken <= 1'b0 ;
        o_data  <= 'd0  ;
    end else begin
        o_vsync <= i_vsync;
        o_hsync <= i_hsync;
        o_clken <= i_clken;
        
        // 任意物体满足绘制条件时显示包围盒
        o_data <= (draw_box1 | draw_box2 | draw_box3 | draw_box4) ? 
                 BOX_COLOR : i_data;
    end
end

endmodule