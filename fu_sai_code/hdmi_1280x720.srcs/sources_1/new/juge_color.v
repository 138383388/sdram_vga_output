//`timescale 1 ps/ 1 ps
//
//
//module juge_color(
//    input               clk                          ,
//    input               rst_n                    ,
//    input               pre_frame_vsync              ,
//    input               pre_frame_href                ,
//    input               pre_frame_de             ,
//    input [8:0]          hsv_h                    ,
//    input [8:0]          hsv_s                    ,
//    input [7:0]          hsv_v                           ,
//    input    [9:0]      plate_boarder_up         ,        // 目标框上边界
//    input    [9:0]      plate_boarder_down         ,      // 目标框下边界
//    input    [10:0]     plate_boarder_left         ,      // 目标框左边界
//    input    [10:0]     plate_boarder_right          ,     // 目标框右边界
//    output              post_frame_vsync                  ,
//    output              post_frame_href                ,
//    output              post_frame_de                 ,   
//	output             exist_flag_red                        ,////如果边框内颜色主要为红色，则exist_flag_red=1
//    output             exist_flag_blue                  ,////如果边框内颜色主要为蓝色，则exist_flag_blue=1
//    output             exist_flag_green                 ////如果边框内颜色主要为绿色，则exist_flag_green=1
//);
//////检测逻辑，根据输出的坐标，检测坐标内的
//
//
//endmodule


`timescale 1 ps/ 1 ps

module juge_color(
    input               clk                   ,
    input               rst_n                  ,
    input               pre_frame_vsync         ,
    input               pre_frame_href         ,
    input               pre_frame_de          ,
    input [8:0]         hsv_h                 ,          // 色相 (0-360)
    input [8:0]         hsv_s                 ,          // 饱和度 (0-255)
    input [7:0]         hsv_v                 ,          // 明度 (0-255)
    input    [9:0]      plate_boarder_up      ,        // 目标框上边界
    input    [9:0]      plate_boarder_down    ,      // 目标框下边界
    input    [10:0]     plate_boarder_left     ,      // 目标框左边界
    input    [10:0]     plate_boarder_right    ,     // 目标框右边界
    output              post_frame_vsync      ,
    output              post_frame_href      ,
    output              post_frame_de        ,
    output              exist_flag_red       ,         // 目标框内主要为红色
    output              exist_flag_blue      ,        // 目标框内主要为蓝色
    output              exist_flag_green        // 目标框内主要为绿色
);

// 分辨率时序参数
parameter H_VALID   = 12'd1280; // 行有效数据
parameter V_VALID   = 12'd720;  // 场有效数据

// 颜色检测阈值
parameter S_THRESHOLD = 8'd100;  // 饱和度阈值
parameter V_THRESHOLD = 8'd50;   // 明度阈值

// 行/列计数器
reg [10:0] row_cnt;  // 0-719 (720行)
reg [10:0] col_cnt;  // 0-1279 (1280列)

// 颜色计数器
reg [15:0] red_count;
reg [15:0] blue_count;
reg [15:0] green_count;
reg [15:0] other_count;

// 帧结束标志
reg frame_end;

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

// 目标框内判断
wire in_target_area;
assign in_target_area = (row_cnt >= plate_boarder_up) && 
                       (row_cnt <= plate_boarder_down) &&
                       (col_cnt >= plate_boarder_left) && 
                       (col_cnt <= plate_boarder_right);

// 颜色检测逻辑
wire is_red, is_blue, is_green;

// 红色检测: H在0-20或310-360度范围
assign is_red = in_target_area && pre_frame_de && 
               ((hsv_h < 9'd20) || (hsv_h > 9'd320)) && 
               (hsv_s > S_THRESHOLD) && 
               (hsv_v > V_THRESHOLD);

// 蓝色检测: H在200-260度范围
assign is_blue = in_target_area && pre_frame_de && 
                (hsv_h >= 9'd200) && (hsv_h <= 9'd260) && 
                (hsv_s > S_THRESHOLD) && 
                (hsv_v > V_THRESHOLD);

// 绿色检测: H在70-160度范围
assign is_green = in_target_area && pre_frame_de && 
                 (hsv_h >= 9'd70) && (hsv_h <= 9'd160) && 
                 (hsv_s > S_THRESHOLD) && 
                 (hsv_v > V_THRESHOLD);

// 颜色计数器
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        red_count <= 0;
        blue_count <= 0;
        green_count <= 0;
        other_count <= 0;
    end else begin
        if (pre_frame_vsync) begin
            // 帧开始时重置计数器
            red_count <= 0;
            blue_count <= 0;
            green_count <= 0;
            other_count <= 0;
        end else if (pre_frame_de && in_target_area) begin
            // 在目标区域内计数
            if (is_red) red_count <= red_count + 1;
            else if (is_blue) blue_count <= blue_count + 1;
            else if (is_green) green_count <= green_count + 1;
            else other_count <= other_count + 1;
        end
    end
end

// 帧结束检测
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        frame_end <= 0;
    end else begin
        // 检测VSYNC上升沿作为帧结束标志
        frame_end <= pre_frame_vsync;
    end
end

// 颜色标志输出
reg exist_flag_red_reg, exist_flag_blue_reg, exist_flag_green_reg;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        exist_flag_red_reg <= 0;
        exist_flag_blue_reg <= 0;
        exist_flag_green_reg <= 0;
    end else if (frame_end) begin
        // 在帧结束时确定主要颜色
        exist_flag_red_reg <= (red_count > blue_count) && (red_count > green_count) && (red_count > other_count);
        exist_flag_blue_reg <= (blue_count > red_count) && (blue_count > green_count) && (blue_count > other_count);
        exist_flag_green_reg <= (green_count > red_count) && (green_count > blue_count) && (green_count > other_count);
    end
end

assign exist_flag_red = exist_flag_red_reg;
assign exist_flag_blue = exist_flag_blue_reg;
assign exist_flag_green = exist_flag_green_reg;

// 视频信号延迟（保持时序对齐）
reg [2:0] vsync_dly, href_dly, de_dly;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        vsync_dly <= 0;
        href_dly <= 0;
        de_dly <= 0;
    end else begin
        vsync_dly <= {vsync_dly[1:0], pre_frame_vsync};
        href_dly <= {href_dly[1:0], pre_frame_href};
        de_dly <= {de_dly[1:0], pre_frame_de};
    end
end

// 输出信号
assign post_frame_vsync = vsync_dly[2];
assign post_frame_href = href_dly[2];
assign post_frame_de = de_dly[2];

endmodule

