
//
`timescale 1 ps/ 1 ps
module class(
    input               clk             ,   // 
    input               rst_n           ,   // 

    input               per_frame_vsync ,
    input               per_frame_href  ,    
    input               per_frame_clken ,
    input    [15:0]     per_frame_rgb   ,        
    
    input    [9:0]      plate_boarder_up     ,//
    input    [9:0]      plate_boarder_down   ,
    input    [10:0]     plate_boarder_left   ,   
    input    [10:0]     plate_boarder_right  ,
    input               plate_exist_flag     ,
    
    output              post_frame_vsync ,    
    output              post_frame_href  ,    
    output              post_frame_clken ,    
    output  reg [15:0]   post_frame_rgb   
);

// 输入信号延迟处理（两级流水线）
reg        per_frame_vsync_r,  per_frame_vsync_r3 ,per_frame_vsync_r4, per_frame_vsync_r2;
reg        per_frame_href_r,    per_frame_href_r3 , per_frame_href_r4, per_frame_href_r2;    
reg        per_frame_clken_r,  per_frame_clken_r3 ,per_frame_clken_r4, per_frame_clken_r2;
reg [15:0] per_frame_rgb_r,      per_frame_rgb_r3 ,per_frame_rgb_r4  , per_frame_rgb_r2;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        {per_frame_vsync_r, per_frame_vsync_r2} <= 2'b00;
        {per_frame_href_r,  per_frame_href_r2}  <= 2'b00;
        {per_frame_clken_r, per_frame_clken_r2} <= 2'b00;
        {per_frame_rgb_r,   per_frame_rgb_r2}   <= {16'b0, 16'b0};
    end
    else begin
        // 第一级延迟
        per_frame_vsync_r <= per_frame_vsync;
        per_frame_href_r  <= per_frame_href ;
        per_frame_clken_r <= per_frame_clken;
        per_frame_rgb_r   <= per_frame_rgb;
        
        // 第二级延迟
        per_frame_vsync_r2 <= per_frame_vsync_r;
        per_frame_href_r2  <= per_frame_href_r;
        per_frame_clken_r2 <= per_frame_clken_r;
        per_frame_rgb_r2   <= per_frame_rgb_r;
		
	    per_frame_vsync_r3 <= per_frame_vsync_r2;
         per_frame_href_r3  <= per_frame_href_r2;
        per_frame_clken_r3 <= per_frame_clken_r2;
          per_frame_rgb_r3   <= per_frame_rgb_r2;
		per_frame_vsync_r4 <=  per_frame_vsync_r3 ;
		 per_frame_href_r4 <=   per_frame_href_r3 ;
		per_frame_clken_r4 <=  per_frame_clken_r3 ;
		per_frame_rgb_r4   <=    per_frame_rgb_r3 ;
		
		
    end
end

// 输出同步信号
assign post_frame_vsync = per_frame_vsync_r3;
assign post_frame_href  =  per_frame_href_r3 ;    
assign post_frame_clken = per_frame_clken_r3;
//assign post_frame_rgb   = per_frame_rgb      ;
// 边沿检测
wire vsync_pos_flag = per_frame_vsync && !per_frame_vsync_r;
wire vsync_neg_flag = !per_frame_vsync && per_frame_vsync_r;
wire href_pos_flag  = per_frame_href_r && !per_frame_href_r2;
wire href_neg_flag  = !per_frame_href_r && per_frame_href_r2;  // 修正为正确的下降沿检测
//
// 像素位置计数器
reg [10:0] x_cnt;  // 列计数器 (0-1279)
reg [9:0]  y_cnt;  // 行计数器 (0-719)

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        x_cnt <= 11'd0;
        y_cnt <= 10'd0;
    end
    else if(vsync_pos_flag) begin  // 帧开始复位计数器
        x_cnt <= 11'd0;
        y_cnt <= 10'd0;
    end
    else if(href_neg_flag) begin   // 行结束
        x_cnt <= 11'd0;
        y_cnt <= y_cnt + 1'b1;
    end
    else if(per_frame_clken_r) begin  // 像素有效
        x_cnt <= x_cnt + 1'b1;
    end
end

// 输出像素处理
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        post_frame_rgb <= 16'd0;
    end
    else if(plate_exist_flag) begin
        // 统一使用 < 比较，确保边界处理一致
        if((x_cnt >= plate_boarder_left) && (x_cnt < plate_boarder_right) &&
           (y_cnt >= plate_boarder_up)   && (y_cnt < plate_boarder_down)) 
        begin
            // 使用二级延迟的像素数据，与同步信号对齐
            post_frame_rgb <= per_frame_rgb_r2;
        end
        else begin
            post_frame_rgb <= 16'h0000;  // 非车牌区域显示黑色
        end
    end
    else begin
        post_frame_rgb <= 16'h0000;  // 无车牌时全黑
    end
end

endmodule