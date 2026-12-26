`timescale 1 ps/ 1 ps

module counter_pix(
    input               clk              ,   // 时钟
    input               rst_n            ,   // 复位（低有效）
    input               per_frame_vsync  ,   // 输入帧同步
    input               per_frame_href   ,   // 输入行同步
    input               per_frame_clken  ,   // 输入像素使能
    input               post_img_Bit     ,   // 像素处理标志（1bit）
    output              post_frame_vsync ,   // 输出帧同步
    output              post_frame_href  ,   // 输出行同步
    output              post_frame_clken ,   // 输出像素使能
    output reg [15:0]    num_pix_usart    ,   // 像素计数输出
	
	output  reg   [3:0]   result
);
reg [15:0] pix_num;
reg [2:0]  vsync_dly ;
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
		pix_num <= 16'b0;
    end
    // 帧结束时清零计数器
    else if (frame_end) begin
	pix_num<= 16'b0;
    end
   
    else if (per_frame_clken) begin
       
        if (post_img_Bit) begin
           pix_num= pix_num + 1'd1;
        end
    end
end

// =========================================
// =========================================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
		num_pix_usart <= 16'b0;
    end 
   
    else if (frame_end) begin
        
		 num_pix_usart <= pix_num ;
		 end
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
		result <= 4'b0;
    end 
    
    else if (frame_end) begin
      if(num_pix_usart >= 16'd3359 && num_pix_usart <= 16'd4269)  //ban
		 result <= 4'b1000;
		else  if(num_pix_usart >= 16'd1503 && num_pix_usart <= 16'd2072)  //xin
		 result <= 4'b0100;
		 else  if(num_pix_usart >= 16'd5900 && num_pix_usart <= 16'd7500)  //jing
		 result <= 4'b0010;
		 else  if(num_pix_usart >= 16'd1070 && num_pix_usart <= 16'd1700)  //fang
		 result <= 4'b0001;
		 

	end
end



endmodule