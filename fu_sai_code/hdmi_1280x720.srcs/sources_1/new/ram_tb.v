module ram_tb(
        input clka , //ram clk
        input wea, //ram A端口写使能    WEA
        input [9:0] addra , //ram 写地址 ADDA
        input [7:0] dina , //ram 写数据 DINA
        input clkb , //ram clk
        input [9:0] addrb , //ram 写地址 ADDB
        output reg [7:0] doutb //ram 读数据 DOUTB
    );

    //reg define
 
    reg [7:0] ram [1023:0] ; //ram 数据
    
    //*****************************************************
    //**               main code
    //*****************************************************
    
    always @(posedge clka ) begin
        if(wea)
            ram[addra] <= dina;
        else
            ram[addra] <= ram[addra];
    end 

    always @(posedge clkb ) begin
        //if(wea)
            doutb <= ram[addrb];
        //else
            //doutb <= 8'h0;
    end 

endmodule