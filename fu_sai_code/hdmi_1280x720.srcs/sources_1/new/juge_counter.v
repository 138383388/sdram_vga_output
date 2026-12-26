`timescale 1ns / 1ps

module juge_counter(
    input                clk,               // 时钟
    input                rst_n,             // 复位（低有效）
    
    input                per_frame_vsync,   // 输入场同步
    input                per_frame_href,     // 输入行同步
    input                per_frame_clken,    // 输入像素时钟使能
    input    [15:0]      per_frame_rgb,      // 输入RGB数据  

output    reg [15:0]         red_pix                          ,	
    
    output               post_frame_vsync,   // 输出场同步
    output               post_frame_href,     // 输出行同步
    output               post_frame_clken,    // 输出像素时钟使能
    output reg [15:0]    post_frame_rgb,     // 输出RGB数据
    output               exist_flag_red,     // 红色存在标志
    output               exist_flag_green,   // 绿色存在标志
    output               exist_flag_blue,    // 蓝色存在标志
    output               exist_flag_cyan  ,    // 青色存在标志
    output               exist_flag_yellow   // 黄色存在标志
);

// =========================================
// 参数定义
// =========================================
parameter THRESHOLD = 12'd50; // 最小像素数量阈值

// RGB565颜色定义（新增）
parameter RGB_BLACK   = 16'h0000;
parameter RGB_WHITE   = 16'hFFFF;
parameter RGB_RED     = 16'hF800;
parameter RGB_ORANGE  = 16'hFC40; // R:31, G:16, B:0
parameter RGB_YELLOW  = 16'hFFE0;
parameter RGB_GREEN   = 16'h07E0;
parameter RGB_CYAN    = 16'h07FF;
parameter RGB_BLUE    = 16'h001F;
parameter RGB_PURPLE  = 16'hF81F; // R:31, G:0, B:31
parameter RGB_PINK    = 16'hFE19; // R:31, G:12, B:25

// 颜色检测阈值
parameter COLOR_THRESHOLD = 10; // RGB值比较阈值

// =========================================
// 内部寄存器定义
// =========================================
reg [15:0] red_counter       ;    // 红色像素计数器
reg [15:0] green_counter   ;  // 绿色像素计数器
reg [15:0] blue_counter    ;   // 蓝色像素计数器
reg [15:0] yellow_counter   ; // 黄色像素计数器
reg [15:0] cyan_counter    ;   // 青色像素计数器

reg reg_exist_flag_red    ;    // 红色存在标志寄存器
reg reg_exist_flag_green  ;  // 绿色存在标志寄存器
reg reg_exist_flag_blue   ;   // 蓝色存在标志寄存器
reg reg_exist_flag_yellow  ; // 黄色存在标志寄存器
reg reg_exist_flag_cyan   ;   // 青色存在标志寄存器

// VSYNC边沿检测寄存器
reg [2:0] vsync_dly;

// =========================================
// VSYNC边沿检测（帧结束检测）
// =========================================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        vsync_dly <= 3'b000;
    end else begin
            vsync_dly <= {vsync_dly[1:0], per_frame_vsync};
    end
end

// 帧结束检测（VSYNC下降沿）
//wire frame_end = (per_frame_vsync && ~ vsync_dly[1]); //上升沿
wire frame_end = (vsync_dly[1] && !vsync_dly[2]);
// =========================================
// 颜色检测和计数逻辑
// =========================================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        red_counter    <= 16'd0;
        green_counter  <= 16'd0;
        blue_counter   <= 16'd0;
        yellow_counter <= 16'd0;
        cyan_counter   <= 16'd0;
    end
    // 帧结束时清零计数器
    else if (frame_end) begin
        red_counter    <= 16'd0;
        green_counter  <= 16'd0;
        blue_counter   <= 16'd0;
        yellow_counter <= 16'd0;
        cyan_counter   <= 16'd0;
    end
    // 像素有效时检测颜色
    else if (per_frame_clken) begin
        // 红色检测
        if ((per_frame_rgb > (RGB_RED - COLOR_THRESHOLD)) && 
            (per_frame_rgb < (RGB_RED + COLOR_THRESHOLD))) begin
            red_counter <= red_counter + 1'd1;
        end
        // 绿色检测
        else if ((per_frame_rgb > (RGB_GREEN - COLOR_THRESHOLD)) && 
                 (per_frame_rgb < (RGB_GREEN + COLOR_THRESHOLD))) begin
            green_counter <= green_counter + 1'd1;
        end
        // 蓝色检测
        else if ((per_frame_rgb > (RGB_BLUE - COLOR_THRESHOLD)) && 
                 (per_frame_rgb < (RGB_BLUE + COLOR_THRESHOLD))) begin
            blue_counter <= blue_counter + 1'd1;
        end
        // 黄色检测
        else if ((per_frame_rgb > (RGB_YELLOW - COLOR_THRESHOLD)) && 
                 (per_frame_rgb < (RGB_YELLOW + COLOR_THRESHOLD))) begin
            yellow_counter <= yellow_counter + 1'd1;
        end
        // 青色检测
        else if ((per_frame_rgb > (RGB_CYAN - COLOR_THRESHOLD)) && 
                 (per_frame_rgb < (RGB_CYAN + COLOR_THRESHOLD))) begin
            cyan_counter <= cyan_counter + 1'd1;
        end
		
    end
end

// =========================================
// 颜色存在标志判断逻辑
// =========================================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        reg_exist_flag_red    <= 1'b0;
        reg_exist_flag_green  <= 1'b0;
        reg_exist_flag_blue   <= 1'b0;
        reg_exist_flag_yellow <= 1'b0;
        reg_exist_flag_cyan   <= 1'b0;
    end 
    // 帧结束时判断每种颜色像素数量
    else if (frame_end) begin
        // 判断红色是否超过阈值
		 red_pix  <= red_counter ;
		
        if ((red_counter > blue_counter) && (red_counter > green_counter) && (red_counter > yellow_counter) && (red_counter> cyan_counter)&&(red_counter > 10)) begin
            reg_exist_flag_red <= 1'b1;
//			reg_exist_flag_red     
			reg_exist_flag_green  <= 1'b0;
			reg_exist_flag_blue   <= 1'b0;
			reg_exist_flag_yellow <= 1'b0;
			reg_exist_flag_cyan   <= 1'b0;
			
		end	

        
        // 判断绿色是否超过阈值
       else if ((green_counter > red_counter) && (green_counter > blue_counter) && (green_counter > yellow_counter) && ( green_counter > cyan_counter) &&(green_counter > 10)) begin
            reg_exist_flag_green <= 1'b1 ;
			reg_exist_flag_red   <= 1'b0 ;
//			reg_exist_flag_green <= 1'b0 ;
			reg_exist_flag_blue  <= 1'b0 ;
			reg_exist_flag_yellow<= 1'b0 ;
			reg_exist_flag_cyan  <= 1'b0 ;
			  end
//       else begin
//            reg_exist_flag_green <= 1'b0;
//        end
        
        // 判断蓝色是否超过阈值
      else  if ((blue_counter > red_counter) && (blue_counter > green_counter) &&(blue_counter > yellow_counter) && (blue_counter > cyan_counter)&&(blue_counter > 10)) begin
            reg_exist_flag_blue <= 1'b1;
			reg_exist_flag_red   <= 1'b0;
			reg_exist_flag_green <= 1'b0;
//			reg_exist_flag_blue  <= 1'b0;
			reg_exist_flag_yellow<= 1'b0;
			reg_exist_flag_cyan  <= 1'b0;
			 end
//        else begin
//            reg_exist_flag_blue <= 1'b0;
//        end
		        // 判断haung色是否超过阈值
      else  if ((yellow_counter > red_counter) && (yellow_counter > green_counter) &&(yellow_counter > blue_counter) && (yellow_counter > cyan_counter)&&(yellow_counter > 10)) begin
            reg_exist_flag_yellow <= 1'b1;
			reg_exist_flag_red    <= 1'b0;
			reg_exist_flag_green  <= 1'b0;
			reg_exist_flag_blue   <= 1'b0;
//			reg_exist_flag_yellow <= 1'b0;
			reg_exist_flag_cyan   <= 1'b0;
			
			 end
//        else begin
//            reg_exist_flag_yellow <= 1'b0;
//        end
		        // 判断qing色是否超过阈值
     else   if ((cyan_counter > red_counter) && (cyan_counter > green_counter) &&(cyan_counter > yellow_counter) && (cyan_counter > blue_counter)&&(cyan_counter > 10)) begin
            reg_exist_flag_cyan <= 1'b1;
			reg_exist_flag_red   <= 1'b0;
			reg_exist_flag_green <= 1'b0;
			reg_exist_flag_blue  <= 1'b0;
			reg_exist_flag_yellow<= 1'b0;
//			reg_exist_flag_cyan  <= 1'b0;
			end 
//        else begin
//            reg_exist_flag_cyan <= 1'b0;
//        end
//		
 end
end
// =========================================
// =========================================
// 视频信号延迟处理
// =========================================
// 同步信号延迟（2级）
reg [1:0] vsync_delay;
reg [1:0] href_delay;
reg [1:0] clken_delay;
reg [15:0] rgb_delay [1:0];

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        vsync_delay <= 2'b00;
        href_delay  <= 2'b00;
        clken_delay <= 2'b00;
        rgb_delay[0] <= 16'h0000;
        rgb_delay[1] <= 16'h0000;
    end else begin
        // 第一级延迟
        vsync_delay[0] <= per_frame_vsync;
        href_delay[0]  <= per_frame_href;
        clken_delay[0] <= per_frame_clken;
        rgb_delay[0]   <= per_frame_rgb;
        
        // 第二级延迟
        vsync_delay[1] <= vsync_delay[0];
        href_delay[1]  <= href_delay[0];
        clken_delay[1] <= clken_delay[0];
        rgb_delay[1]   <= rgb_delay[0];
    end
end

// =========================================
// 输出分配
// =========================================
assign post_frame_vsync  = vsync_delay[1];
assign post_frame_href   = href_delay[1];
assign post_frame_clken  = clken_delay[1];
always @(posedge clk) begin
    post_frame_rgb <= rgb_delay[1];
end

assign exist_flag_red    = reg_exist_flag_red;
assign exist_flag_green  = reg_exist_flag_green;
assign exist_flag_blue   = reg_exist_flag_blue;
assign exist_flag_yellow = reg_exist_flag_yellow ;
assign exist_flag_cyan   = reg_exist_flag_cyan   ;
//assign  red_pix  = red_counter ;

endmodule