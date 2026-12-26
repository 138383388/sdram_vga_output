module RGB_to_hsv(
    input           clk     ,
    input           reset_n ,
    
    input           vs      ,
    input           hs      ,
    input           de      ,
    input [7:0]     rgb_r   ,
    input [7:0]     rgb_g   ,
    input [7:0]     rgb_b   , 
    
    // 新增输入原图RGB565
    input [15:0]    pre_RGB,
    input [15:0]    gray_data,
    
    // 新增output
    output [15:0]   hsv_data,
    output reg [15:0] face_data,
    
    // 新增color_counter
    output reg [11:0] red_counter,
    output reg [11:0] green_counter,
    output reg [11:0] yellow_counter,
    output reg [11:0] pink_counter,
    output reg [11:0] purple_counter,
    output reg [11:0] blue_counter,
    
    output          hsv_vs  ,
    output          hsv_hs  ,
    output          hsv_de  ,    
    output [8:0]    hsv_h   ,
    output [8:0]    hsv_s   ,
    output [7:0]    hsv_v   
);

// RGB分量寄存器
reg [7:0]   max;
reg [7:0]   min;
reg [13:0]  rgb_r_r;
reg [13:0]  rgb_g_r;
reg [13:0]  rgb_b_r;

// 第二级RGB分量寄存器
reg [13:0]  rgb_r_r2;
reg [13:0]  rgb_g_r2;
reg [13:0]  rgb_b_r2;
reg [7:0]   max_r;

// 中间计算结果
wire [7:0]  max_min;
assign max_min = max - min;

reg [7:0]  max_min_r;

// HSV计算相关
wire [13:0] max60;
assign max60 = max*60;

wire [13:0] g_b;
wire [13:0] b_r;
wire [13:0] r_g;

assign g_b = (rgb_g_r>=rgb_b_r) ? (rgb_g_r-rgb_b_r) : (rgb_b_r-rgb_g_r);
assign b_r = (rgb_b_r>=rgb_r_r) ? (rgb_b_r-rgb_r_r) : (rgb_r_r-rgb_b_r);
assign r_g = (rgb_r_r>=rgb_g_r) ? (rgb_r_r-rgb_g_r) : (rgb_g_r-rgb_r_r);

// 修复1: 添加缺失的寄存器声明
reg [13:0] temp;
reg [13:0] hsv_h_r;  // 用于存储H值的中间计算结果
reg [15:0] hsv_s_r;  // 用于存储S值的中间计算结果
reg [7:0]  hsv_v_r;  // 用于存储V值的中间计算结果

// 修复2: 添加输出寄存器
reg [8:0] hsv_h_reg;  // 最终输出的H值寄存器
reg [8:0] hsv_s_reg;  // 最终输出的S值寄存器
reg [7:0] hsv_v_reg;  // 最终输出的V值寄存器

// 同步信号延迟
reg [6:0] vs_delay;
reg [6:0] hs_delay;
reg [6:0] de_delay;

// 颜色检测结果寄存器
reg [15:0] detected_rgb;
reg [15:0] detected_rgb_r1;
reg [15:0] detected_rgb_r2;
reg [15:0] detected_rgb_r3;
reg [15:0] detected_rgb_r4;
reg [15:0] detected_rgb_r5;
reg [15:0] detected_rgb_r6;


// 帧检测相关
reg [2:0] vsync_edge_detect;

// 常见颜色HSV范围定义
parameter RED_H_MIN = 0;
parameter RED_H_MAX = 15;
parameter RED_S_MIN = 100;
parameter RED_V_MIN = 100;

parameter ORANGE_H_MIN = 16;
parameter ORANGE_H_MAX = 45;
parameter ORANGE_S_MIN = 100;
parameter ORANGE_V_MIN = 100;

parameter YELLOW_H_MIN = 46;
parameter YELLOW_H_MAX = 75;
parameter YELLOW_S_MIN = 100;
parameter YELLOW_V_MIN = 100;

parameter GREEN_H_MIN = 76;
parameter GREEN_H_MAX = 165;
parameter GREEN_S_MIN = 100;
parameter GREEN_V_MIN = 100;

parameter CYAN_H_MIN = 166;
parameter CYAN_H_MAX = 195;
parameter CYAN_S_MIN = 100;
parameter CYAN_V_MIN = 100;

parameter BLUE_H_MIN = 196;
parameter BLUE_H_MAX = 270;
parameter BLUE_S_MIN = 100;
parameter BLUE_V_MIN = 100;

parameter PURPLE_H_MIN = 271;
parameter PURPLE_H_MAX = 295;
parameter PURPLE_S_MIN = 100;
parameter PURPLE_V_MIN = 100;

parameter PINK_H_MIN = 296;
parameter PINK_H_MAX = 359;
parameter PINK_S_MIN = 100;
parameter PINK_V_MIN = 100;

parameter WHITE_S_MAX = 50;
parameter WHITE_V_MIN = 200;

parameter BLACK_V_MAX = 50;

// RGB565颜色定义
parameter RGB_BLACK   = 16'h0000;
parameter RGB_WHITE   = 16'hFFFF;
parameter RGB_RED     = 16'hF800;
parameter RGB_ORANGE  = 16'hFC40;
parameter RGB_YELLOW  = 16'hFFE0;
parameter RGB_GREEN   = 16'h07E0;
parameter RGB_CYAN    = 16'h07FF;
parameter RGB_BLUE    = 16'h001F;
parameter RGB_PURPLE  = 16'hF81F;
parameter RGB_PINK    = 16'hFE19;

// RGB分量计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n) begin
        rgb_r_r <= 0;
        rgb_g_r <= 0;
        rgb_b_r <= 0;
    end else begin
        rgb_r_r <= 60*rgb_r;
        rgb_g_r <= 60*rgb_g;
        rgb_b_r <= 60*rgb_b;
    end
end

// 第二级RGB分量计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n) begin
        rgb_r_r2 <= 0;
        rgb_g_r2 <= 0;
        rgb_b_r2 <= 0;
    end else begin
        rgb_r_r2 <= rgb_r_r;
        rgb_g_r2 <= rgb_g_r;
        rgb_b_r2 <= rgb_b_r;
    end
end

// 最大值计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        max <= 0;
    else if((rgb_r>=rgb_b) && (rgb_r>=rgb_g))
        max <= rgb_r;
    else if((rgb_g>=rgb_b) && (rgb_g>=rgb_r))
        max <= rgb_g;
    else if((rgb_b>=rgb_r) && (rgb_b>=rgb_g))
        max <= rgb_b;
end

// 最小值计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        min <= 0;
    else if((rgb_r<=rgb_b) && (rgb_r<=rgb_g))
        min <= rgb_r;
    else if((rgb_g<=rgb_b) && (rgb_g<=rgb_r))
        min <= rgb_g;
    else if((rgb_b<=rgb_r) && (rgb_b<=rgb_g))
        min <= rgb_b;
end

// 最大最小差值计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        max_min_r <= 0;
    else
        max_min_r <= max_min;
end

// 临时计算结果
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        temp <= 0;
    else if(max_min != 0) begin
        if(rgb_r_r == max60)
            temp <= g_b / {6'b0, max_min};
        else if(rgb_g_r == max60)
            temp <= b_r / {6'b0, max_min};
        else if(rgb_b_r == max60)
            temp <= r_g / {6'b0, max_min};
    end
    else if(max_min == 0)
        temp <= 0;
end

// 最大值寄存器
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        max_r <= 0;
    else
        max_r <= max;
end

// H值计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        hsv_h_r <= 0;
    else if(max_r == 0)
        hsv_h_r <= 0;
    else if(rgb_r_r2 == 60*max_r)
        hsv_h_r <= (rgb_g_r2 >= rgb_b_r2) ? temp : (14'd360 - temp);
    else if(rgb_g_r2 == 60*max_r)
        hsv_h_r <= (rgb_b_r2 >= rgb_r_r2) ? (temp + 120) : (14'd120 - temp);
    else if(rgb_b_r2 == 60*max_r)
        hsv_h_r <= (rgb_r_r2 >= rgb_g_r2) ? (temp + 240) : (14'd240 - temp);
end

// S值计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        hsv_s_r <= 0;
    else if(max_r == 0)
        hsv_s_r <= 0;
    else
        hsv_s_r <= {max_min_r, 8'b0} / {8'b0, max_r};
end

// V值计算
always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        hsv_v_r <= 0;
    else
        hsv_v_r <= max_r;
end

// 同步信号延迟
always @(posedge clk or negedge reset_n) begin
    if(!reset_n) begin
        vs_delay <= 0;
        hs_delay <= 0;
        de_delay <= 0;
    end else begin
        vs_delay <= {vs_delay[6:0], vs};
        hs_delay <= {hs_delay[6:0], hs};
        de_delay <= {de_delay[6:0], de};
    end
end

// 帧检测
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        vsync_edge_detect <= 3'b000;
    end else begin
        vsync_edge_detect <= {vsync_edge_detect[1:0], vs_delay[0]};
    end
end

wire frame_start = (vsync_edge_detect[1] && !vsync_edge_detect[2]);
wire frame_end = (!vsync_edge_detect[1] && vsync_edge_detect[2]);

// 颜色检测逻辑
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        detected_rgb <= RGB_BLACK;
        face_data <= 16'h0000;
        red_counter <= 'd0;
        green_counter <= 'd0;
        yellow_counter <= 'd0;
        pink_counter <= 'd0;
        purple_counter <= 'd0;
        blue_counter <= 'd0;
    end
    else if (frame_end) begin
        red_counter <= 'd0;
        green_counter <= 'd0;
        yellow_counter <= 'd0;
        pink_counter <= 'd0;
        purple_counter <= 'd0;
        blue_counter <= 'd0;
    end
    else begin
        detected_rgb <= RGB_BLACK;
        face_data <= 16'h0000;
        
        // 红色检测
        if ((hsv_h_r >= RED_H_MIN && hsv_h_r <= RED_H_MAX) || 
            (hsv_h_r >= PINK_H_MIN && hsv_h_r <= PINK_H_MAX)) begin
            if (hsv_s_r >= RED_S_MIN && hsv_v_r >= RED_V_MIN) begin
                detected_rgb <= RGB_RED;
                face_data <= 16'hFFFF;
                red_counter <= red_counter + 1'd1;
            end
        end
        // 黄色检测
       else  if (hsv_h_r >= YELLOW_H_MIN && hsv_h_r <= YELLOW_H_MAX) begin
            if (hsv_s_r >= YELLOW_S_MIN && hsv_v_r >= YELLOW_V_MIN) begin
                detected_rgb <= RGB_YELLOW;
                face_data <= 16'hFFFF;
                yellow_counter <= yellow_counter + 1'd1;
            end
        end
        // 蓝色检测
        else if (hsv_h_r >= (BLUE_H_MIN-20) && hsv_h_r <= (BLUE_H_MAX+20)) begin
            if (hsv_s_r >= (BLUE_S_MIN-5) && hsv_v_r >= BLUE_V_MIN) begin
                detected_rgb <= RGB_BLUE;
                face_data <= 16'hFFFF;
                blue_counter <= blue_counter + 1'd1;
            end
        end
        // 青色检测
//        else if (hsv_h_r >= (CYAN_H_MIN-5) && hsv_h_r <= (CYAN_H_MAX+5)) begin
//            if (hsv_s_r >= (CYAN_S_MIN) && hsv_v_r >= CYAN_V_MIN) begin
//                detected_rgb <= RGB_CYAN;
//                face_data <= 16'hFFFF;
//            end
//        end
        // 绿色检测
        else if (hsv_h_r >= (GREEN_H_MIN-5) && hsv_h_r <= (GREEN_H_MAX+5)) begin
            if (hsv_s_r >= (GREEN_S_MIN-5) && hsv_v_r >= GREEN_V_MIN) begin
                detected_rgb <= RGB_GREEN;
                face_data <= 16'hFFFF;
                green_counter <= green_counter + 1'd1;
            end
        end
        else begin
            detected_rgb <= 16'h0000;
            face_data <= 'h0;
        end
    end
end

// 数据延迟流水线
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        detected_rgb_r1 <= 16'h0;
        detected_rgb_r2 <= 16'h0;
        detected_rgb_r3 <= 16'h0;
		detected_rgb_r4 <= 16'h0;
		detected_rgb_r5 <= 16'h0;
		detected_rgb_r6 <= 16'h0;
		
    end else begin
        detected_rgb_r1 <= detected_rgb;
        detected_rgb_r2 <= detected_rgb_r1;
        detected_rgb_r3 <= detected_rgb_r2;
		detected_rgb_r4 <= detected_rgb_r3;
		detected_rgb_r5 <= detected_rgb_r4;
		detected_rgb_r6 <= detected_rgb_r5;
		
    end
end

// HSV输出寄存器
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        hsv_h_reg <= 0;
        hsv_s_reg <= 0;
        hsv_v_reg <= 0;
    end else begin
        hsv_h_reg <= hsv_h_r[8:0];
        hsv_s_reg <= hsv_s_r[8:0];
        hsv_v_reg <= hsv_v_r;
    end
end

// 输出信号分配
assign hsv_vs = vs_delay[6];
assign hsv_hs = hs_delay[6];
assign hsv_de = de_delay[6];
assign hsv_h = hsv_h_reg;
assign hsv_s = hsv_s_reg;
assign hsv_v = hsv_v_reg;
assign hsv_data = detected_rgb_r6;

endmodule