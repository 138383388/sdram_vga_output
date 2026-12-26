`timescale 1 ps/ 1 ps

module pre_v2(clk, rst_n, start, data, end_pre, output_data, x, y, i, j ,data_req);
  input clk;
  input rst_n;
  input [15:0] data;
  input start;
  output reg end_pre;
  output reg [10:0] output_data;
  input [9:0] x, y;
  output reg [4:0] i, j;
  output data_req;
  
  
  parameter H_PIXEL = 1280;  // 水平分辨率
  parameter V_PIXEL = 720;   // 垂直分辨率
  
  // 裁剪和块大小参数
  localparam integer CROP_SIZE = 224;   // 裁剪尺寸
  localparam integer BLOCK_SIZE = 8;    // 块大小
  
  // 计算中心裁剪区域的起始坐标
  localparam integer X_START = (H_PIXEL - CROP_SIZE) / 2;  // (1280-224)/2 = 528
  localparam integer Y_START = (V_PIXEL - CROP_SIZE) / 2;  // (720-224)/2 = 248
  
  // 计算裁剪区域的结束坐标
  localparam integer X_END = X_START + CROP_SIZE;   // 528 + 224 = 752
  localparam integer Y_END = Y_START + CROP_SIZE;   // 248 + 224 = 472

reg [16:0] sr_data_0_0;
reg wr_sr_data_0;
wire [10:0] output_data_0_0;
reg [16:0] sr_data_1_0;
reg wr_sr_data_1;
wire [10:0] output_data_1_0;
reg [16:0] sr_data_2_0;
reg wr_sr_data_2;
wire [10:0] output_data_2_0;
reg [16:0] sr_data_3_0;
reg wr_sr_data_3;
wire [10:0] output_data_3_0;
reg [16:0] sr_data_4_0;
reg wr_sr_data_4;
wire [10:0] output_data_4_0;
reg [16:0] sr_data_5_0;
reg wr_sr_data_5;
wire [10:0] output_data_5_0;
reg [16:0] sr_data_6_0;
reg wr_sr_data_6;
wire [10:0] output_data_6_0;
reg [16:0] sr_data_7_0;
reg wr_sr_data_7;
wire [10:0] output_data_7_0;
reg [16:0] sr_data_8_0;
reg wr_sr_data_8;
wire [10:0] output_data_8_0;
reg [16:0] sr_data_9_0;
reg wr_sr_data_9;
wire [10:0] output_data_9_0;
reg [16:0] sr_data_10_0;
reg wr_sr_data_10;
wire [10:0] output_data_10_0;
reg [16:0] sr_data_11_0;
reg wr_sr_data_11;
wire [10:0] output_data_11_0;
reg [16:0] sr_data_12_0;
reg wr_sr_data_12;
wire [10:0] output_data_12_0;
reg [16:0] sr_data_13_0;
reg wr_sr_data_13;
wire [10:0] output_data_13_0;
reg [16:0] sr_data_14_0;
reg wr_sr_data_14;
wire [10:0] output_data_14_0;
reg [16:0] sr_data_15_0;
reg wr_sr_data_15;
wire [10:0] output_data_15_0;
reg [16:0] sr_data_16_0;
reg wr_sr_data_16;
wire [10:0] output_data_16_0;
reg [16:0] sr_data_17_0;
reg wr_sr_data_17;
wire [10:0] output_data_17_0;
reg [16:0] sr_data_18_0;
reg wr_sr_data_18;
wire [10:0] output_data_18_0;
reg [16:0] sr_data_19_0;
reg wr_sr_data_19;
wire [10:0] output_data_19_0;
reg [16:0] sr_data_20_0;
reg wr_sr_data_20;
wire [10:0] output_data_20_0;
reg [16:0] sr_data_21_0;
reg wr_sr_data_21;
wire [10:0] output_data_21_0;
reg [16:0] sr_data_22_0;
reg wr_sr_data_22;
wire [10:0] output_data_22_0;
reg [16:0] sr_data_23_0;
reg wr_sr_data_23;
wire [10:0] output_data_23_0;
reg [16:0] sr_data_24_0;
reg wr_sr_data_24;
wire [10:0] output_data_24_0;
reg [16:0] sr_data_25_0;
reg wr_sr_data_25;
wire [10:0] output_data_25_0;
reg [16:0] sr_data_26_0;
reg wr_sr_data_26;
wire [10:0] output_data_26_0;
reg [16:0] sr_data_27_0;
reg wr_sr_data_27;
wire [10:0] output_data_27_0;

reg [10:0] R;
reg [10:0] G;
reg [10:0] B;
reg [17:0] gray;
  
always @(posedge clk or negedge rst_n)	
	begin
	if ( !rst_n )
		begin
			i = 5'b0;
			j = 5'b0;
			sr_data_0_0 = 30'd0;
			sr_data_1_0 = 30'd0;
			sr_data_2_0 = 30'd0;
			sr_data_3_0 = 30'd0;
			sr_data_4_0 = 30'd0;
			sr_data_5_0 = 30'd0;
			sr_data_6_0 = 30'd0;
			sr_data_7_0 = 30'd0;
			sr_data_8_0 = 30'd0;
			sr_data_9_0 = 30'd0;
			sr_data_10_0 = 30'd0;
			sr_data_11_0 = 30'd0;
			sr_data_12_0 = 30'd0;
			sr_data_13_0 = 30'd0;
			sr_data_14_0 = 30'd0;
			sr_data_15_0 = 30'd0;
			sr_data_16_0 = 30'd0;
			sr_data_17_0 = 30'd0;
			sr_data_18_0 = 30'd0;
			sr_data_19_0 = 30'd0;
			sr_data_20_0 = 30'd0;
			sr_data_21_0 = 30'd0;
			sr_data_22_0 = 30'd0;
			sr_data_23_0 = 30'd0;
			sr_data_24_0 = 30'd0;
			sr_data_25_0 = 30'd0;
			sr_data_26_0 = 30'd0;
			sr_data_27_0 = 30'd0;
			end_pre = 1'b0;
			gray = 18'd0;
		end
	else
    begin
      if (start)
        begin
			R = 11'd0;
			R[9] = data[15];
			R[8] = data[14];
			R[7] = data[13];
			R[6] = data[12];
			R[5] = data[11];

			G = 11'd0;
			G[9] = data[10];
			G[8] = data[9];
			G[7] = data[8];
			G[6] = data[7];
			G[5] = data[6];
			G[4] = data[5];

			B = 11'd0;
			B[9] = data[4];
			B[8] = data[3];
			B[7] = data[2];
			B[6] = data[1];
			B[5] = data[0];
				  

         gray = 3*B + 8*G + 5*R;
         gray = gray >> 4;
		 
				// 修改所有坐标判断，使用新的裁剪区域坐标
			if ((x>(X_START+(0*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(0*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_0_0 = sr_data_0_0 + gray;
				end
			if ((x>(X_START+(1*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(1*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_1_0 = sr_data_1_0 + gray;
				end
			if ((x>(X_START+(2*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(2*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_2_0 = sr_data_2_0 + gray;
				end
			if ((x>(X_START+(3*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(3*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_3_0 = sr_data_3_0 + gray;
				end
			if ((x>(X_START+(4*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(4*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_4_0 = sr_data_4_0 + gray;
				end
			if ((x>(X_START+(5*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(5*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_5_0 = sr_data_5_0 + gray;
				end
			if ((x>(X_START+(6*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(6*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_6_0 = sr_data_6_0 + gray;
				end
			if ((x>(X_START+(7*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(7*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_7_0 = sr_data_7_0 + gray;
				end
			if ((x>(X_START+(8*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(8*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_8_0 = sr_data_8_0 + gray;
				end
			if ((x>(X_START+(9*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(9*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_9_0 = sr_data_9_0 + gray;
				end
			if ((x>(X_START+(10*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(10*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_10_0 = sr_data_10_0 + gray;
				end
			if ((x>(X_START+(11*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(11*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_11_0 = sr_data_11_0 + gray;
				end
			if ((x>(X_START+(12*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(12*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_12_0 = sr_data_12_0 + gray;
				end
			if ((x>(X_START+(13*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(13*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_13_0 = sr_data_13_0 + gray;
				end
			if ((x>(X_START+(14*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(14*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_14_0 = sr_data_14_0 + gray;
				end
			if ((x>(X_START+(15*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(15*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_15_0 = sr_data_15_0 + gray;
				end
			if ((x>(X_START+(16*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(16*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_16_0 = sr_data_16_0 + gray;
				end
			if ((x>(X_START+(17*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(17*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_17_0 = sr_data_17_0 + gray;
				end
			if ((x>(X_START+(18*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(18*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_18_0 = sr_data_18_0 + gray;
				end
			if ((x>(X_START+(19*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(19*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_19_0 = sr_data_19_0 + gray;
				end
			if ((x>(X_START+(20*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(20*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_20_0 = sr_data_20_0 + gray;
				end
			if ((x>(X_START+(21*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(21*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_21_0 = sr_data_21_0 + gray;
				end
			if ((x>(X_START+(22*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(22*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_22_0 = sr_data_22_0 + gray;
				end
			if ((x>(X_START+(23*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(23*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_23_0 = sr_data_23_0 + gray;
				end
			if ((x>(X_START+(24*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(24*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_24_0 = sr_data_24_0 + gray;
				end
			if ((x>(X_START+(25*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(25*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_25_0 = sr_data_25_0 + gray;
				end
			if ((x>(X_START+(26*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(26*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_26_0 = sr_data_26_0 + gray;
				end
			if ((x>(X_START+(27*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+(27*BLOCK_SIZE)))&&(y>(Y_START+(j*BLOCK_SIZE)))&&(y<(Y_START+BLOCK_SIZE+(j*BLOCK_SIZE)))) 
				begin		
				  sr_data_27_0 = sr_data_27_0 + gray;
				end
				
			// 修改输出和写请求的坐标判断
			if ((x==(X_START+BLOCK_SIZE+1+(0*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_0_0; i=0; end
			if ((x>(X_START+BLOCK_SIZE+3+(0*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(0*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_0=1'b1; 
			else wr_sr_data_0 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(1*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_1_0; i=1; end
			if ((x>(X_START+BLOCK_SIZE+3+(1*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(1*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_1=1'b1; 
			else wr_sr_data_1 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(2*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_2_0; i=2; end
			if ((x>(X_START+BLOCK_SIZE+3+(2*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(2*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_2=1'b1; 
			else wr_sr_data_2 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(3*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_3_0; i=3; end
			if ((x>(X_START+BLOCK_SIZE+3+(3*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(3*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_3=1'b1; 
			else wr_sr_data_3 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(4*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_4_0; i=4; end
			if ((x>(X_START+BLOCK_SIZE+3+(4*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(4*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_4=1'b1; 
			else wr_sr_data_4 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(5*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_5_0; i=5; end
			if ((x>(X_START+BLOCK_SIZE+3+(5*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(5*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_5=1'b1; 
			else wr_sr_data_5 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(6*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_6_0; i=6; end
			if ((x>(X_START+BLOCK_SIZE+3+(6*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(6*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_6=1'b1; 
			else wr_sr_data_6 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(7*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_7_0; i=7; end
			if ((x>(X_START+BLOCK_SIZE+3+(7*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(7*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_7=1'b1; 
			else wr_sr_data_7 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(8*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_8_0; i=8; end
			if ((x>(X_START+BLOCK_SIZE+3+(8*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(8*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_8=1'b1; 
			else wr_sr_data_8 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(9*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_9_0; i=9; end
			if ((x>(X_START+BLOCK_SIZE+3+(9*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(9*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_9=1'b1; 
			else wr_sr_data_9 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(10*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_10_0; i=10; end
			if ((x>(X_START+BLOCK_SIZE+3+(10*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(10*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_10=1'b1; 
			else wr_sr_data_10 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(11*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_11_0; i=11; end
			if ((x>(X_START+BLOCK_SIZE+3+(11*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(11*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_11=1'b1; 
			else wr_sr_data_11 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(12*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_12_0; i=12; end
			if ((x>(X_START+BLOCK_SIZE+3+(12*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(12*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_12=1'b1; 
			else wr_sr_data_12 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(13*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_13_0; i=13; end
			if ((x>(X_START+BLOCK_SIZE+3+(13*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(13*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_13=1'b1; 
			else wr_sr_data_13 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(14*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_14_0; i=14; end
			if ((x>(X_START+BLOCK_SIZE+3+(14*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(14*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_14=1'b1; 
			else wr_sr_data_14 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(15*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_15_0; i=15; end
			if ((x>(X_START+BLOCK_SIZE+3+(15*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(15*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_15=1'b1; 
			else wr_sr_data_15 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(16*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_16_0; i=16; end
			if ((x>(X_START+BLOCK_SIZE+3+(16*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(16*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_16=1'b1; 
			else wr_sr_data_16 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(17*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_17_0; i=17; end
			if ((x>(X_START+BLOCK_SIZE+3+(17*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(17*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_17=1'b1; 
			else wr_sr_data_17 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(18*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_18_0; i=18; end
			if ((x>(X_START+BLOCK_SIZE+3+(18*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(18*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_18=1'b1; 
			else wr_sr_data_18 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(19*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_19_0; i=19; end
			if ((x>(X_START+BLOCK_SIZE+3+(19*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(19*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_19=1'b1; 
			else wr_sr_data_19 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(20*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_20_0; i=20; end
			if ((x>(X_START+BLOCK_SIZE+3+(20*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(20*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_20=1'b1; 
			else wr_sr_data_20 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(21*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_21_0; i=21; end
			if ((x>(X_START+BLOCK_SIZE+3+(21*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(21*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_21=1'b1; 
			else wr_sr_data_21 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(22*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_22_0; i=22; end
			if ((x>(X_START+BLOCK_SIZE+3+(22*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(22*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_22=1'b1; 
			else wr_sr_data_22 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(23*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_23_0; i=23; end
			if ((x>(X_START+BLOCK_SIZE+3+(23*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(23*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_23=1'b1; 
			else wr_sr_data_23 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(24*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_24_0; i=24; end
			if ((x>(X_START+BLOCK_SIZE+3+(24*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(24*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_24=1'b1; 
			else wr_sr_data_24 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(25*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_25_0; i=25; end
			if ((x>(X_START+BLOCK_SIZE+3+(25*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(25*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_25=1'b1; 
			else wr_sr_data_25 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(26*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_26_0; i=26; end
			if ((x>(X_START+BLOCK_SIZE+3+(26*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(26*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_26=1'b1; 
			else wr_sr_data_26 = 1'b0;
			if ((x==(X_START+BLOCK_SIZE+1+(27*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	begin output_data=output_data_27_0; i=27; end
			if ((x>(X_START+BLOCK_SIZE+3+(27*BLOCK_SIZE)))&&(x<(X_START+BLOCK_SIZE+9+(27*BLOCK_SIZE)))&&(y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE))))	wr_sr_data_27=1'b1; 
			else wr_sr_data_27 = 1'b0;
			
			// 修改行末判断，使用新的分辨率
			if ((x==(H_PIXEL-1)) && (y==(Y_START+BLOCK_SIZE-1+(j*BLOCK_SIZE)))) 
			begin
					if (j >= 5'd27) 
					begin	
					  //j = 5'd0;
					  end_pre = 1'b1;
					end
					else j = j + 1'b1;
					sr_data_0_0 = 30'd0;
					sr_data_1_0 = 30'd0;
					sr_data_2_0 = 30'd0;
					sr_data_3_0 = 30'd0;
					sr_data_4_0 = 30'd0;
					sr_data_5_0 = 30'd0;
					sr_data_6_0 = 30'd0;
					sr_data_7_0 = 30'd0;
					sr_data_8_0 = 30'd0;
					sr_data_9_0 = 30'd0;
					sr_data_10_0 = 30'd0;
					sr_data_11_0 = 30'd0;
					sr_data_12_0 = 30'd0;
					sr_data_13_0 = 30'd0;
					sr_data_14_0 = 30'd0;
					sr_data_15_0 = 30'd0;
					sr_data_16_0 = 30'd0;
					sr_data_17_0 = 30'd0;
					sr_data_18_0 = 30'd0;
					sr_data_19_0 = 30'd0;
					sr_data_20_0 = 30'd0;
					sr_data_21_0 = 30'd0;
					sr_data_22_0 = 30'd0;
					sr_data_23_0 = 30'd0;
					sr_data_24_0 = 30'd0;
					sr_data_25_0 = 30'd0;
					sr_data_26_0 = 30'd0;
					sr_data_27_0 = 30'd0;
				end
        end
		else
			   begin
						i=5'b0;
						j=5'b0;
						sr_data_0_0 = 30'd0;
						sr_data_1_0 = 30'd0;
						sr_data_2_0 = 30'd0;
						sr_data_3_0 = 30'd0;
						sr_data_4_0 = 30'd0;
						sr_data_5_0 = 30'd0;
						sr_data_6_0 = 30'd0;
						sr_data_7_0 = 30'd0;
						sr_data_8_0 = 30'd0;
						sr_data_9_0 = 30'd0;
						sr_data_10_0 = 30'd0;
						sr_data_11_0 = 30'd0;
						sr_data_12_0 = 30'd0;
						sr_data_13_0 = 30'd0;
						sr_data_14_0 = 30'd0;
						sr_data_15_0 = 30'd0;
						sr_data_16_0 = 30'd0;
						sr_data_17_0 = 30'd0;
						sr_data_18_0 = 30'd0;
						sr_data_19_0 = 30'd0;
						sr_data_20_0 = 30'd0;
						sr_data_21_0 = 30'd0;
						sr_data_22_0 = 30'd0;
						sr_data_23_0 = 30'd0;
						sr_data_24_0 = 30'd0;
						sr_data_25_0 = 30'd0;
						sr_data_26_0 = 30'd0;
						sr_data_27_0 = 30'd0;
						end_pre = 1'b0;
						gray = 18'd0;
				end
			
    end
end

        
assign data_req = wr_sr_data_0 | wr_sr_data_1 | wr_sr_data_2 | wr_sr_data_3 | wr_sr_data_4 | wr_sr_data_5 | wr_sr_data_6 | wr_sr_data_7 | wr_sr_data_8 | wr_sr_data_9 | wr_sr_data_10 | wr_sr_data_11 | wr_sr_data_12 | wr_sr_data_13 | wr_sr_data_14 | wr_sr_data_15 | wr_sr_data_16 | wr_sr_data_17 | wr_sr_data_18 | wr_sr_data_19 | wr_sr_data_20 | wr_sr_data_21 | wr_sr_data_22 | wr_sr_data_23 | wr_sr_data_24 | wr_sr_data_25 | wr_sr_data_26 | wr_sr_data_27;
assign output_data_0_0 = sr_data_0_0 >> 6;
assign output_data_1_0 = sr_data_1_0 >> 6;
assign output_data_2_0 = sr_data_2_0 >> 6;
assign output_data_3_0 = sr_data_3_0 >> 6;
assign output_data_4_0 = sr_data_4_0 >> 6;
assign output_data_5_0 = sr_data_5_0 >> 6;
assign output_data_6_0 = sr_data_6_0 >> 6;
assign output_data_7_0 = sr_data_7_0 >> 6;
assign output_data_8_0 = sr_data_8_0 >> 6;
assign output_data_9_0 = sr_data_9_0 >> 6;
assign output_data_10_0 = sr_data_10_0 >> 6;
assign output_data_11_0 = sr_data_11_0 >> 6;
assign output_data_12_0 = sr_data_12_0 >> 6;
assign output_data_13_0 = sr_data_13_0 >> 6;
assign output_data_14_0 = sr_data_14_0 >> 6;
assign output_data_15_0 = sr_data_15_0 >> 6;
assign output_data_16_0 = sr_data_16_0 >> 6;
assign output_data_17_0 = sr_data_17_0 >> 6;
assign output_data_18_0 = sr_data_18_0 >> 6;
assign output_data_19_0 = sr_data_19_0 >> 6;
assign output_data_20_0 = sr_data_20_0 >> 6;
assign output_data_21_0 = sr_data_21_0 >> 6;
assign output_data_22_0 = sr_data_22_0 >> 6;
assign output_data_23_0 = sr_data_23_0 >> 6;
assign output_data_24_0 = sr_data_24_0 >> 6;
assign output_data_25_0 = sr_data_25_0 >> 6;
assign output_data_26_0 = sr_data_26_0 >> 6;
assign output_data_27_0 = sr_data_27_0 >> 6;

endmodule
