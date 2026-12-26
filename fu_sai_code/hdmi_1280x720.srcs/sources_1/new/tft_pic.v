`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 08-18-2025 13:58:12
// Design Name:
// Module Name: tft_pic_a
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////


module tft_pic_a(
	input  wire        tft_clk_9m , //输入工作时钟,频率 9MHz 
	input  wire         sys_rst_n , //输入复位信号,低电平有效 
	input  wire [9:0]   pix_x     , //输入有效显示区域像素点 X 轴坐标 
	input  wire [9:0]   pix_y     , //输入有效显示区域像素点 Y 轴坐标 

	output reg [23:0] pix_data //输出像素点色彩信息 

); 

//********************************************************************// 
//****************** Parameter and Internal Signal *******************// 
//********************************************************************// 

parameter H_VALID = 10'd480 , //行有效数据 
		  V_VALID = 10'd272 ; //场有效数据 

parameter CHAR_B_H= 10'd177 , //字符开始 X 轴坐标 
		  CHAR_B_V= 10'd164 ; //字符开始 Y 轴坐标 

parameter CHAR_B_H1 = 10'd81,//字符2开始 X 轴坐标
		  CHAR_B_V1 = 10'd83;//字符2开始 Y 轴坐标

parameter CHAR_B_H2 = 10'd81,//字符3开始 X 轴坐标
		  CHAR_B_V2 = 10'd21;//字符3开始 Y 轴坐标

parameter CHAR_W = 10'd127, //字符宽度 
		  CHAR_H = 10'd32 ; //字符高度 

parameter CHAR_W1 = 10'd328,//字符2宽度
		  CHAR_H1 = 10'd64 ;//字符2高度

parameter CHAR_W2 = 10'd328,//字符3宽度
		  CHAR_H2 = 10'd62 ;//字符3高度

parameter BLACK = 24'h000000, //黑色 
		  WHITE = 24'hFFFFFF, //白色 
		  L_BLUE = 24'h87CEEB,//浅蓝色
		  BLUE  = 24'h0000FF; //蓝色
//wire define 
wire [9:0] char_x ; //字符显示 X 轴坐标 
wire [9:0] char_y ; //字符显示 Y 轴坐标 
wire [9:0] char_x1 ; //字符2显示 X 轴坐标 
wire [9:0] char_y1 ; //字符2显示 Y 轴坐标 
wire [9:0] char_x2 ; //字符3显示 X 轴坐标 
wire [9:0] char_y2 ; //字符3显示 Y 轴坐标 
//reg define 
reg [127:0] char[31:0];
reg [327:0] chbr[63:0];
reg [327:0] chcr[61:0];
//********************************************************************// 
//***************************** Main Code ****************************// 
//********************************************************************// 

//字符1显示坐标 
assign char_x = (((pix_x >= CHAR_B_H) && (pix_x < (CHAR_B_H + CHAR_W))) 
					&& ((pix_y >= CHAR_B_V) && (pix_y < (CHAR_B_V + CHAR_H)))) 
					? (pix_x - CHAR_B_H) : 10'h3FF; 
assign char_y = (((pix_x >= CHAR_B_H) && (pix_x < (CHAR_B_H + CHAR_W))) 
					&& ((pix_y >= CHAR_B_V) && (pix_y < (CHAR_B_V + CHAR_H)))) 
					? (pix_y - CHAR_B_V) : 10'h3FF; 
//字符2显示坐标
assign char_x1 = (((pix_x >= CHAR_B_H1) && (pix_x < (CHAR_B_H1 + CHAR_W1))) 
					&& ((pix_y >= CHAR_B_V1) && (pix_y < (CHAR_B_V1 + CHAR_H1)))) 
					? (pix_x - CHAR_B_H1) : 10'h3FF; 
assign char_y1 = (((pix_x >= CHAR_B_H1) && (pix_x < (CHAR_B_H1 + CHAR_W1))) 
					&& ((pix_y >= CHAR_B_V1) && (pix_y < (CHAR_B_V1 + CHAR_H1)))) 
					? (pix_y - CHAR_B_V1) : 10'h3FF; 
//字符3显示坐标
assign char_x2 = (((pix_x >= CHAR_B_H2) && (pix_x < (CHAR_B_H2 + CHAR_W2))) 
					&& ((pix_y >= CHAR_B_V2) && (pix_y < (CHAR_B_V2 + CHAR_H2)))) 
					? (pix_x - CHAR_B_H2) : 10'h3FF; 
assign char_y2 = (((pix_x >= CHAR_B_H2) && (pix_x < (CHAR_B_H2 + CHAR_W2))) 
					&& ((pix_y >= CHAR_B_V2) && (pix_y < (CHAR_B_V2 + CHAR_H2)))) 
					? (pix_y - CHAR_B_V2) : 10'h3FF; 
//char:字符数据

wire [15:0] char0 [31:0];
wire [15:0] char1 [31:0];
wire [15:0] char2 [31:0];
wire [15:0] char3 [31:0];
wire [15:0] char4 [31:0];
wire [15:0] char5 [31:0];
wire [15:0] char6 [31:0];
wire [15:0] char7 [31:0];
wire [15:0] char8 [31:0];
wire [15:0] char9 [31:0];
wire [15:0] chara [31:0];
wire [15:0] charb [31:0];
wire [15:0] charc [31:0];
wire [15:0] chard [31:0];
wire [15:0] chare [31:0];
wire [15:0] charf [31:0];
wire [15:0] charg [31:0];
wire [15:0] charh [31:0];
wire [15:0] charj [31:0];
wire [15:0] chark [31:0];
wire [15:0] charl [31:0];
wire [15:0] charm [31:0];
wire [15:0] charn [31:0];
wire [15:0] charp [31:0];
wire [15:0] charq [31:0];
wire [15:0] charr [31:0];
wire [15:0] chars [31:0];
wire [15:0] chart [31:0];
wire [15:0] charu [31:0];
wire [15:0] charv [31:0];
wire [15:0] charw [31:0];
wire [15:0] charx [31:0];
wire [15:0] chary [31:0];
wire [15:0] charz [31:0];



always@(posedge tft_clk_9m )begin
	chbr[0] 	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[1] 	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[2] 	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[3] 	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[4] 	<=  328'h0000000000000001ffc000000000000000000000000000000000000000000000000000000000000000;
	chbr[5] 	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0000ffc0003ffffffffc0007fe000000000000;
	chbr[6] 	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0000ffc000ffffffffff0007ff0000000ffc00;
	chbr[7] 	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0000ffc003ffffffffff8007ff0000000ffc00;
	chbr[8] 	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0000ffc007ffffffffffc007ff0000000ffc00;
	chbr[9] 	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0000ffc007ffffffffffe007ff0000000ffc00;
	chbr[10]	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0000ffc00ffffffffffff007ff0000000ffc00;
	chbr[11]	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0000ffc01ffffffffffff007ff0000000ffc00;
	chbr[12]	<=  328'h0000000000000001ffc0000000ffe03ff81ffc0007ff0001ffc01ffe0000007ff007ff0000000ffc00;
	chbr[13]	<=  328'h0000ffffffffc001ffc0000000ffe000001ffc0007ff0001ffc01ffc0000003ff807ff0000000ffc00;
	chbr[14]	<=  328'h0003fffffffff801ffc0000000ffe000001ffc0007ff0001ffc01ff80000003ff807fe0000000ffc00;
	chbr[15]	<=  328'h0007fffffffffc01ffc0000000ffe000001ffc0007ff0001ffc01ff80000001ff807fe0000000ffc00;
	chbr[16]	<=  328'h000ffffffffffe01ffc0000000ffe000001ffc0007ff0001ffc01ff80000001ff807fe0000000ffc00;
	chbr[17]	<=  328'h001fffffffffff01ffc0000000ffe000001ffc0007ff0001ffc01ff80000001ff807fe0000000ffc00;
	chbr[18]	<=  328'h001fffffffffff81ffc0000000ffe038001ffc0007ff0001ffc03ff80000001ff807fe0000000ffc00;
	chbr[19]	<=  328'h003fffffffffff81ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000001ff807fe0000000ffc00;
	chbr[20]	<=  328'h003ffe00000fffc1ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000001ff807fe0000000ffc00;
	chbr[21]	<=  328'h003ffc000003ffc1ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000001ff807fe0000000ffc00;
	chbr[22]	<=  328'h003ff8000001ffc1fffffc0000ffe03ff81ffc0007ff0001ffc03ff80000001ff807fe0000000ffc00;
	chbr[23]	<=  328'h003ff8000001ffc1ffffffffffffe03ff81ffc0007ff0001ffc03ff80000001ff807fe0000000ffc00;
	chbr[24]	<=  328'h003ff8000001ffc1ffffffffffffe03ff81ffc0007ff0001ffc03ff80000003ff807fe0000000ffc00;
	chbr[25]	<=  328'h003ff8000001ffc1ffffffffffffe03ff81ffc0007ff0001ffc03ffffffffffff807fe0000000ffc00;
	chbr[26]	<=  328'h003ff8000001ffc1ffffffffffffe03ff81ffc0007ff0001ffc03ffffffffffff807fe0000000ffc00;
	chbr[27]	<=  328'h003ff8000003ffc1ffffffffffffe03ff81ffc0007ff0001ffc03ffffffffffff807fe0000000ffc00;
	chbr[28]	<=  328'h003fffffffcfffc1ffffffffffffe03ff81ffc0007ff0001ffc03ffffffffffff807fe0000001ffc00;
	chbr[29]	<=  328'h003fffffffffff81ffc0000000ffe03ff81ffc0007ff0001ffc03ffffffffffff807fe0000001ffc00;
	chbr[30]	<=  328'h003fffffffffff81ffc0000000ffe03ff81ffc0007ff0001ffc03ffffffffffff807fe0000001ffc00;
	chbr[31]	<=  328'h003fffffffffff01ffc0000000ffe03ff81ffc0007ff0001ffc03ffffffffffff807fe0000001ffc00;
	chbr[32]	<=  328'h003ffffffffffe01ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff807ff0000001ff800;
	chbr[33]	<=  328'h003ffffffffffc01ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff807ff8000003ff800;
	chbr[34]	<=  328'h003ffffffffff801ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff803fffffffffff800;
	chbr[35]	<=  328'h003ffc7fffffc001ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff803fffffffffff000;
	chbr[36]	<=  328'h003ffc0000000001ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff801fffffffffff000;
	chbr[37]	<=  328'h003ffc0000000001ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff800ffffffffffe000;
	chbr[38]	<=  328'h003ffc0000000001ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff8007fffffffffc000;
	chbr[39]	<=  328'h003ffc0000000001ffc0000000ffe03ff81ffc0007ff0001ffc03ff80000003ff8003fffffffff8000;
	chbr[40]	<=  328'h003ffc0000000001ffc0000000ffe03ff81ffc0007ff0001ff803ff80000003ff8000ffffffffe0000;
	chbr[41]	<=  328'h003ffe0000000001ffc0000000ffe03ff81ffc0007ff0003ff803ff80000003ff8000000ffc0000000;
	chbr[42]	<=  328'h001fff0000000000ffc0000000ffe01ff80ffe0007ff0003ff803ff80000003ff8000000ffc0000000;
	chbr[43]	<=  328'h001fffffffffc000ffc0000000ffe01ff80fffffffffffffff803ff80000003ff8000000ffc0000000;
	chbr[44]	<=  328'h000fffffffffe000ffc0000000ffe01ff80fffffffffffffff003ff00000003ff8000000ffc0000000;
	chbr[45]	<=  328'h0007ffffffffe000ffc0000000ffe00ff807ffffffffffffff003ff00000003ff0000000ffc0000000;
	chbr[46]	<=  328'h0003fffffffff000ffc0000000ffe007f803fffffffffffffe003ff00000003ff0000000ffc0000000;
	chbr[47]	<=  328'h0001fffffffff000ffc0000000ffe003f803fffffffffffffc003ff00000003ff0000000ffc0000000;
	chbr[48]	<=  328'h0000fffffffff000ffc0000000ffe001f800fffffffffffff8003ff00000003ff0000000ffc0000000;
	chbr[49]	<=  328'h00001ffffffff000ffc0000000ffe00078007fffffffffffe0003ff00000003ff0000000ffc0000000;
	chbr[50]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[51]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[52]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[53]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[54]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[55]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[56]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[57]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[58]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[59]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[60]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[61]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[62]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chbr[63]	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;

end
always@(posedge tft_clk_9m )begin
	chcr[0] 	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chcr[1] 	<=  328'h0000000000000000000000000000000000000000000000000000000000000000000000000000000000;
	chcr[2] 	<=  328'h0000000000000000000000000000000000000000000000000000000060000000000000000000000000;
	chcr[3] 	<=  328'h00000000fe0000000000000000001f80000007000000000000000000780000000000c0000000f00000;
	chcr[4] 	<=  328'h00000000fe0000000000000e00001f8000000fc000000000001c00007f0000000000e003f000fe0000;
	chcr[5] 	<=  328'h00000000fe0000000000007e00001f8000000ff000000000001e0000ff0000000001f803f000fe0000;
	chcr[6] 	<=  328'h00000000fe000000000007ff00001f8000000ff000000000003f8000fe0000000003fc03f000fc0000;
	chcr[7] 	<=  328'h00000000fe0000000000ffff80001f8000001fe000000000007fe000fe0000000003f803f000fc0000;
	chcr[8] 	<=  328'h00000000fe000000001fffff80801f8000001fe000000000007ff001fc0000000007f003f000fc0000;
	chcr[9] 	<=  328'h00000000fe00000001ffffff81c01f8000001fde00000000003ffc01ffffffff000ff3f3f3e1fc0000;
	chcr[10]	<=  328'h00000000fe00000000fffff007e01f8000003fdfffffff80000ffe03ffffffff001fe3f3f3e1f80000;
	chcr[11]	<=  328'h00000000fe000000007fff800ff01f8000003f9fffffff800007ff83ffffffff003fc3f3f3e1f80000;
	chcr[12]	<=  328'h00000000fe000000007fff8007f81f8000007f9fffffff800001ff87ffffffff007f83f3f3e1f80000;
	chcr[13]	<=  328'h00000000fe000000003c3f8007fc1f8000007f1fffffff800000ff07ffffffff00ff03f3f3e1f80000;
	chcr[14]	<=  328'h00000000fe00000000003f8003fe1f800000ff1fffffff8000003e0fe000000001ff03f3f3e3f00000;
	chcr[15]	<=  328'h00000000fe00000000003f8001ff1f800000fe1e0001ff0000001e0fe000000003fe33f3f3e3f00000;
	chcr[16]	<=  328'h001ffffffffffff800003f8000ff1f800001fe000003fe0000000c1fc000000001fc33f3f3e3ffff80;
	chcr[17]	<=  328'h001ffffffffffff800003f80007f9f800001fe000007fc000000003f8000000000f87bf3f3e3ffff80;
	chcr[18]	<=  328'h001ffffffffffff800003f80003fdf800003fe00000ff8000000003f8000000000707ff3f3e7ffff80;
	chcr[19]	<=  328'h001ffffffffffff800003f80003fff800003fe00000ff0000000007fffffffe00000ffffffe7ffff80;
	chcr[20]	<=  328'h001ffffffffffff800003f80001fdf800007fe00001fe00000e000ffffffffe00000ffffffe7e1ff80;
	chcr[21]	<=  328'h001fc000fe0003f801f03f81c00f1f800007fe00003fe00000f001ffffffffe00001ffffffefe1f800;
	chcr[22]	<=  328'h001fc000fe0003f801ffffffc00e1f80000ffe00003fc00001fc03ffffffffe00001fbffffffc1f800;
	chcr[23]	<=  328'h001fc000fe0003f801ffffffc6001f80000ffe00007f800003fe03ffffffffe00003f000000fc1f800;
	chcr[24]	<=  328'h001fc000fe0003f801ffffffcf001f80001ffe0000ff000003ff81fbe07807e00007f000001fc1f800;
	chcr[25]	<=  328'h001fc000fe0003f801ffffffdf801f80003ffe0000ff000001ffc073e0f807e00007e000001f81f800;
	chcr[26]	<=  328'h001fc000fe0003f801ffffffffc01f80003ffe0001fe000000fff023e0fc07e0000fe7ffffffc1f800;
	chcr[27]	<=  328'h001fc000fe0003f800007f803fe01f80007ffe0003fc0000003ff803e0fe07e0001fe7ffffffc1f800;
	chcr[28]	<=  328'h001fc000fe0003f800007f801ff01f8000fffe0003fc0000001ffc03e07e07e0003fe7ffffffc1f000;
	chcr[29]	<=  328'h001fc000fe0003f80000ff9c0ffc1f8000fffe0007f800000007f803e07f07e0003fe7ffffffc1f000;
	chcr[30]	<=  328'h001fc000fe0003f80000ffbc07fe1f8001fefe000ff000000003f803e03f07e0007fe7c007ffc1f000;
	chcr[31]	<=  328'h001fc000fe0003f80000fffe03fe1f8003fcfe000ff000000001f003e03f07e000ffe00000ffe3f000;
	chcr[32]	<=  328'h001fc000fe0003f80001ffff01ff1f8003fcfe001fe000000000e003e01c07e001ffe00000ffe3f000;
	chcr[33]	<=  328'h001fc000fe0003f80001ffff80ff9f8001f8fe001fc00000000001ffffffffff83ffe000003fe3f000;
	chcr[34]	<=  328'h001fc000fe0003f80003ffbfc07f9f8000f0fe003fc00000000001ffffffffff83ffe000000be3f000;
	chcr[35]	<=  328'h001ffffffffffff80003ff9fe03f1f800070fe007f800000000001ffffffffff81f7e0fffe03e3f000;
	chcr[36]	<=  328'h001ffffffffffff80007ff8ff01c1f8fc000fe007f000000000061ffffffffff80f7e0fffe03e3f000;
	chcr[37]	<=  328'h001ffffffffffff80007ff8ff0081fffc000fe00ff0000000000f1ffffffffff80e7e0fffe03f7e000;
	chcr[38]	<=  328'h001ffffffffffff8000fff87e0003fffc000fe00fe0000000000f807e03007c00007e0fffe03f7e000;
	chcr[39]	<=  328'h001fc000fe0003f8000fff83c00fffffc000fe01fe0000000001fc07e0f007c00007e0fc3e03f7e000;
	chcr[40]	<=  328'h001fc000fe0003f8001fff8381ffffffc000fe01fc0000000001fc07e1f807c00007e0fc3e01ffe000;
	chcr[41]	<=  328'h001fc000fe0003f8003fff807ffffffe0000fe03fc0000000003f807e1fc07c00007e0fc3e01ffc000;
	chcr[42]	<=  328'h001fc000fe0003f8003fbf83ffffffc00000fe03f80000000003f807c1fc07c00007e0fc3e01ffc000;
	chcr[43]	<=  328'h00000000fe000000007fbf83ffffff800000fe07f80000000003f007c0fe07c00007e0fc3e21ffc000;
	chcr[44]	<=  328'h00000000fe00000000ff3f83fffe1f800000fe07f00000600007f007c07e07c00007e0f83e70ff8000;
	chcr[45]	<=  328'h00000000fe00000000fe3f81ffc01f800000fe07f00000780007f007c07f07c00007e1f83ef0ff8000;
	chcr[46]	<=  328'h00000000fe00000001fe3f81fc001f800000fe0fe000007f000fe007c03f07c00007e1f83ff8ff0000;
	chcr[47]	<=  328'h00000000fe00000003fc3f81c0001f800000fe0fe000007f000fe00fc03c07c00007e1f83ff8ff0000;
	chcr[48]	<=  328'h00000000fe00000003fc3f8000001f800000fe0fe000007f001fc00fc01807de0007e1f83ff9ff8000;
	chcr[49]	<=  328'h00000000fe00000001f83f8000001f800000fe0fc000007f001fc00ffffffffe0007e3f87fe3ffc000;
	chcr[50]	<=  328'h00000000fe00000000f03f8000001f800000fe0fc00000ff003f800ffffffffe0007e3f07fc7ffe000;
	chcr[51]	<=  328'h00000000fe00000000703f8000001f800000fe0fc00000ff007f800ffffffffe0007e7f07f8ffff000;
	chcr[52]	<=  328'h00000000fe00000000003f8000001f800000fe0fe00001fe007f000ffffffffe0007e7f07f1ffff800;
	chcr[53]	<=  328'h00000000fe00000000003f8000001f800000fe0ff00003fe00ff000000000fce0007efe03c7fe7fe00;
	chcr[54]	<=  328'h00000000fe00000000003f8000001f800000fe0ffffffffe00fe000000000fc00007ffe038ffc3ff00;
	chcr[55]	<=  328'h00000000fe00000000003f8000001f800000fe07fffffffc01fe000000001f800007efc003ff81ffc0;
	chcr[56]	<=  328'h00000000fe00000000003f8000001f800000fe07fffffffc03fc00000003ff800007e3c00fff00ffc0;
	chcr[57]	<=  328'h00000000fe00000000003f8000001f800000fe01fffffff801fc00000003ff800007e1801ffc007f00;
	chcr[58]	<=  328'h00000000fe00000000003f8000001f800000fe007fffffe0007800000003ff800007e0000ff8003f00;
	chcr[59]	<=  328'h00000000fe00000000003f8000001f800000fe00007e0000003800000001ff000007e00007f0001e00;
	chcr[60]	<=  328'h00000000fe00000000003f8000001f800000fe0000000000000000000001fe000007e00001c0000600;
	chcr[61]	<=  328'h000000000000000000003f8000003fc00000fe0000000000000000000000f800000000000000000000;

end
 //pix_data:输出像素点色彩信息,根据当前像素点坐标指定当前像素点颜色数据 
 always@(posedge tft_clk_9m or negedge sys_rst_n) 
	if(sys_rst_n == 1'b0) 
		pix_data <= WHITE; 
	else if(((pix_x >= CHAR_B_H) && (pix_x < (CHAR_B_H + CHAR_W))) 
			&& ((pix_y >= CHAR_B_V) && (pix_y < (CHAR_B_V + CHAR_H)))) 
	begin 
		if(char[char_y][10'd127 - char_x] == 1'b1) 
			pix_data <= WHITE; 
		else 
			pix_data <= BLUE; 
	end 
	else if(((pix_x >= CHAR_B_H2) && (pix_x < (CHAR_B_H2 + CHAR_W2))) 
			&& ((pix_y >= CHAR_B_V2) && (pix_y < (CHAR_B_V2 + CHAR_H2)))) 
	begin 
		if(chcr[char_y2][10'd327 - char_x2] == 1'b1) 
			pix_data <= BLACK; 
		else 
			pix_data <= WHITE; 
	end 
	else if((((pix_x >= CHAR_B_H1) && (pix_x < 10'd61 + CHAR_B_H1)) 
			&& ((pix_y >= CHAR_B_V1) && (pix_y < (CHAR_B_V1 + CHAR_H1))))||(((pix_x < CHAR_B_H1 + CHAR_W1) && (pix_x > 10'd136 + CHAR_B_H1)) 
			&& ((pix_y >= CHAR_B_V1) && (pix_y < (CHAR_B_V1 + CHAR_H1)))))
	begin
		if(chbr[char_y1][10'd327 - char_x1] == 1'b1) 
			pix_data <= BLACK; 
		else 
			pix_data <= WHITE;
	end
	else if((((pix_x >= 10'd61 + CHAR_B_H1) && (pix_x <= 10'd136 + CHAR_B_H1)) 
			&& ((pix_y >= CHAR_B_V1) && (pix_y < (CHAR_B_V1 + CHAR_H1)))))
	begin
		if(chbr[char_y1][10'd327 - char_x1] == 1'b1) 
			pix_data <= L_BLUE; 
		else 
			pix_data <= WHITE;
	end
	else 
		pix_data <= WHITE; 
 
 endmodule 