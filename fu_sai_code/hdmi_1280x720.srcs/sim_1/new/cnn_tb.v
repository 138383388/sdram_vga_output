`timescale 1ns / 1ps

module cnn_tb();
    // 时钟和复位信号
    reg clk;
    reg rst_n;
    
    // 输入信号
    reg vaild;
    reg vaild2;
    reg input_end;
    reg [15:0] conv1_in_data;
    
    // 输出信号
    wire [31:0] data_out;  // 假设feature_width=32
    
    // 实例化被测模块（DUT）
    cnn #(
        .photo_high(28),
        .photo_widht(28),
        .feature_width(32)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .vaild(vaild),
        .vaild2(vaild2),
        .input_end(input_end),
        .conv1_in_data(conv1_in_data),
        .data_out(data_out)
    );
    
    // 时钟生成（100MHz）
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 10ns周期 = 100MHz
    end
    
    // 复位和初始化
    initial begin
        // 初始化信号
        rst_n = 0;
        vaild = 0;
        vaild2 = 0;
        input_end = 0;
        conv1_in_data = 0;
        
        // 复位释放
        #20 rst_n = 1;
        
        // 开始测试
        #30;
        $display("[%0t] 开始CNN测试", $time);
        
        // 测试用例1：单像素输入
        test_single_pixel(16'h00FF);  // 输入一个像素值
        
        // 测试用例2：模拟图像帧
        test_image_frame();
        
        #100;
        $display("[%0t] 测试完成", $time);
        $finish;
    end
    
    // 测试任务：单像素输入
    task test_single_pixel;
        input [15:0] pixel;
        begin
            $display("[%0t] 测试单像素输入: %h", $time, pixel);
            conv1_in_data = pixel;
            vaild = 1;
            #10;
            vaild = 0;
            
            // 等待输出稳定
            #200;
            $display("[%0t] 输出结果: %h", $time, data_out);
        end
    endtask
    
    // 测试任务：模拟图像帧
    task test_image_frame;
        integer i;
        begin
            $display("[%0t] 开始模拟图像帧输入", $time);
            input_end = 0;
            
            // 模拟28x28图像输入
            for(i=0; i<784; i=i+1) begin  // 28 * 28=784
                conv1_in_data = i % 256;  // 生成测试数据
                vaild = 1;
                #10;
                
                // 每行结束
                if((i+1) % 28 == 0) begin
                    #10;
                    input_end = 1;
                    #10;
                    input_end = 0;
                end
            end
            
            // 等待整个CNN处理完成
            #2000;
            $display("[%0t] 帧处理完成，输出: %h", $time, data_out);
        end
    endtask
    
    // 监视关键信号
    always @(posedge clk) begin
        $monitor("[%0t] 状态: conv1_out_vaild=%b data_out=%h", 
                $time, dut.conv1_out_vaild, data_out);
    end
    
    // 生成波形文件（用于Vivado/ModelSim）
    initial begin
        $dumpfile("cnn_waveform.vcd");
        $dumpvars(0, tb_cnn);
    end
endmodule