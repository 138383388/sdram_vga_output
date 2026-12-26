`timescale 1 ps/ 1 ps
module digit_classifier (
    input               clk       ,          // 系统时钟
    input               rst_n       ,        // 异步复位（低有效）
    input               out_en      ,       // 输入数据有效信号（来自fc2）
    input      [47:0]   data_out     ,     // 全连接层输出的类别得分（48位）
    output reg [3:0]    cnn_result    // 最终识别结果（0-9）
);

// --------------------- 寄存器与变量定义 ---------------------
reg [47:0] score_buffer [0:9];   // 存储10个类别的得分
reg [47:0] max_score;             // 当前最大得分
reg [3:0]  max_index;             // 当前最大值对应的索引
reg [3:0]  sample_counter;        // 已接收的得分计数器（0-9）

// --------------------- 核心处理逻辑 ---------------------
always @(posedge clk or negedge rst_n) begin
integer i;
    if (!rst_n) begin
        // 复位初始化
        sample_counter <= 4'd0;
        max_score <= 48'h0;
        max_index <= 4'd0;
        for ( i=0; i<10; i=i+1) begin
            score_buffer[i] <= 48'h0;
        end
    end 
    else if (out_en) begin
        // 存储当前类别得分
        score_buffer[sample_counter] <= data_out;
        
        // 实时比较更新最大值
        if (data_out > max_score || sample_counter == 0) begin
            max_score <= data_out;
            max_index <= sample_counter;  // 更新最大值索引
        end

        // 计数器递增（0→9循环）
        sample_counter <= (sample_counter == 9) ? 4'd0 : sample_counter + 1;
    end
end

// --------------------- 结果输出逻辑 ---------------------
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        cnn_result <= 4'd0;
    end 
    else if (sample_counter == 0 && out_en) begin
        // 当新一轮得分开始输入时，输出上一轮最终结果
        cnn_result <= max_index;
    end
end

endmodule