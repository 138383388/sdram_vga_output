`timescale 1ns/1ps

module tb_ov5640_data();

// 时钟和复位信号
reg         sys_rst_n;
reg         ov5640_pclk;     // 50MHz像素时钟
wire        ov5640_vsync;    // 模拟摄像头场同步
wire        ov5640_href;     // 模拟摄像头行同步
reg  [7:0]  ov5640_data;     // 模拟摄像头数据

// 模块输出信号
wire        ov5640_wr_en;
wire [15:0] ov5640_data_out;
wire        out_frame_vsync;
wire        out_frame_hsync;

// 测试控制参数
reg [15:0] frame_cnt = 0;     // 帧计数器
reg [15:0] line_cnt = 0;      // 行计数器
reg [7:0]  pixel_cnt = 0;     // 像素计数器

// 实例化被测模块
ov5640_data u_ov5640_data(
    .sys_rst_n       (sys_rst_n),
    .ov5640_pclk     (ov5640_pclk),
    .ov5640_href     (ov5640_href),
    .ov5640_vsync    (ov5640_vsync),
    .ov5640_data     (ov5640_data),
    .ov5640_wr_en    (ov5640_wr_en),
    .ov5640_data_out (ov5640_data_out),
    .out_frame_vsync (out_frame_vsync),
    .out_frame_hsync (out_frame_hsync)
);

// 生成50MHz像素时钟
always #10 ov5640_pclk = ~ov5640_pclk; // 20ns周期

// 摄像头时序生成器
assign ov5640_vsync = (frame_cnt < 2);  // 前两帧为稳定期
assign ov5640_href = (pixel_cnt >= 10 && pixel_cnt < 170); // 模拟160有效像素/行

// 测试激励生成
initial begin
    // 初始化信号
    sys_rst_n = 0;
    ov5640_pclk = 0;
    ov5640_data = 0;
    
    // 复位操作
    #100;
    sys_rst_n = 1;
    #100;
    
    // 生成3帧数据（含2帧稳定期）
    for(frame_cnt=0; frame_cnt<3; frame_cnt=frame_cnt+1) begin
        // 每帧包含10行
        for(line_cnt=0; line_cnt<10; line_cnt=line_cnt+1) begin
            // 每行包含200像素时钟周期
            for(pixel_cnt=0; pixel_cnt<200; pixel_cnt=pixel_cnt+1) begin
                #20; // 等待一个像素时钟周期
                // 生成测试数据（有效数据区）
                if(pixel_cnt >=10 && pixel_cnt <170) begin
                    ov5640_data = pixel_cnt - 10; // 0-159
                end else begin
                    ov5640_data = 8'hFF; // 非有效数据
                end
            end
        end
    end
    
    #200;
    $display("仿真完成");
    $finish;
end

// 自动验证模块
always @(posedge ov5640_pclk) begin
    if(sys_rst_n) begin
        // 验证同步信号延迟
        if(out_frame_href !== ov5640_href_dly2) 
            $error("行同步延迟错误!");
        if(out_frame_vsync !== ov5640_vsync_dly2)
            $error("场同步延迟错误!");
            
        // 验证数据拼接
        if(ov5640_wr_en) begin
            $display("时间:%t 数据:%h 原始数据:%h+%h", 
                    $time, ov5640_data_out, 
                    data_out_reg[15:8], data_out_reg[7:0]);
            if(ov5640_data_out !== {data_out_reg[15:8], data_out_reg[7:0]})
                $error("数据拼接错误!");
        end
    end
end

// 波形记录
initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_ov5640_data);
end

endmodule