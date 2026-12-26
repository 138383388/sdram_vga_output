`timescale  1ns/1ns

module ov5640_vga_1280x720
(
	input wire  sys_rst_n ,
    input   wire            sys_clk     ,   //输入系统时钟,50MHz

//CMOS
    input   wire    [7:0]   ov5640_data   ,   //摄像头采集图像数据
    input   wire            ov5640_vsync  ,   //摄像头采集图像场同步信号
    input   wire            ov5640_href   ,   //摄像头采集图像行同步信号
    input   wire            ov5640_pclk   ,   //摄像头像素时钟
	input   wire            rx            ,    //串口接收数据
	output  wire            ov5640_xclk   ,   //摄像头输出时钟
    output  wire            ov5640_rst_n  ,   //
    output  wire            ov5640_pwdn   ,   //
    output  wire            sccb_scl    ,   //SCCB串行时钟
    inout   wire            sccb_sda    ,   //SCCB串行数据
//SDRAM
    output  wire            sdram_clk   ,   //SDRAM 芯片时钟
    output  wire            sdram_cke   ,   //SDRAM 时钟有效
    output  wire            sdram_cs_n  ,   //SDRAM 片选
    output  wire            sdram_ras_n ,   //SDRAM 行有效
    output  wire            sdram_cas_n ,   //SDRAM 列有效
    output  wire            sdram_we_n  ,   //SDRAM 写有效
    output  wire    [1:0]   sdram_ba    ,   //SDRAM Bank地址
    output  wire    [12:0]  sdram_addr  ,   //SDRAM 行/列地址
    inout   wire    [15:0]  sdram_dq    ,   //SDRAM 数据
	////sdram2
	output  wire            r_sdram_clk   ,   //SDRAM 芯片时钟    r_sdram_clk  
    output  wire            r_sdram_cke   ,   //SDRAM 时钟有效    r_sdram_cke  
    output  wire            r_sdram_cs_n  ,   //SDRAM 片选        r_sdram_cs_n  
    output  wire            r_sdram_ras_n ,   //SDRAM 行有效      r_sdram_ras_n
    output  wire            r_sdram_cas_n ,   //SDRAM 列有效      r_sdram_cas_n
    output  wire            r_sdram_we_n  ,   //SDRAM 写有效      r_sdram_we_n 
    output  wire    [1:0]   r_sdram_ba    ,   //SDRAM Bank地址    r_sdram_ba    
    output  wire    [12:0]  r_sdram_addr  ,   //SDRAM 行/列地址   r_sdram_addr 
    inout   wire    [15:0]  r_sdram_dq    ,   //SDRAM 数据        r_sdram_dq    
	
//VGA
    output  wire            vga_hs      ,  //行同步信号
    output  wire            vga_vs      ,  //场同步信号
    output  wire    [15:0]  vga_rgb   ,     //红绿蓝三原色输出 
//外设部分	
//TFT_LCD
    output wire [23:0] rgb_tft ,        //输出像素信息
    output wire hsync ,                 //输出行同步信号
    output wire vsync ,                 //输出场同步信号
    output wire tft_clk ,               //输出TFT时钟信号
    output wire tft_de,                  //输出TFT使能信号
//Flow_Led	
	output  wire [3:0]  led , 
//UART1
    output  wire              tx    ,         //串口发送数据
output  wire    exist_flag_red     ,
output  wire    exist_flag_green   ,
output  wire    exist_flag_blue    ,
output  wire    arm_uart 
	
	
);

//********************************************************************//
//****************** Parameter and Internal Signal *******************//
//********************************************************************//
//parameter     define
parameter   H_PIXEL = 1280;
parameter   V_PIXEL = 720 ;

//wire  define
wire            clk_125m        ;
wire            clk_125m_shift  ;
wire            clk_25m         ;
wire            locked1         ;
//wire			clk_100m		;
wire            locked2         ;
wire            clk_74m         ;
wire            locked3         ;
wire            rst_n           ;
wire            sdram_init_done ;
wire            cfg_done        ;
wire            sys_init_done   ;
wire    [15:0]  image_data      ;
wire            image_data_en   ;
wire    [15:0]  rd_data         ;
wire            rdreq           ;
wire            out_frame_vsync ;
wire            out_frame_hsync  ;



assign  ov5640_pwdn = 1'b0;
assign  ov5640_rst_n = 1'b1;
assign  rst_n =  (locked1 & locked3);
assign  sys_init_done = sdram_init_done & cfg_done;

//********************************************************************//
//**************************** Instantiate ***************************//
//********************************************************************//
//------------- clk_gen_inst -------------
clk_gen1 clk_gen_inst
(
    .inclk0 (sys_clk        ),
    .c0     (clk_125m       ),
    .c1     (clk_125m_shift ),
    .c2     (clk_25m        ),
	.c3   (clk_ttf),  
	.c4    (arm_clk),
//	.areset (sys_rst_n_cnn), 
    .locked (locked1        )
);



wire clk_ttf;
clk_gen_vga3  clk_gen_inst1(
	.inclk0(sys_clk  )				,//input inclk0
//	.c0(clk_50M),  
//	.c1(clk_100M), 
//	.c2(clk_250M)						,//output c2
	.c3(ov5640_xclk)						,//output c3
	.c4(clk_74m )						,//output c4
	.locked(locked3)				//output locked
);


//------------- ov5640_top_inst -------------
ov5640_top  ov5640_top_inst
(
    .sys_clk         (clk_25m       ),   //系统时钟
    .sys_rst_n       (sys_rst_n        ),   //复位信号//beiwo1gaile
	
    .sys_init_done   (sys_init_done ),   //系统初始化完成(SDRAM + 摄像头)

    .ov5640_pclk     (ov5640_pclk     ),   //摄像头像素时钟
    .ov5640_href     (ov5640_href     ),   //摄像头行同步信号
    .ov5640_vsync    (ov5640_vsync    ),   //摄像头场同步信号
    .ov5640_data     (ov5640_data     ),   //摄像头图像数据

    .cfg_done        (cfg_done      ),   //寄存器配置完成
    .sccb_scl        (sccb_scl      ),   //SCL
    .sccb_sda        (sccb_sda      ),   //SDA
    .ov5640_wr_en    (image_data_en ),   //图像数据有效使能信号
    .ov5640_data_out (image_data    )  ,  //图像数据
	//
. out_frame_vsync( out_frame_vsync),
.out_frame_hsync ( out_frame_hsync )
);
wire       post_frame_vsync;
wire       post_frame_href ;
wire       post_frame_de   ;
wire [15:0]post_rgb          ;


vip image__vip(
.clk            (ov5640_pclk ),
.rst_n          (sys_rst_n   ),
.pre_frame_vsync(out_frame_vsync ),
.pre_frame_href (out_frame_hsync ),
.pre_frame_de   (image_data_en   ),
.pre_rgb        (image_data       ),
.post_frame_vsync(post_frame_vsync),
.post_frame_href (post_frame_href ),
.post_frame_de   (post_frame_de   ),
.post_rgb        (post_rgb        )   ,
. wide      ( wide_r     ),
.detect (detect ),
//. tx_flag   ( tx_flag  ),
.led_flag   (led_flag  ),
.flag_yellow(exist_flag_red ),
//.flag_red  (exist_flag_red   ),
.flag_green(exist_flag_green ),
.flag_blue (exist_flag_blue  )
       
);
wire detect ;
wire [11:0] wide_r    ;
wire  tx_flag ;
wire led_flag ;
//wire exist_flag_red   ;
//wire exist_flag_green ;
//wire exist_flag_blue  ;
wire [15:0] wide ;
//wire rdreq 
wire        post_vga_hs  ;
wire        post_vga_vs  ;
wire [15:0] post_vga_rgb ;

reg			per_frame_vsync_r;
reg			per_frame_href_r;	
reg			per_frame_clken_r;
reg [15:0]  per_frame_rgb_r;

reg			per_frame_vsync_r2;
reg			per_frame_href_r2;	
reg			per_frame_clken_r2;
reg [15:0]  per_frame_rgb_r2;



always@(posedge ov5640_pclk  or negedge sys_rst_n)
begin
	if(!sys_rst_n)
		begin
		per_frame_vsync_r2 	<= 0;
		per_frame_href_r2 	<= 0;
		per_frame_clken_r2 	<= 0;
		per_frame_rgb_r2		<= 0;
		end
	else
		begin
		per_frame_vsync_r2 	<= 	per_frame_vsync_r 	;
		per_frame_href_r2	<= 	per_frame_href_r 	;
		per_frame_clken_r2 	<= 	per_frame_clken_r 	;
		per_frame_rgb_r2	<= 	per_frame_rgb_r		;
		end
end

always@(posedge  ov5640_pclk or negedge sys_rst_n)
begin
	if(!sys_rst_n)
		begin
		per_frame_vsync_r 	<= 0;
		per_frame_href_r 	<= 0;
		per_frame_clken_r 	<= 0;
		per_frame_rgb_r		<= 0;
		end
	else
		begin
		per_frame_vsync_r 	<=  out_frame_vsync;
		per_frame_href_r	<= 	out_frame_hsync;
		per_frame_clken_r 	<= 	image_data_en    	;
		per_frame_rgb_r	    <= 	image_data           ;
	    end
end

//
wire vsync_pos_flag;
wire vsync_neg_flag;
wire href_pos_flag;
wire hrefr_neg_flag;
assign vsync_pos_flag = out_frame_vsync   & (~per_frame_vsync_r);
assign vsync_neg_flag = (~out_frame_vsync) & per_frame_vsync_r;
assign href_pos_flag = per_frame_href_r    & (~per_frame_href_r2);
assign hrefr_neg_flag = (~per_frame_href_r) & per_frame_href_r2;


reg [10:0]  x_cnt;
reg [9:0]   y_cnt;
always@(posedge  ov5640_pclk or negedge sys_rst_n)
begin
	if(!sys_rst_n)begin
        x_cnt <= 11'd0;
        y_cnt <= 10'd0;
    end
	else if(vsync_pos_flag)begin
        x_cnt <= 11'd0;
        y_cnt <= 10'd0;
    end
    else if(hrefr_neg_flag)begin
        x_cnt <= 11'd0;
        y_cnt <= y_cnt + 1'b1;
    end
    else if(per_frame_clken_r) begin
        x_cnt <= x_cnt + 1'b1;
    end
end



pre_v2 resize_cnn(
.clk  (   ov5640_pclk  ), 
.rst_n(sys_rst_n   ),
.data(per_frame_rgb_r2),
.start(!per_frame_vsync_r2 ),
.end_pre(      end_pre   ),
.output_data( output_data ),
.x(     x_cnt                        ),
.y(     y_cnt                        ),
.i(      i                       ),
.j(      j                       ),
.data_req( data_req )           //高电平代表当前输出的28*28数据有效
);
wire           end_pre    ;
wire [10:0] output_data ;
wire  data_req;
wire [4:0] i ;
wire [4:0] j ;
//
////------------- sdram_top_inst -------------//存储cnn28*28的数据
sdram_top   sdram_2
(
    .sys_clk            (clk_125m       ),  //sdram 控制器参考时钟
    .clk_out            (clk_125m_shift ),  //用于输出的相位偏移时钟
    .sys_rst_n          (rst_n          ),  //系统复位
//用户写端口 
 
 .wr_fifo_wr_clk     (ov5640_pclk      ),  //写端口FIFO: 写时钟
 .wr_fifo_wr_req     ( data_req   ),  //写端口FIFO: 写使能
 .wr_fifo_wr_data    (output_data         ),  //写端口FIFO: 写数据
 .sdram_wr_b_addr    (24'd0          ),  //写SDRAM的起始地址
 .sdram_wr_e_addr    (H_PIXEL*V_PIXEL),  //写SDRAM的结束地址
 .wr_burst_len       (10'd512        ),  //写SDRAM时的数据突发长度
 //.wr_rst             (~rst_n         ),  //写端口复位: 复位写地址,清空写FIFO
.wr_rst             (~sys_rst_n        ),



//用户读端口
    .rd_fifo_rd_clk     (sys_clk      ),  //读端口FIFO: 读时钟
    .rd_fifo_rd_req     (rdreq_r          ),  //读端口FIFO: 读使能
    .rd_fifo_rd_data    (rd_data_r        ),  //读端口FIFO: 读数据
    .sdram_rd_b_addr    (24'd0          ),  //读SDRAM的起始地址
    .sdram_rd_e_addr    (H_PIXEL*V_PIXEL),  //读SDRAM的结束地址
    .rd_burst_len       (10'd512        ),  //从SDRAM中读数据时的突发长度
    .rd_fifo_num        (               ),  //读fifo中的数据量
   // .rd_rst             (~rst_n         ),  //读端口复位: 复位读地址,清空读FIFO
	.rd_rst             (~sys_rst_n         ), 
//用户控制端口
    .read_valid         (1'b1           ),  //SDRAM 读使能
    .pingpang_en        (1'b1           ),  //SDRAM 乒乓操作使能
    .init_end           (r_sdram_init_done),  //SDRAM 初始化完成标志
//SDRAM 芯片接口
    .sdram_clk          (r_sdram_clk      ),  //SDRAM 芯片时钟
    .sdram_cke          (r_sdram_cke      ),  //SDRAM 时钟有效
    .sdram_cs_n         (r_sdram_cs_n     ),  //SDRAM 片选
    .sdram_ras_n        (r_sdram_ras_n    ),  //SDRAM 行有效
    .sdram_cas_n        (r_sdram_cas_n    ),  //SDRAM 列有效
    .sdram_we_n         (r_sdram_we_n     ),  //SDRAM 写有效
    .sdram_ba           (r_sdram_ba       ),  //SDRAM Bank地址
    .sdram_addr         (r_sdram_addr     ),  //SDRAM 行/列地址
    .sdram_dq           (r_sdram_dq       )  //SDRAM 数据
);
wire         rdreq_r   ;
wire [15:0]  rd_data_r ;
wire r_sdram_init_done ;

cnn #(
    .photo_high(7'd28),
    .photo_widht(7'd28),
    .RGB_BIT(6'd16),
    .weight_width(6'd17),
    .bias_width(6'd17),
    .feature_width(7'd32),
    .photo_indata(6'd16)
) cnn_in (
    .clk  ( sys_clk ),
	.clk_50M  (clk_ttf  ),
	.clk_100M (sys_clk ),
	.clk_250M (clk_125m ),
    .rst_n(sys_rst_n  ),
    .vaild(data_req  ),
    .vaild2(1'b1),
    .input_end(  end_pre ),  
    .conv1_in_data(output_data ),
	.	fc2_out_en (fc2_out_en ),
    .data_out(data_out)
);
wire clk_50M       ;
wire clk_100M      ;
wire clk_250M      ;
wire sys_rst_n_cnn ;
wire [47:0] data_out;
wire fc2_out_en;
digit_classifier result (
.clk     ( sys_clk ), 
.rst_n   (sys_rst_n), 
.out_en    (fc2_out_en),
.data_out  (data_out),
.cnn_result (cnn_result)
);

reg flag_ban  ;
reg flag_xin  ;
reg flag_jing ;
reg flag_fang ;
wire wide_r2  ;
//assign wide_r2 = cnn_result;
//assign wide = {cnn_result,wide_r};
assign wide = wide_r ;

always@(posedge  sys_clk or negedge sys_rst_n)
begin
	if(!sys_rst_n)begin
		 flag_ban  <= 1'b0;
		 flag_xin  <= 1'b0;
		 flag_jing <= 1'b0;
		 flag_fang <= 1'b0;
		end
		else begin
			if(cnn_result == 4'b0001 && detect) 
				flag_ban  <= 1'b1;
			else if (cnn_result == 4'b0010 && detect)
				 flag_xin  <= 1'b1;
		else if(cnn_result == 4'b0011 && detect)
			flag_jing <= 1'b1;
		else if(cnn_result == 4'b0100 && detect)
			 flag_fang <= 1'b1;
		else  begin
			flag_ban  <= 1'b0;
			flag_xin  <= 1'b0;
			flag_jing <= 1'b0;
			flag_fang <= 1'b0;
		end
	end
end	
//------------- sdram_top_inst ------------- ////存储图像处理的数据
sdram_top   sdram_top_inst
(
    .sys_clk            (clk_125m       ),  //sdram 控制器参考时钟
    .clk_out            (clk_125m_shift ),  //用于输出的相位偏移时钟
    .sys_rst_n          (sys_rst_n          ),  //系统复位
//用户写端口 
 
 .wr_fifo_wr_clk     (ov5640_pclk      ),  //写端口FIFO: 写时钟
 .wr_fifo_wr_req     (post_frame_de    ),  //写端口FIFO: 写使能
 .wr_fifo_wr_data    (post_rgb         ),  //写端口FIFO: 写数据
 .sdram_wr_b_addr    (24'd0          ),  //写SDRAM的起始地址
 .sdram_wr_e_addr    (H_PIXEL*V_PIXEL),  //写SDRAM的结束地址
 .wr_burst_len       (10'd512        ),  //写SDRAM时的数据突发长度
 //.wr_rst             (~rst_n         ),  //写端口复位: 复位写地址,清空写FIFO
.wr_rst             (~sys_rst_n        ),



//用户读端口
    .rd_fifo_rd_clk     (clk_74m        ),  //读端口FIFO: 读时钟
    .rd_fifo_rd_req     (rdreq          ),  //读端口FIFO: 读使能
    .rd_fifo_rd_data    (rd_data        ),  //读端口FIFO: 读数据
    .sdram_rd_b_addr    (24'd0          ),  //读SDRAM的起始地址
    .sdram_rd_e_addr    (H_PIXEL*V_PIXEL),  //读SDRAM的结束地址
    .rd_burst_len       (10'd512        ),  //从SDRAM中读数据时的突发长度
    .rd_fifo_num        (               ),  //读fifo中的数据量
   // .rd_rst             (~rst_n         ),  //读端口复位: 复位读地址,清空读FIFO
	.rd_rst             (~sys_rst_n         ), 
//用户控制端口
    .read_valid         (1'b1           ),  //SDRAM 读使能
    .pingpang_en        (1'b1           ),  //SDRAM 乒乓操作使能
    .init_end           (sdram_init_done),  //SDRAM 初始化完成标志
//SDRAM 芯片接口
    .sdram_clk          (sdram_clk      ),  //SDRAM 芯片时钟
    .sdram_cke          (sdram_cke      ),  //SDRAM 时钟有效
    .sdram_cs_n         (sdram_cs_n     ),  //SDRAM 片选
    .sdram_ras_n        (sdram_ras_n    ),  //SDRAM 行有效
    .sdram_cas_n        (sdram_cas_n    ),  //SDRAM 列有效
    .sdram_we_n         (sdram_we_n     ),  //SDRAM 写有效
    .sdram_ba           (sdram_ba       ),  //SDRAM Bank地址
    .sdram_addr         (sdram_addr     ),  //SDRAM 行/列地址
    .sdram_dq           (sdram_dq       )  //SDRAM 数据
);



vga_ctrl vga(
.flag_ban  (1'b0 && is_plate ),
.flag_xin  (1'b0 && is_plate ),
.flag_jing (1'b0 && is_plate ),
.flag_fang (1'b0  && is_plate),
 .vga_clk      (clk_74m   ),
 .sys_rst_n    (sys_rst_n    ),  
 .pix_data     (rd_data	), 
 .pix_data_req (rdreq     ),  //
 .hsync        (vga_hs    ),   
 .vsync        (vga_vs    ),   
 .rgb          (vga_rgb    )   
 );

wire  [3:0]  cnn_result   ;
wire start_28; 
//------------- word_display_top_inst -------------
lcd_top    word_display
(
    .sys_clk(clk_ttf) , //输入工作时钟,频率10MHz
    .sys_rst_n(sys_rst_n) , //输入复位信号,低电平有效
    .rgb_tft(rgb_tft) , //输出像素信息
    .hsync(hsync) , //输出行同步信号
    .vsync(vsync) , //输出场同步信号
    .tft_clk(tft_clk ) , //输出TFT时钟信号
    .tft_de(tft_de)    
//   . tft_clk_10m ( clk_ttf),
//   . locked (locked1)
);

//
//------------- flow_led_inst -------------
flow_led      flow_led_inst
(
       .sys_clk(sys_clk) ,  //系统时钟
       .sys_rst_n(sys_rst_n),  //系统复位，低电平有效
       .led(led)   ,
	   .led_flag(led_flag)

);
//------------- rs232_inst -------------
rs232          rs232_inst
(
       .sys_clk(sys_clk)     ,  
       .sys_rst_n(sys_rst_n)   ,   
       .rx(rx)          ,   
       .tx(tx)    ,
		.wide     ( wide      ) 
//		.tx_flag  ( tx_flag   )
		
);

wire arm_clk;
 arm_ctrl arm_ctrl(
 .sys_clk         (arm_clk         ),
 .sys_rst_n       (sys_rst_n       ),
 .exist_flag_red  (exist_flag_red  ),
 .exist_flag_green(exist_flag_green),
 .exist_flag_blue (exist_flag_blue ),
 .arm_uart        (arm_uart        )
 );

// vga_cnn vga_cnn(
// .vga_clk     (clk_74m   ),
// .sys_rst_n   (sys_rst_n    ),
// .pix_data    (rd_data	), 
// .cnn_result  (cnn_result),
// .pix_data_req  (rdreq     ),
// .hsync         (vga_hs    ), 
// .vsync         (vga_vs    ), 
// .rgb           (vga_rgb    ) 
//     );        
//    
         
endmodule    

