`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

//module gray(
//        //module clock
//        input clk , // 模块驱动时钟
//        input rst_n , // 复位信号
//        
//        //图像处理前的数据接口
//        input pre_frame_vsync , // vsync 信号
//        input pre_frame_hsync , // hsync 信号
//        input pre_frame_en    , // data enable 信号
//        input [4:0] img_red , // 输入图像数据 R
//        input [5:0] img_green , // 输入图像数据 G
//        input [4:0] img_blue , // 输入图像数据 B
//
//        //图像处理后的数据接口
//        output post_frame_vsync, // vsync 信号
//        output post_frame_hsync, // hsync 信号
//        output post_frame_en   , // data enable 信号
//        output [7:0] img_y , // 输出图像 Y 数据
//        output [7:0] img_cb , // 输出图像 Cb 数据
//        output [7:0] img_cr // 输出图像 Cr 数据
//    );
//
//    //reg define
//    reg [15:0] rgb_r_y, rgb_r_cb, rgb_r_cr;
//    reg [15:0] rgb_g_y, rgb_g_cb, rgb_g_cr;
//    reg [15:0] rgb_b_y, rgb_b_cb, rgb_b_cr;
//    reg [15:0] img_y0 ;
//    reg [15:0] img_cb0;
//    reg [15:0] img_cr0;
//    reg [ 7:0] img_y1 ;
//    reg [ 7:0] img_cb1;
//    reg [ 7:0] img_cr1;
//    reg [ 2:0] pre_frame_vsync_d;
//    reg [ 2:0] pre_frame_hsync_d;
//    reg [ 2:0] pre_frame_en_d ;
//    reg  [7:0]  img_white;
//	reg         is_white;
//    // 参数定义
//    parameter Y_THRESHOLD = 150;    // Y分量阈值，降低阈值
//    parameter CB_THRESHOLD = 80;    // Cb分量阈值，增加容差
//    parameter CR_THRESHOLD = 80;    // Cr分量阈值，增加容差
//
//    //*****************************************************
//    //** main code
//    //*****************************************************
//
//    
//    //同步输出数据接口信号
//    assign post_frame_vsync = pre_frame_vsync_d[2] ;
//    assign post_frame_hsync = pre_frame_hsync_d[2] ;
//    assign post_frame_en    = pre_frame_en_d[2] ;
//    assign img_y =  post_frame_en ? img_y1 : 8'd0;
//    assign img_cb = post_frame_en ? img_cb1: 8'd0;
//    assign img_cr = post_frame_en ? img_cr1: 8'd0;
//
//    
//
//    /********************************************************
//    RGB565 to YCbCr
//    Y = 0.299R + 0.587G + 0.114B
//    Cb = -0.169R - 0.331G + 0.5B + 128
//    CR = 0.5R - 0.419G - 0.081B + 128
//
//    Y = (77 *R + 150*G + 29 *B)>>8
//    Cb = (-43*R - 85 *G + 128*B)>>8 + 128
//    Cr = (128*R - 107*G - 21 *B)>>8 + 128
//
//    Y = (77 *R + 150*G + 29 *B )>>8
//    Cb = (-43*R - 85 *G + 128*B + 32768)>>8
//    Cr = (128*R - 107*G - 21 *B + 32768)>>8
//    *********************************************************/
//
//	
//	
//    //step1 pipeline mult
//    always @(posedge clk or negedge rst_n) begin
//        if(!rst_n) begin
//            rgb_r_y  <= 16'd0;
//            rgb_r_cb <= 16'd0;
//            rgb_r_cr <= 16'd0;
//            rgb_g_y  <= 16'd0;
//            rgb_g_cb <= 16'd0;
//            rgb_g_cr <= 16'd0;
//            rgb_b_y  <= 16'd0;
//            rgb_b_cb <= 16'd0;
//            rgb_b_cr <= 16'd0;
//        end
//        else begin
//            rgb_r_y  <= img_red * 8'd77 ;
//            rgb_r_cb <= img_red * 8'd43 ;
//            rgb_r_cr <= img_red << 3'd7 ;
//            rgb_g_y  <= img_green * 8'd150;
//            rgb_g_cb <= img_green * 8'd85 ;
//            rgb_g_cr <= img_green * 8'd107;
//            rgb_b_y  <= img_blue * 8'd29 ;
//            rgb_b_cb <= img_blue << 3'd7 ;
//            rgb_b_cr <= img_blue * 8'd21 ;
//            end
//    end
//
//    //step2 pipeline add
//    always @(posedge clk or negedge rst_n) begin
//        if(!rst_n) begin
//            img_y0 <= 16'd0;
//            img_cb0 <= 16'd0;
//            img_cr0 <= 16'd0;
//        end
//        else begin
//            img_y0  <= rgb_r_y + rgb_g_y + rgb_b_y;
//            img_cb0 <= rgb_b_cb - rgb_r_cb - rgb_g_cb + 16'd32768;
//            img_cr0 <= rgb_r_cr - rgb_g_cr - rgb_b_cr + 16'd32768;
//        end
//
//    end
//
//    //step3 pipeline div
//    always @(posedge clk or negedge rst_n) begin
//        if(!rst_n) begin
//            img_y1 <= 8'd0;
//            img_cb1 <= 8'd0;
//            img_cr1 <= 8'd0;
//        end
//        else begin
//            img_y1 <= img_y0 [15:8];
//            img_cb1 <= img_cb0[15:8];
//            img_cr1 <= img_cr0[15:8];
//        end
//    end
//
////
//    always @(posedge clk or negedge rst_n) begin
//        if (!rst_n) begin
//            is_white <= 1'b0;
//        end else if(pre_frame_en) begin  // 只在有效数据时进行检测
//            // 判断是否为白色
//            // 白色在YUV空间中的特征：
//            // 1. Y分量接近255（亮度高）
//            // 2. Cb和Cr分量接近128（色度接近中性）
//            if (img_y1 >= Y_THRESHOLD && 
//                (img_cb1 >= (128 - CB_THRESHOLD) && img_cb1 <= (128 + CB_THRESHOLD)) &&
//                (img_cr1 >= (128 - CR_THRESHOLD) && img_cr1 <= (128 + CR_THRESHOLD))) begin
//                is_white <= 1'b1;
//            end else begin
//                is_white <= 1'b0;
//            end
//        end
//    end
//    //延时 3 拍以同步数据信号
//    always@(posedge clk or negedge rst_n) begin
//    if(!rst_n) begin
//        pre_frame_vsync_d <= 3'd0;
//        pre_frame_hsync_d <= 3'd0;
//        pre_frame_en_d <= 3'd0;
//    end
//    else begin
//        pre_frame_vsync_d <= {pre_frame_vsync_d[1:0], pre_frame_vsync};
//        pre_frame_hsync_d <= {pre_frame_hsync_d[1:0], pre_frame_hsync};
//        pre_frame_en_d    <= {pre_frame_en_d[1:0] , pre_frame_en };
//    end
//end
//
//endmodule
//

module  gray(
        //module clock
        input clk                    ,            // 模块驱动时钟
        input rst_n                     , // 复位信号
        //图像处理前的数据接口
        input pre_frame_vsync         , // vsync 信号
        input pre_frame_hsync         , // hsync 信号
        input pre_frame_en            , // data enable 信号
        input [4:0] img_red           , // 输入图像数据 R
        input [5:0] img_green         , // 输入图像数据 G
        input [4:0] img_blue          , // 输入图像数据 B
        //图像处理后的数据接口
        output       post_frame_vsync_d, // vsync 信号
        output       post_frame_hsync_d, // hsync 信号
        output       post_frame_en_d   ,  // data enable 信号
        output [7:0] img_y             ,             // 输出图像 Y 数据
        output [7:0] img_cb            ,            // 输出图像 Cb 数据
        output [7:0] img_cr            ,            // 输出图像 Cr 数据
		output [15:0] gray_data        ,
		
//		output [2:0]  color_flag               ,
		
		output reg [15:0] face_data
    );
//reg [2:0]  color_flag      ;
    //reg define
    reg [15:0] rgb_r_y, rgb_r_cb, rgb_r_cr;
    reg [15:0] rgb_g_y, rgb_g_cb, rgb_g_cr;
    reg [15:0] rgb_b_y, rgb_b_cb, rgb_b_cr;
    reg [15:0] img_y0 ;
    reg [15:0] img_cb0;
    reg [15:0] img_cr0;
    reg [ 7:0] img_y1 ;
    reg [ 7:0] img_cb1;
    reg [ 7:0] img_cr1;
    reg [ 2:0] pre_frame_vsync_d;
    reg [ 2:0] pre_frame_hsync_d;
    reg [ 2:0] pre_frame_en_d ;

    

    //*****************************************************
    //** main code
    //*****************************************************

    
    //同步输出数据接口信号
    assign post_frame_vsync_d = pre_frame_vsync_d[2] ;
    assign post_frame_hsync_d = pre_frame_hsync_d[2] ;
    assign post_frame_en_d    = pre_frame_en_d[2] ;
    assign img_y =  post_frame_en_d ? img_y1 : 8'd0;
    assign img_cb = post_frame_en_d ? img_cb1: 8'd0;
    assign img_cr = post_frame_en_d ? img_cr1: 8'd0;

    

    /********************************************************
    RGB565 to YCbCr
    Y = 0.299R + 0.587G + 0.114B
    Cb = -0.169R - 0.331G + 0.5B + 128
    CR = 0.5R - 0.419G - 0.081B + 128

    Y = (77 *R + 150*G + 29 *B)>>8
    Cb = (-43*R - 85 *G + 128*B)>>8 + 128
    Cr = (128*R - 107*G - 21 *B)>>8 + 128

    Y = (77 *R + 150*G + 29 *B )>>8
    Cb = (-43*R - 85 *G + 128*B + 32768)>>8
    Cr = (128*R - 107*G - 21 *B + 32768)>>8
    *********************************************************/

	
	
    //step1 pipeline mult
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            rgb_r_y  <= 16'd0;
            rgb_r_cb <= 16'd0;
            rgb_r_cr <= 16'd0;
            rgb_g_y  <= 16'd0;
            rgb_g_cb <= 16'd0;
            rgb_g_cr <= 16'd0;
            rgb_b_y  <= 16'd0;
            rgb_b_cb <= 16'd0;
            rgb_b_cr <= 16'd0;
        end
        else begin
            rgb_r_y  <= img_red * 8'd77 ;
            rgb_r_cb <= img_red * 8'd43 ;
            rgb_r_cr <= img_red << 3'd7 ;
            rgb_g_y  <= img_green * 8'd150;
            rgb_g_cb <= img_green * 8'd85 ;
            rgb_g_cr <= img_green * 8'd107;
            rgb_b_y  <= img_blue * 8'd29 ;
            rgb_b_cb <= img_blue << 3'd7 ;
            rgb_b_cr <= img_blue * 8'd21 ;
            end
    end

    //step2 pipeline add
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            img_y0 <= 16'd0;
            img_cb0 <= 16'd0;
            img_cr0 <= 16'd0;
        end
        else begin
            img_y0  <= rgb_r_y + rgb_g_y + rgb_b_y;
            img_cb0 <= rgb_b_cb - rgb_r_cb - rgb_g_cb + 16'd32768;
            img_cr0 <= rgb_r_cr - rgb_g_cr - rgb_b_cr + 16'd32768;
        end

    end

    //step3 pipeline div
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            img_y1 <= 8'd0;
            img_cb1 <= 8'd0;
            img_cr1 <= 8'd0;
        end
        else begin
            img_y1 <= img_y0 [15:8];
            img_cb1 <= img_cb0[15:8];
            img_cr1 <= img_cr0[15:8];
        end
    end
//
	assign gray_data = {img_y1[7:3],img_y1[7:2],img_y1[7:3]};
//	

    //延时 3 拍以同步数据信号
    always@(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        pre_frame_vsync_d <= 3'd0;
        pre_frame_hsync_d <= 3'd0;
        pre_frame_en_d <= 3'd0;
    end
    else begin
        pre_frame_vsync_d <= {pre_frame_vsync_d[1:0], pre_frame_vsync};
        pre_frame_hsync_d <= {pre_frame_hsync_d[1:0], pre_frame_hsync};
        pre_frame_en_d    <= {pre_frame_en_d[1:0] , pre_frame_en };
    end
end

//////红色
//always @(posedge clk or negedge rst_n) begin
//    if(!rst_n) begin
//        face_data <= 'h0;
//    end                                                                                    
//     //检测红色，已经确定好并且没有问题
//	else if( (img_cb1 > 77) && (img_cb1 < 127) && (img_cr1 > 133) && (img_cr1 < 173) ) begin  //原来：77<cb<127  133<cr<173
//        face_data <= 16'hffff;   end
//     //新增的检测绿色 ，确定一下绿色范围                                                      
//	else if( (img_cb1 > 77) && (img_cb1 < 127) && (img_cr1 > 133) && (img_cr1 < 173) ) begin  
//        face_data <= 16'hffff;    end 													 
//     ////新增的检测蓝色，确定一下蓝色范围
//	else if( (img_cb1 > 77) && (img_cb1 < 127) && (img_cr1 > 133) && (img_cr1 < 173) ) begin  
//        face_data <= 16'hffff;    end 	 
//	                                                               															
//    else begin
//        face_data <= 'h0;
//    end
//end
////// color_flag[2]为红色   color_flag[1]为绿色  color_flag[0]为蓝色     
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        face_data <= 'h0;
    end                                                                                    
    // 检测红色（已确定）
    else if( (img_cb1 > 77) && (img_cb1 < 127) && (img_cr1 > 133) && (img_cr1 < 173) ) begin
        face_data <= 16'hffff;   // 红色
//		color_flag[2] <1;
    end
    // 检测绿色
    else if( (img_cb1 > 100) && (img_cb1 < 120) && (img_cr1 > 120) && (img_cr1 < 150) ) begin  
        face_data <= 16'hffff;   // 绿色
//		 color_flag[1] <=1;
    end 													 
    // 检测蓝色
    else if( (img_cb1 > 120) && (img_cb1 < 150) && (img_cr1 > 70) && (img_cr1 < 110) ) begin  
        face_data <= 16'hffff;   // 蓝色
//		 color_flag[0] <=1;
    end 	 
    else begin
        face_data <= 'h0;
    end
end

endmodule

