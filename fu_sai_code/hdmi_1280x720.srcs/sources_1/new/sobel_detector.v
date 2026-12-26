
`timescale 1ns/1ns
module sobel_detector

(
	//global clock
	input				clk,  				//cmos video pixel clock
	input				rst_n,				//global reset

	//Image data prepred to be processd
	input				per_frame_vsync,	//Prepared Image data vsync valid signal
	input				per_frame_href,		//Prepared Image data href vaild  signal
	input				per_frame_clken,	//Prepared Image data output/capture enable clock
	input		[7:0]	per_img_Y          ,			//Prepared Image brightness input
	
	//Image data has been processd
	output				post_frame_vsync,	//Processed Image data vsync valid signal
	output				post_frame_href,	//Processed Image data href vaild  signal
	output				post_frame_clken,	//Processed Image data output/capture enable clock
	output				post_img_Bit,		//修改：改为1位输出，1表示边缘，0表示非边缘
	
	//user interface
	input		[7:0]	Sobel_Threshold		//Sobel Threshold for image edge detect
);
   reg   [7:0] num_pix        ;
//----------------------------------------------------
//Generate 8Bit 3X3 Matrix for Video Image Processor.
	//Image data has been processd
wire				matrix_frame_vsync;	//Prepared Image data vsync valid signal
wire				matrix_frame_href;	//Prepared Image data href vaild  signal
wire				matrix_frame_clken;	//Prepared Image data output/capture enable clock	
wire		[7:0]	matrix_p11, matrix_p12, matrix_p13;	//3X3 Matrix output
wire		[7:0]	matrix_p21, matrix_p22, matrix_p23;
wire		[7:0]	matrix_p31, matrix_p32, matrix_p33;
vip_matrix_generate_3x3_8bit 	vip_33_u
(
	//global clock
	.clk					(clk),  				//cmos video pixel clock
	.rst_n					(rst_n),				//global reset

	//Image data prepred to be processd
	.pre_frame_vsync	(per_frame_vsync),		//Prepared Image data vsync valid signal
	.pre_frame_href	(per_frame_href),		//Prepared Image data href vaild  signal
	.pre_frame_clken	(per_frame_clken),		//Prepared Image data output/capture enable clock
	.pre_img_y     (per_img_Y),			//Prepared Image brightness input

	//Image data has been processd
	.matrix_frame_vsync 	(matrix_frame_vsync),	//Processed Image data vsync valid signal
	.matrix_frame_href 	(matrix_frame_href),	//Processed Image data href vaild  signal
	.matrix_frame_clken 	(matrix_frame_clken),	//Processed Image data output/capture enable clock	
	.matrix_p11(matrix_p11),	.matrix_p12(matrix_p12), 	.matrix_p13(matrix_p13),	//3X3 Matrix output
	.matrix_p21(matrix_p21), 	.matrix_p22(matrix_p22), 	.matrix_p23(matrix_p23),
	.matrix_p31(matrix_p31), 	.matrix_p32(matrix_p32), 	.matrix_p33(matrix_p33)
);

//Add you arithmetic here
//----------------------------------------------------------------------------
//----------------------------------------------------------------------------
//----------------------------------------------------------------------------
//-------------------------------------------
//Sobel Parameter
//         Gx                  Gy                  Pixel
// [   -1  0   +1  ]   [   +1  +2   +1 ]     [   P11  P12   P13 ]
// [   -2  0   +2  ]   [   0   0    0  ]     [   P21  P22   P23 ]
// [   -1  0   +1  ]   [   -1  -2   -1 ]     [   P31  P32   P33 ]

//Caculate horizontal Grade with |abs|
//Step 1-2
reg     [9:0]   Gx_temp1;   //postive result
reg     [9:0]   Gx_temp2;   //negetive result
reg     [9:0]   Gx_data;    //Horizontal grade data
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
        begin
        Gx_temp1 <= 0;
        Gx_temp2 <= 0;
        Gx_data <= 0;
        end
    else
        begin
        Gx_temp1 <= matrix_p13 + (matrix_p23 << 1) + matrix_p33;    //postive result
        Gx_temp2 <= matrix_p11 + (matrix_p21 << 1) + matrix_p31;    //negetive result
        Gx_data <= (Gx_temp1 >= Gx_temp2) ? Gx_temp1 - Gx_temp2 : Gx_temp2 - Gx_temp1;
        end
end

//---------------------------------------
//Caculate vertical Grade with |abs|
//Step 1-2
reg     [9:0]   Gy_temp1;   //postive result
reg     [9:0]   Gy_temp2;   //negetive result
reg     [9:0]   Gy_data;    //Vertical grade data
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
        begin
        Gy_temp1 <= 0;
        Gy_temp2 <= 0;
        Gy_data <= 0;
        end
    else
        begin
        Gy_temp1 <= matrix_p11 + (matrix_p12 << 1) + matrix_p13;    //postive result
        Gy_temp2 <= matrix_p31 + (matrix_p32 << 1) + matrix_p33;    //negetive result
        Gy_data <= (Gy_temp1 >= Gy_temp2) ? Gy_temp1 - Gy_temp2 : Gy_temp2 - Gy_temp1;
        end
end

//---------------------------------------
//
reg     [10:0]  Grad_data;
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
        Grad_data <= 0;
    else
        Grad_data <= Gx_data + Gy_data;   
end

//---------------------------------------
//边缘检测结果输出（改为1位）
reg     post_img_Bit_r;
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n) begin 
        post_img_Bit_r <= 1'b0;
		num_pix <= 0;
		end
	
  else if(Grad_data >= {3'b0, Sobel_Threshold})  begin //比较阈值
          post_img_Bit_r <= 1'b1;    //边缘点
		  
		  end
      else begin
          post_img_Bit_r <= 1'b0;    //非边缘点
		
		   end
	
end

//------------------------------------------
//lag 3 clocks signal sync  
reg     [2:0]   per_frame_vsync_r;
reg     [2:0]   per_frame_href_r;    
reg     [2:0]   per_frame_clken_r;
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
        begin
        per_frame_vsync_r <= 0;
        per_frame_href_r <= 0;
        per_frame_clken_r <= 0;
        end
    else
        begin
        per_frame_vsync_r     <=     {per_frame_vsync_r[1:0], matrix_frame_vsync};
        per_frame_href_r      <=     {per_frame_href_r[1:0], matrix_frame_href};
        per_frame_clken_r     <=     {per_frame_clken_r[1:0], matrix_frame_clken};
        end
end
wire vsync_pos_flag ;
wire vsync_neg_flag ;
assign vsync_pos_flag = matrix_frame_vsync  & (~per_frame_vsync_r[0]);
assign vsync_neg_flag = (~matrix_frame_vsync) &( per_frame_vsync_r[0] );


//输出端口赋值
assign  post_frame_vsync = per_frame_vsync_r[2];
assign  post_frame_href  = per_frame_href_r[2];
assign  post_frame_clken = per_frame_clken_r[2];
assign  post_img_Bit    = post_frame_href ? post_img_Bit_r : 1'b0;

endmodule
