`timescale 1 ps / 1 ps

module binarization_tb();

// 模块输入信号
reg         clk;
reg         rst_n;
reg         ycbcr_vsync;
reg         ycbcr_href;
reg         ycbcr_de;
reg  [7:0]  luminance;

// 模块输出信号
wire        post_vsync;
wire        post_href;
wire        post_de;
wire        monoc;

// 实例化被测模块
binarization u_binarization (
    .clk          (clk),
    .rst_n        (rst_n),
    .ycbcr_vsync  (ycbcr_vsync),
    .ycbcr_href   (ycbcr_href),
    .ycbcr_de     (ycbcr_de),
    .luminance    (luminance),
    .post_vsync   (post_vsync),
    .post_href    (post_href),
    .post_de      (post_de),
    .monoc        (monoc)
);

// 时钟生成（100MHz）
initial begin
    clk = 0;
    forever #5 clk = ~clk;  // 10ns周期（100MHz）
end

// 测试主流程
initial begin
    // 初始化
    rst_n = 0;
    ycbcr_vsync = 0;
    ycbcr_href = 0;
    ycbcr_de = 0;
    luminance = 0;
    
    // 复位
    #20 rst_n = 1;
    
    // 测试场景1：静态图像（黑白方块）
    $display("===== 测试静态图像 =====");
    simulate_frame(
        8'hFF, 8'hFF, 8'hFF,  // 白-白-白
        8'hFF, 8'h00, 8'hFF,  // 白-黑-白
        8'hFF, 8'hFF, 8'hFF   // 白-白-白
    );
    
    // 测试场景2：动态视频流（渐变灰度）
    $display("===== 测试动态视频流 =====");
    simulate_video_stream();
    
    // 结束仿真
    #100 $finish;
end

// 模拟一帧图像（3x3像素）
task simulate_frame;
    input [7:0] p11, p12, p13;
    input [7:0] p21, p22, p23;
    input [7:0] p31, p32, p33;
    integer i, j;
    reg [7:0] img [0:2][0:2];
begin
    // 填充图像矩阵
    img[0][0] = p11; img[0][1] = p12; img[0][2] = p13;
    img[1][0] = p21; img[1][1] = p22; img[1][2] = p23;
    img[2][0] = p31; img[2][1] = p32; img[2][2] = p33;
    
    // 生成帧同步信号
    ycbcr_vsync = 1;
    #10 ycbcr_vsync = 0;
    
    // 逐行发送像素
    for (i = 0; i < 3; i = i + 1) begin
        ycbcr_href = 1;  // 行有效
        for (j = 0; j < 3; j = j + 1) begin
            ycbcr_de = 1;
            luminance = img[i][j];
            #10;
        end
        ycbcr_de = 0;
        ycbcr_href = 0;
        #10;  // 行消隐
    end
    
    // 等待处理完成
    #100;
end
endtask

// 模拟动态视频流（随机噪声+固定物体）
task simulate_video_stream;
    integer frame, i, j;
begin
    for (frame = 0; frame < 3; frame = frame + 1) begin
        $display("----- 第 %d 帧 -----", frame);
        
        // 随机背景 + 固定中心黑块
        ycbcr_vsync = 1;
        #10 ycbcr_vsync = 0;
        
        for (i = 0; i < 5; i = i + 1) begin  // 5行
            ycbcr_href = 1;
            for (j = 0; j < 5; j = j + 1) begin  // 5列
                ycbcr_de = 1;
                if (i == 2 && j == 2) begin
                    luminance = 8'h00;  // 中心固定黑点
                end else begin
                    luminance = $random % 64 + 32;  // 随机噪声（32-95）
                end
                #10;
            end
            ycbcr_de = 0;
            ycbcr_href = 0;
            #10;
        end
        
        #200;  // 帧间隔
    end
end
endtask

// 波形记录
initial begin
    $dumpfile("binarization_tb.vcd");
    $dumpvars(0, binarization_tb);
end

endmodule