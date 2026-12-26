    `timescale 1 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////


module line_shift_ram_8bit(
        input clock,
        input clken,
        input pre_frame_href,

        input [7:0] shiftin,
        output [7:0] taps0x,
        output [7:0] taps1x
    );

    //reg define
    reg [2:0] clken_dly;
    reg [9:0] ram_rd_addr;
    reg [9:0] ram_rd_addr_d0;
    reg [9:0] ram_rd_addr_d1;
    reg [7:0] shiftin_d0;
    reg [7:0] shiftin_d1;
    reg [7:0] shiftin_d2;
    reg [7:0] taps0x_d0;

    //*****************************************************
    //** main code
    //*****************************************************

    //在数据来到时， ram 地址累加
    always@(posedge clock)begin
        if(pre_frame_href) begin
            if(clken)
                ram_rd_addr <= ram_rd_addr + 1 ;
            else
                ram_rd_addr <= ram_rd_addr ;
        end
        else
            ram_rd_addr <= 0 ;
    end

    //时钟使能信号延迟三拍
    always@(posedge clock) begin
        clken_dly <= { clken_dly[1:0] , clken };
    end


    //将 ram 地址延迟二拍
    always@(posedge clock ) begin
        ram_rd_addr_d0 <= ram_rd_addr;
        ram_rd_addr_d1 <= ram_rd_addr_d0;
    end

    //输入数据延迟三拍
    always@(posedge clock)begin
        shiftin_d0 <= shiftin;
        shiftin_d1 <= shiftin_d0;
        shiftin_d2 <= shiftin_d1;
    end


m4k_2 ram1 (                         
	.rdclock(clock)			         			,//input rdcloc
	.wrclock(clock)			         			,//input wrcloc
	.data(shiftin_d2)				               		,//input [7:0] data
	.rdaddress(ram_rd_addr)		              				,//input [1
	.wraddress(ram_rd_addr_d1)	              				,//input [1
	.wren(clken_dly[2])			              	,//input wren
	.q(taps0x)						               		//output	[7:0] q

);



    //寄存一次前一行图像的数据
    always@(posedge clock ) begin
        taps0x_d0 <= taps0x;
    end
m4k_2 ram2(                                   
	.rdclock(clock)					      			,//input rdcloc
	.wrclock(clock)					      			,//input wrcloc
	.data(taps0x_d0)				      		,//input [7:0] data
	.rdaddress( ram_rd_addr)		      				,//input [10:0]
	.wraddress(ram_rd_addr_d0 )		      				,//input [10:0]
	.wren(clken_dly[1])				      	,//input wren
	.q(taps1x)						         		//output	[7:0] q
);
 

endmodule