//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ns
module VIP_vertical_projection
#(
	parameter	[10:0]	IMG_HDISP = 10'd1280,	//640*480
	parameter	[10:0]	IMG_VDISP = 10'd720,
	
	parameter   [9:0]   EDGE_THROD = 10'd50
	
)
(
	//global clock
	input				clk,  				//cmos video pixel clock
	input				rst_n,				//global reset

	                                        //Image data prepred to be processd
	input				per_frame_vsync,	//Prepared Image data vsync valid signal
	input				per_frame_href,		//Prepared Image data href vaild  signal
	input				per_frame_clken,	//Prepared Image data output/capture enable clock
	input				per_img_Bit,		//Prepared Image Bit flag outout(1: Value, 0:inValid)
	
	                                        //Image data has been processd
	output				post_frame_vsync,	//Processed Image data vsync valid signal
	output				post_frame_href,	//Processed Image data href vaild  signal
	output				post_frame_clken,	//Processed Image data output/capture enable clock
	output				post_img_Bit, 		//Processed Image Bit flag outout(1: Value, 0:inValid)

    output reg [39:0] 	max_line_left,     // 8个左边坐标，每个10位
    output reg [39:0] 	max_line_right,    // 8个右边坐标，每个10位
	
    input      [10:0] 	vertical_start,		//投影起始行
    input      [10:0] 	vertical_end		//投影结束行	     
);

reg [9:0] 	max_pixel_left ;
reg [9:0] 	max_pixel_right;

reg			per_frame_vsync_r;
reg			per_frame_href_r;	
reg			per_frame_clken_r;
reg  		per_img_Bit_r;

reg			per_frame_vsync_r2;
reg			per_frame_href_r2;	
reg			per_frame_clken_r2;
reg         per_img_Bit_r2;

assign	post_frame_vsync 	= 	per_frame_vsync_r2;
assign	post_frame_href 	= 	per_frame_href_r2;	
assign	post_frame_clken 	= 	per_frame_clken_r2;
assign  post_img_Bit     	=   per_img_Bit_r2;

//------------------------------------------
//lag 1 clocks signal sync  

always@(posedge clk or negedge rst_n)
begin
	if(!rst_n)
		begin
		per_frame_vsync_r2 	<= 0;
		per_frame_href_r2 	<= 0;
		per_frame_clken_r2 	<= 0;
		per_img_Bit_r2		<= 0;
		end
	else
		begin
		per_frame_vsync_r2 	<= 	per_frame_vsync_r 	;
		per_frame_href_r2	<= 	per_frame_href_r 	;
		per_frame_clken_r2 	<= 	per_frame_clken_r 	;
		per_img_Bit_r2		<= 	per_img_Bit_r		;
		end
end

//------------------------------------------
//lag 1 clocks signal sync  

always@(posedge clk or negedge rst_n)
begin
	if(!rst_n)
		begin
		per_frame_vsync_r 	<= 0;
		per_frame_href_r 	<= 0;
		per_frame_clken_r 	<= 0;
		per_img_Bit_r		<= 0;
		end
	else
		begin
		per_frame_vsync_r 	<= 	per_frame_vsync	;
		per_frame_href_r	<= 	per_frame_href	;
		per_frame_clken_r 	<= 	per_frame_clken	;
		per_img_Bit_r	    <= 	per_img_Bit		;
		end
end

wire vsync_pos_flag;
wire vsync_neg_flag;

assign vsync_pos_flag = per_frame_vsync    & (~per_frame_vsync_r);
assign vsync_neg_flag = (~per_frame_vsync) & per_frame_vsync_r;

//------------------------------------------
//对输入的像素进行"行/场"方向计数，得到其纵横坐标
reg [9:0]  	x_cnt;
reg [9:0]   y_cnt;

always@(posedge clk or negedge rst_n)
begin
	if(!rst_n)
		begin
			x_cnt <= 10'd0;
			y_cnt <= 10'd0;
		end
	else
		if(vsync_pos_flag)begin
			x_cnt <= 10'd0;
			y_cnt <= 10'd0;
		end
		else if(per_frame_clken) begin
			if(x_cnt < IMG_HDISP - 1) begin
				x_cnt <= x_cnt + 1'b1;
				y_cnt <= y_cnt;
			end
			else begin
				x_cnt <= 10'd0;
				y_cnt <= y_cnt + 1'b1;
			end
		end
end

//------------------------------------------
//寄存"行/场"方向计数
reg [9:0]  	x_cnt_r;
reg [9:0]   y_cnt_r;

always@(posedge clk or negedge rst_n)
begin
	if(!rst_n)
		begin
			x_cnt_r <= 10'd0;
			y_cnt_r <= 10'd0;
		end
	else begin
			x_cnt_r <= x_cnt;
            y_cnt_r <= y_cnt;
		end
end

//------------------------------------------
//竖直方向投影
reg  		ram_wr;
wire [9:0] 	ram_wr_data;
wire [9:0] 	ram_rd_data;

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        ram_wr <= 1'b0;
    end
    else if(per_frame_clken)
        ram_wr <= 1'b1;
    else
        ram_wr <= 1'b0;
end

//对整帧进行投影
// assign ram_wr_data = (y_cnt == 10'd0) ? 10'd0 : 					//第一行，初始化RAM为0
//                         per_img_Bit_r ? ram_rd_data + 1'b1 :
//                             ram_rd_data;

//在指定的行数之间进行投影

assign ram_wr_data = (y_cnt == 10'd0) ? 10'd0 : 					//第一行，初始化RAM为0
                        ((y_cnt > vertical_start) && (y_cnt < vertical_end)) ? (ram_rd_data + per_img_Bit_r) :  
                            ram_rd_data;

ram1_ver	u_projection_ram (
	.wrclock 	( clk ),
	.wren 		( ram_wr ),
	.wraddress 	( x_cnt_r ),
	.data 		( ram_wr_data ),
	
	.rdclock 	( clk ),
	.rdaddress 	( x_cnt ),
	.q 			( ram_rd_data )
	);

	
reg [9:0] rd_data_d1;
reg [9:0] rd_data_d2;

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rd_data_d1 <= 10'd0;
        rd_data_d2 <= 10'd0;
    end
    else if(per_frame_clken) begin
        rd_data_d1 <= ram_rd_data;
        rd_data_d2 <= rd_data_d1;
	end
end

reg [9:0] max_num1  ;
reg [9:0] max_x1    ;
reg [9:0] max_num2  ;
reg [9:0] max_x2    ;
reg [9:0] max_num3  ;
reg [9:0] max_x3    ;
reg [9:0] max_num4  ;
reg [9:0] max_x4    ;
reg [9:0] max_num5  ;
reg [9:0] max_x5    ;
reg [9:0] max_num6  ;
reg [9:0] max_x6    ;
reg [9:0] max_num7  ;
reg [9:0] max_x7    ;
reg [9:0] max_num8  ;
reg [9:0] max_x8    ;
reg rise_flag1;	//标志着投影的第一个上升沿是否出现
reg rise_flag2;  //标志着投影的第2个上升沿是否出现
reg rise_flag3;  //标志着投影的第3个上升沿是否出现
reg rise_flag4;  //标志着投影的第4个上升沿是否出现
reg rise_flag5;  //标志着投影的第5个上升沿是否出现
reg rise_flag6;  //标志着投影的第6个上升沿是否出现
reg rise_flag7;  //标志着投影的第7个上升沿是否出现
reg rise_flag8;  //标志着投影的第8个上升沿是否出现

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        max_num1    <= 10'd0;
        max_x1      <= 10'd0;
        max_num2    <= 10'd0;
        max_x2      <= 10'd0;
        max_num3    <= 10'd0;
        max_x3      <= 10'd0;
        max_num4    <= 10'd0;
        max_x4      <= 10'd0;
        max_num5    <= 10'd0;
        max_x5      <= 10'd0;
        max_num6    <= 10'd0;
        max_x6      <= 10'd0;
        max_num7    <= 10'd0;
        max_x7      <= 10'd0;
        max_num8    <= 10'd0;
        max_x8      <= 10'd0;
        
        rise_flag1  <= 1'b0;
        rise_flag2  <= 1'b0;
        rise_flag3  <= 1'b0;
        rise_flag4  <= 1'b0;
        rise_flag5  <= 1'b0;
        rise_flag6  <= 1'b0;
        rise_flag7  <= 1'b0;
        rise_flag8  <= 1'b0;
    end
    else if(per_frame_clken) begin
        if(y_cnt == IMG_VDISP - 1'b1) begin
            // 检测第一个坐标点
            if(ram_rd_data > EDGE_THROD+rd_data_d2 && !rise_flag1) begin
                max_num1 <= ram_rd_data;
                max_x1   <= x_cnt;
                rise_flag1 <= 1'b1;
            end
            // 检测第二个坐标点
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag1 && !rise_flag2) begin
                max_num2 <= ram_rd_data;
                max_x2   <= x_cnt;
                rise_flag2 <= 1'b1;
            end
            // 检测第三个坐标点
            else if(ram_rd_data > EDGE_THROD+rd_data_d2 && rise_flag2 && !rise_flag3) begin
                max_num3 <= ram_rd_data;
                max_x3   <= x_cnt;
                rise_flag3 <= 1'b1;
            end
            // 检测第四个坐标点
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag3 && !rise_flag4) begin
                max_num4 <= ram_rd_data;
                max_x4   <= x_cnt;
                rise_flag4 <= 1'b1;
            end
            // 检测第五个坐标点
            else if(ram_rd_data > EDGE_THROD+rd_data_d2 && rise_flag4 && !rise_flag5) begin
                max_num5 <= ram_rd_data;
                max_x5   <= x_cnt;
                rise_flag5 <= 1'b1;
            end
            // 检测第六个坐标点
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag5 && !rise_flag6) begin
                max_num6 <= ram_rd_data;
                max_x6   <= x_cnt;
                rise_flag6 <= 1'b1;
            end
            // 检测第七个坐标点
            else if(ram_rd_data > EDGE_THROD+rd_data_d2 && rise_flag6 && !rise_flag7) begin
                max_num7 <= ram_rd_data;
                max_x7   <= x_cnt;
                rise_flag7 <= 1'b1;
            end
            // 检测第八个坐标点
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag7 && !rise_flag8) begin
                max_num8 <= ram_rd_data;
                max_x8   <= x_cnt;
                rise_flag8 <= 1'b1;
            end
        end
        // 在每一帧结束时重置标志位
        else if(vsync_pos_flag) begin
            rise_flag1 <= 1'b0;
            rise_flag2 <= 1'b0;
            rise_flag3 <= 1'b0;
            rise_flag4 <= 1'b0;
            rise_flag5 <= 1'b0;
            rise_flag6 <= 1'b0;
            rise_flag7 <= 1'b0;
            rise_flag8 <= 1'b0;
        end
    end
end

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        max_line_left  <= 80'd0;
        max_line_right <= 80'd0;
        max_pixel_left  <= 10'd0;
        max_pixel_right <= 10'd0;
    end
    else if(vsync_neg_flag) begin
        // 左边的4个坐标点
        max_line_left[9:0]    <= max_x1;    // 第1个坐标
        max_line_left[19:10]  <= max_x3;    // 第3个坐标
        max_line_left[29:20]  <= max_x5;    // 第5个坐标
        max_line_left[39:30]  <= max_x7;    // 第7个坐标
      //  max_line_left[79:40]  <= 40'd0;     // 保留位置清零
        
        // 右边的4个坐标点
        max_line_right[9:0]   <= max_x2;    // 第2个坐标
        max_line_right[19:10] <= max_x4;    // 第4个坐标
        max_line_right[29:20] <= max_x6;    // 第6个坐标
        max_line_right[39:30] <= max_x8;    // 第8个坐标
      //  max_line_right[79:40] <= 40'd0;     // 保留位置清零
        
        // 保留原来的pixel值赋值（如果需要的话）
        max_pixel_left  <= max_num1;
        max_pixel_right <= max_num2;
    end   
end

endmodule
