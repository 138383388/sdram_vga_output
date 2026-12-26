`timescale 1 ps/ 1 ps

module lcd_top(
	input  wire        sys_clk   , //输入工作时钟,频率 10MHz 
	input  wire        sys_rst_n , //输入复位信号,低电平有效

	output wire [23:0] rgb_tft   , //输出像素信息 
	output wire 	   hsync     , //输出行同步信号 
	output wire 	   vsync     , //输出场同步信号 
	output wire 	   tft_clk   , //输出 TFT 时钟信号 
	output wire 	   tft_de    , //输出 TFT 使能信号 
	output wire 	   tft_bl      //输出背光信号          
    );
//wire define 
wire tft_clk_9m ; //TFT 工作时钟,频率 9MHz
wire locked ; //PLL locked 信号 
wire rst_n ; //TFT 模块复位信号 
wire [9:0] pix_x ; //TFT 有效显示区域 X 轴坐标 
wire [9:0] pix_y ; //TFT 有效显示区域 Y 轴坐标 
wire [23:0] pix_data ; //TFT 像素点色彩信息 
wire [127:0] char[31:0];

//rst_n:TFT 模块复位信号 


//********************************************************************// 
//*************************** Instantiation **************************// 
//********************************************************************// 

//------------- Clk_gen_inst ------------- 

//------------- lcd_ctrl_inst ------------- 
lcd_ctrl lcd_ctrl_inst 
( 
	.tft_clk_9m (sys_clk), //输入时钟,频率 9MHz 
	.sys_rst_n (sys_rst_n ), //系统复位,低电平有效 
	.pix_data (pix_data ), //待显示数据 
	
	.pix_x (pix_x ), //输出 TFT 有效显示区域像素点 X 轴坐标 
	.pix_y (pix_y ), //输出 TFT 有效显示区域像素点 Y 轴坐标 
	.rgb_tft (rgb_tft ), //TFT 显示数据 
	.hsync (hsync ), //TFT 行同步信号 
	.vsync (vsync ), //TFT 场同步信号 
	.tft_clk (tft_clk ), //TFT 像素时钟 
	.tft_de (tft_de ), //TFT 数据使能 
	.tft_bl (tft_bl ) //TFT 背光信号 

); 

tft_pic_a tft_pic_inst 
( 
	.tft_clk_9m (sys_clk), //输入工作时钟,频率 9MHz 
	.sys_rst_n (sys_rst_n ), //输入复位信号,低电平有效 
	.pix_x (pix_x ), //输入 TFT 有效显示区域像素点 X 轴坐标 
	.pix_y (pix_y ), //输入 TFT 有效显示区域像素点 Y 轴坐标 

	.pix_data (pix_data ) //输出像素点色彩信息 
);

endmodule
