`timescale 1ns/1ns
module VIP_horizon_projection
#(
	parameter	[10:0]	IMG_HDISP = 10'd1280,	//640*480
	parameter	[10:0]	IMG_VDISP = 10'd720,
	parameter	[9:0]	EDGE_THROD = 10'd40     //边缘检测阈值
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

    output reg [39:0] 	max_line_up ,        //边沿坐标
    output reg [39:0] 	max_line_down,   // 8个左边坐标，每个10位
//	                                         8个右边坐标，每个10位
	
    input      [10:0] 	horizon_start,		//投影起始列
    input      [10:0] 	horizon_end			//投影结束列  
);

reg [9:0] 	max_pixel_up  ;
reg [9:0] 	max_pixel_down;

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
//水平方向投影
reg  		ram_wr;
wire [9:0] 	ram_wr_data;
wire [9:0] 	ram_rd_data;

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        ram_wr <= 1'b0;
    end
    else if(per_frame_clken && (y_cnt != IMG_VDISP - 1'b1))
        ram_wr <= 1'b1;
    else
        ram_wr <= 1'b0;
end

//对所有列进行水平投影
//assign ram_wr_data = (y_cnt == 10'd0) ? 10'd0 : 				//图像的第一行，RAM清零
//                        per_img_Bit_r ? ram_rd_data + 1'b1 :
//                            ram_rd_data;

assign ram_wr_data = (y_cnt == 10'd0) ? 10'd0 : 				//图像的第一行，RAM清零
                        ((x_cnt > horizon_start) && (x_cnt < horizon_end)) ? (ram_rd_data + per_img_Bit_r) :
                            ram_rd_data;

wire [9:0] ram_wr_addr;
//在图像人的第一行和最后一行，需要遍历RAM中的数据
assign ram_wr_addr = (y_cnt == 10'd0)  ?  x_cnt : y_cnt_r;


wire [9:0] ram_rd_addr;
//在图像人的第一行和最后一行，需要遍历RAM中的数据
assign ram_rd_addr = ((y_cnt == 10'd0) || (y_cnt == IMG_VDISP - 1'b1))  ?  x_cnt : y_cnt;

ram_hor	u_projection_ram (
	.wrclock 	( clk ),
	.wren 		( ram_wr ),
	.wraddress 	( ram_wr_addr ),
	.data 		( ram_wr_data ),
	
	.rdclock 	( clk ),
	.rdaddress 	( ram_rd_addr ),
	.q 			( ram_rd_data )
	);
//	ram_hor your_instance_name (
//	.rdclock(rdclock)					,//input rdclock
//	.wrclock(wrclock)					,//input wrclock
//	.data(data)						,//input [15:0] data
//	.rdaddress(rdaddress)				,//input [10:0] rdaddress
//	.wraddress(wraddress)				,//input [10:0] wraddress
//	.wren(wren)					,//input wren
//	.q(q)							//output	[15:0] q
//);
reg [9:0] rd_data_d1;
reg [9:0] rd_data_d2;
reg [9:0] rd_data_d3;

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        rd_data_d1 <= 10'd0;
        rd_data_d2 <= 10'd0;
    end
    else if(per_frame_clken) begin
        rd_data_d1 <= ram_rd_data;
        rd_data_d2 <= rd_data_d1;
        rd_data_d3 <= rd_data_d2;
	end
end

// 修改：定义8个坐标点的寄存器和标志位
reg [9:0] max_x1, max_x2, max_x3, max_x4;
reg [9:0] max_x5, max_x6, max_x7, max_x8;
reg [9:0] max_num1, max_num2, max_num3, max_num4;
reg [9:0] max_num5, max_num6, max_num7, max_num8;
reg rise_flag1, rise_flag2, rise_flag3, rise_flag4;
reg rise_flag5, rise_flag6, rise_flag7, rise_flag8;

// 边沿检测逻辑
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        max_num1 <= 10'd0; max_x1 <= 10'd0;
        max_num2 <= 10'd0; max_x2 <= 10'd0;
        max_num3 <= 10'd0; max_x3 <= 10'd0;
        max_num4 <= 10'd0; max_x4 <= 10'd0;
        max_num5 <= 10'd0; max_x5 <= 10'd0;
        max_num6 <= 10'd0; max_x6 <= 10'd0;
        max_num7 <= 10'd0; max_x7 <= 10'd0;
        max_num8 <= 10'd0; max_x8 <= 10'd0;
        
        rise_flag1 <= 1'b0; rise_flag2 <= 1'b0;
        rise_flag3 <= 1'b0; rise_flag4 <= 1'b0;
        rise_flag5 <= 1'b0; rise_flag6 <= 1'b0;
        rise_flag7 <= 1'b0; rise_flag8 <= 1'b0;
    end
    else if(per_frame_clken) begin
        if(y_cnt == IMG_VDISP - 1'b1) begin
            // 检测第一个坐标点（上升沿）
            if(ram_rd_data > EDGE_THROD+rd_data_d2 && !rise_flag1) begin
                max_num1 <= ram_rd_data;
                max_x1   <= x_cnt;
                rise_flag1 <= 1'b1;
            end
            // 检测第二个坐标点（下降沿）
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag1 && !rise_flag2) begin
                max_num2 <= ram_rd_data;
                max_x2   <= x_cnt;
                rise_flag2 <= 1'b1;
            end
            // 检测第三个坐标点（上升沿）
            else if(ram_rd_data > EDGE_THROD+rd_data_d2 && rise_flag2 && !rise_flag3) begin
                max_num3 <= ram_rd_data;
                max_x3   <= x_cnt;
                rise_flag3 <= 1'b1;
            end
            // 检测第四个坐标点（下降沿）
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag3 && !rise_flag4) begin
                max_num4 <= ram_rd_data;
                max_x4   <= x_cnt;
                rise_flag4 <= 1'b1;
            end
            // 检测第五个坐标点（上升沿）
            else if(ram_rd_data > EDGE_THROD+rd_data_d2 && rise_flag4 && !rise_flag5) begin
                max_num5 <= ram_rd_data;
                max_x5   <= x_cnt;
                rise_flag5 <= 1'b1;
            end
            // 检测第六个坐标点（下降沿）
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag5 && !rise_flag6) begin
                max_num6 <= ram_rd_data;
                max_x6   <= x_cnt;
                rise_flag6 <= 1'b1;
            end
            // 检测第七个坐标点（上升沿）
            else if(ram_rd_data > EDGE_THROD+rd_data_d2 && rise_flag6 && !rise_flag7) begin
                max_num7 <= ram_rd_data;
                max_x7   <= x_cnt;
                rise_flag7 <= 1'b1;
            end
            // 检测第八个坐标点（下降沿）
            else if(ram_rd_data < EDGE_THROD-rd_data_d2 && rise_flag7 && !rise_flag8) begin
                max_num8 <= ram_rd_data;
                max_x8   <= x_cnt;
                rise_flag8 <= 1'b1;
            end
        end
        else if(vsync_pos_flag) begin
            // 在每一帧开始时重置所有标志位
            rise_flag1 <= 1'b0; rise_flag2 <= 1'b0;
            rise_flag3 <= 1'b0; rise_flag4 <= 1'b0;
            rise_flag5 <= 1'b0; rise_flag6 <= 1'b0;
            rise_flag7 <= 1'b0; rise_flag8 <= 1'b0;
        end
    end
end

// 输出结果赋值
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        max_line_up   <= 40'd0;
        max_line_down <= 40'd0;
    end
    else if(vsync_neg_flag) begin
        // 上边沿的4个坐标点（奇数点）
        max_line_up[9:0]    <= max_x1;    // 第1个坐标
        max_line_up[19:10]  <= max_x3;    // 第3个坐标
        max_line_up[29:20]  <= max_x5;    // 第5个坐标
        max_line_up[39:30]  <= max_x7;    // 第7个坐标
        
        // 下边沿的4个坐标点（偶数点）
        max_line_down[9:0]   <= max_x2;    // 第2个坐标
        max_line_down[19:10] <= max_x4;    // 第4个坐标
        max_line_down[29:20] <= max_x6;    // 第6个坐标
        max_line_down[39:30] <= max_x8;    // 第8个坐标
    end   
end

endmodule
