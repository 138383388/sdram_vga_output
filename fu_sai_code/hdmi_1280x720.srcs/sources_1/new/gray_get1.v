module gray_get1 (
    // Port A (Write/Read)
    input           clka,     // Port A clock
    input           ena,      // Port A enable
    input           wea,      // Port A write enable (1-bit, [0:0] in original)
    input   [7:0]   addra,    // Port A address
    input   [31:0]  dina,     // Port A data input
    output  [31:0]  douta,    // Port A data output

    // Port B (Write/Read)
    input           clkb,     // Port B clock
    input           enb,      // Port B enable
    input           web,      // Port B write enable (1-bit, [0:0] in original)
    input   [7:0]   addrb,    // Port B address
    input   [31:0]  dinb,     // Port B data input
    output  [31:0]  doutb     // Port B data output
);

//--------------------------------------------------
// 双端口 RAM 存储器定义
//--------------------------------------------------
reg [31:0] mem [0:255];  // 256个地址，每个地址32位

//--------------------------------------------------
// Port A 写逻辑（同步写）
//--------------------------------------------------
always @(posedge clka) begin
    if (ena) begin
        if (wea) 
            mem[addra] <= dina;  // 写入数据到 Port A
    end
end

//--------------------------------------------------
// Port A 读逻辑（异步读，组合逻辑输出）
//--------------------------------------------------
assign douta = ena ? mem[addra] : 32'h0;

//--------------------------------------------------
// Port B 写逻辑（同步写）
//--------------------------------------------------
always @(posedge clkb) begin
    if (enb) begin
        if (web) 
            mem[addrb] <= dinb;  // 写入数据到 Port B
    end
end

//--------------------------------------------------
// Port B 读逻辑（异步读，组合逻辑输出）
//--------------------------------------------------
assign doutb = enb ? mem[addrb] : 32'h0;

endmodule