`timescale 1 ps/ 1 ps
`timescale 1 ps/1 ps

module class_tb;

// 输入信号
reg clk;
reg rst_n;
reg per_frame_vsync;
reg per_frame_href;
reg per_frame_clken;
reg [15:0] per_frame_rgb;
reg [9:0] plate_boarder_up;
reg [9:0] plate_boarder_down;
reg [10:0] plate_boarder_left;
reg [10:0] plate_boarder_right;
reg plate_exist_flag;

// 输出信号
wire post_frame_vsync;
wire post_frame_href;
wire post_frame_clken;
wire [15:0] post_frame_rgb;

// 实例化被测模块
class uut (
    .clk(clk),
    .rst_n(rst_n),
    .per_frame_vsync(per_frame_vsync),
    .per_frame_href(per_frame_href),
    .per_frame_clken(per_frame_clken),
    .per_frame_rgb(per_frame_rgb),
    .plate_boarder_up(plate_boarder_up),
    .plate_boarder_down(plate_boarder_down),
    .plate_boarder_left(plate_boarder_left),
    .plate_boarder_right(plate_boarder_right),
    .plate_exist_flag(plate_exist_flag),
    .post_frame_vsync(post_frame_vsync),
    .post_frame_href(post_frame_href),
    .post_frame_clken(post_frame_clken),
    .post_frame_rgb(post_frame_rgb)
);

// 时钟生成
always #5 clk = ~clk;  // 100 MHz (10ps period)

// 测试激励
initial begin
    // 初始化信号
    clk = 0;
    rst_n = 0;
    per_frame_vsync = 0;
    per_frame_href = 0;
    per_frame_clken = 0;
    per_frame_rgb = 0;
    plate_boarder_up = 0;
    plate_boarder_down = 0;
    plate_boarder_left = 0;
    plate_boarder_right = 0;
    plate_exist_flag = 0;
    
    // 复位
    #20 rst_n = 1;
    
    // 设置车牌区域 (示例值)
    plate_boarder_up = 10'd100;
    plate_boarder_down = 10'd200;
    plate_boarder_left = 11'd200;
    plate_boarder_right = 11'd400;
    plate_exist_flag = 1;
    
    // 生成帧同步信号
    generate_frame;
    
    // 结束仿真
    #100 $finish;
end

// 帧生成任务
task generate_frame;
begin
    // 帧开始 (VSYNC 脉冲)
    per_frame_vsync = 1;
    #10 per_frame_vsync = 0;
    
    // 生成10行数据
    for (integer y = 0; y < 10; y = y + 1) begin
        // 行开始 (HSYNC 脉冲)
        per_frame_href = 1;
        
        // 生成行数据 (1280像素)
        for (integer x = 0; x < 1280; x = x + 1) begin
            per_frame_clken = 1;
            per_frame_rgb = x + (y << 8);  // 简单测试图案
            #10;  // 每个像素周期
        end
        
        // 行结束
        per_frame_clken = 0;
        per_frame_href = 0;
        #20;  // 行消隐区间
    end
    
    // 帧结束
    #50;
end
endtask

// 监控信号
always @(posedge clk) begin
    $display("Time:%t | VSYNC: in=%b out=%b | HSYNC: in=%b out=%b | CLKEN: in=%b out=%b",
        $time,
        per_frame_vsync,
        post_frame_vsync,
        per_frame_href,
        post_frame_href,
        per_frame_clken,
        post_frame_clken);
end

// 波形记录
initial begin
    $dumpfile("class_tb.vcd");
    $dumpvars(0, class_tb);
end

endmodule