//`timescale  1ns/1ns
//
//module  uart_tx
//#(
//    parameter   UART_BPS    =   'd9600,         //串口波特率
//    parameter   CLK_FREQ    =   'd50_000_000    //时钟频率
//)
//(
//     input   wire            sys_clk     ,   //系统时钟50MHz
//     input   wire            sys_rst_n   ,   //全局复位
//     input   wire    [7:0]   pi_data     ,   //模块输入的8bit数据
//     input   wire            pi_flag     ,   //并行数据有效标志信号
// 
//     output  reg             tx              //串转并后的1bit数据
//);
//
////********************************************************************//
////****************** Parameter and Internal Signal *******************//
////********************************************************************//
////localparam    define
//localparam  BAUD_CNT_MAX    =   CLK_FREQ/UART_BPS   ;
//
////reg   define
//reg [12:0]  baud_cnt;
//reg         bit_flag;
//reg [3:0]   bit_cnt ;
//reg         work_en ;
//
////********************************************************************//
////***************************** Main Code ****************************//
////********************************************************************//
////work_en:接收数据工作使能信号
//always@(posedge sys_clk or negedge sys_rst_n)
//        if(sys_rst_n == 1'b0)
//            work_en <= 1'b0;
//        else    if(pi_flag == 1'b1)
//            work_en <= 1'b1;
//        else    if((bit_flag == 1'b1) && (bit_cnt == 4'd9))
//            work_en <= 1'b0;
//
////baud_cnt:波特率计数器计数，从0计数到BAUD_CNT_MAX - 1
//always@(posedge sys_clk or negedge sys_rst_n)
//        if(sys_rst_n == 1'b0)
//            baud_cnt <= 13'b0;
//        else    if((baud_cnt == BAUD_CNT_MAX - 1) || (work_en == 1'b0))
//            baud_cnt <= 13'b0;
//        else    if(work_en == 1'b1)
//            baud_cnt <= baud_cnt + 1'b1;
//
////bit_flag:当baud_cnt计数器计数到1时让bit_flag拉高一个时钟的高电平
//always@(posedge sys_clk or negedge sys_rst_n)
//        if(sys_rst_n == 1'b0)
//            bit_flag <= 1'b0;
//        else    if(baud_cnt == 13'd1)
//            bit_flag <= 1'b1;
//        else
//            bit_flag <= 1'b0;
//
////bit_cnt:数据位数个数计数，10个有效数据（含起始位和停止位）到来后计数器清零
//always@(posedge sys_clk or negedge sys_rst_n)
//    if(sys_rst_n == 1'b0)
//        bit_cnt <= 4'b0;
//    else    if((bit_flag == 1'b1) && (bit_cnt == 4'd9))
//        bit_cnt <= 4'b0;
//    else    if((bit_flag == 1'b1) && (work_en == 1'b1))
//        bit_cnt <= bit_cnt + 1'b1;
//
////tx:输出数据在满足rs232协议（起始位为0，停止位为1）的情况下一位一位输出
//always@(posedge sys_clk or negedge sys_rst_n)
//        if(sys_rst_n == 1'b0)
//            tx <= 1'b1; //空闲状态时为高电平
//        else    if(bit_flag == 1'b1)
//            case(bit_cnt)
//                0       : tx <= 1'b0;
//                1       : tx <= pi_data[0];
//                2       : tx <= pi_data[1];
//                3       : tx <= pi_data[2];
//                4       : tx <= pi_data[3];
//                5       : tx <= pi_data[4];
//                6       : tx <= pi_data[5];
//                7       : tx <= pi_data[6];
//                8       : tx <= pi_data[7];
//                9       : tx <= 1'b1;
//                default : tx <= 1'b1;
//            endcase
//
//endmodule
//

`timescale  1ns/1ns

module uart_tx #(
    parameter UART_BPS = 'd9600,        // 串口波特率
    parameter CLK_FREQ = 'd50_000_000   // 时钟频率
) (
    input  wire        sys_clk,     // 系统时钟50MHz
    input  wire        sys_rst_n,   // 全局复位
    input  wire [15:0] pi_data,     // 模块输入的16bit数据
    input  wire        pi_flag,     // 并行数据有效标志信号
    output reg         tx           // 串行输出数据
);

// 本地参数定义
localparam BAUD_CNT_MAX = CLK_FREQ / UART_BPS;  // 波特率计数器最大值

// 状态机状态定义
localparam IDLE   = 2'b00;  // 空闲状态
localparam SEND_L = 2'b01;  // 发送低8位
localparam SEND_H = 2'b10;  // 发送高8位

// 寄存器定义
reg [12:0] baud_cnt;      // 波特率计数器
reg        bit_flag;      // 位标志信号
reg [3:0]  bit_cnt;       // 位计数器
reg [1:0]  state;         // 状态机状态
reg [7:0]  data_reg;      // 数据寄存器
reg [15:0] data_store;    // 数据存储寄存器

// ==================================================
// 修复1：正确的波特率计数器最大值计算
// ==================================================
localparam BAUD_HALF = (BAUD_CNT_MAX >> 1);  // 位周期中间点

// ==================================================
// 数据锁存
// ==================================================
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        data_store <= 16'd0;
    end 
    else if (pi_flag) begin
        data_store <= pi_data;
    end
end

// ==================================================
// 状态机控制（修复2：简化状态机逻辑）
// ==================================================
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        state <= IDLE;
    end 
    else begin
        case (state)
            IDLE: begin
                if (pi_flag) state <= SEND_L;
            end
            
            SEND_L: begin
                if (bit_flag && (bit_cnt == 4'd9)) state <= SEND_H;
            end
            
            SEND_H: begin
                if (bit_flag && (bit_cnt == 4'd9)) state <= IDLE;
            end
            
            default: state <= IDLE;
        endcase
    end
end

// ==================================================
// 数据寄存器加载（修复3：确保数据及时加载）
// ==================================================
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        data_reg <= 8'd0;
    end 
    else begin
        case (state)
            IDLE:   if (pi_flag) data_reg <= data_store[7:0];  // 加载低字节
            SEND_L: if (bit_flag && bit_cnt == 4'd9) data_reg <= data_store[15:8]; // 加载高字节
        endcase
    end
end

// ==================================================
// 波特率计数器（修复4：正确计数范围）
// ==================================================
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        baud_cnt <= 0;
    end 
    else if (state == IDLE) begin
        baud_cnt <= 0;
    end 
    else if (baud_cnt == BAUD_CNT_MAX - 1) begin
        baud_cnt <= 0;
    end 
    else begin
        baud_cnt <= baud_cnt + 1;
    end
end

// ==================================================
// 位标志信号（修复5：在位中间采样）
// ==================================================
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        bit_flag <= 0;
    end 
    else if (baud_cnt == BAUD_HALF) begin  // 位周期中间点
        bit_flag <= 1;
    end 
    else begin
        bit_flag <= 0;
    end
end

// ==================================================
// 位计数器
// ==================================================
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        bit_cnt <= 0;
    end 
    else if (state == IDLE) begin
        bit_cnt <= 0;
    end 
    else if (bit_flag) begin
        bit_cnt <= (bit_cnt == 9) ? 0 : bit_cnt + 1;
    end
end

// ==================================================
// 串行数据输出
// ==================================================
always @(posedge sys_clk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        tx <= 1'b1;
    end 
    else if (bit_flag) begin
        case (bit_cnt)
            0: tx <= 1'b0;             // 起始位
            1: tx <= data_reg[0];      // LSB
            2: tx <= data_reg[1];
            3: tx <= data_reg[2];
            4: tx <= data_reg[3];
            5: tx <= data_reg[4];
            6: tx <= data_reg[5];
            7: tx <= data_reg[6];
            8: tx <= data_reg[7];      // MSB
            9: tx <= 1'b1;             // 停止位
            default: tx <= 1'b1;
        endcase
    end
end

endmodule