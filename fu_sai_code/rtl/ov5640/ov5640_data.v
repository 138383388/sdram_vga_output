
`timescale  1ns/1ns

module  ov5640_data
(
    input   wire            sys_rst_n       ,   // 复位信号
// OV5640
    input   wire            ov5640_pclk     ,   // 摄像头像素时钟
    input   wire            ov5640_href     ,   // 摄像头行同步信号
    input   wire            ov5640_vsync    ,   // 摄像头场同步信号
    input   wire    [7:0]   ov5640_data     ,   // 摄像头图像数据
// 写FIFO
    output  wire            ov5640_wr_en    ,   // 图像数据有效使能信号
    output  wire    [15:0]  ov5640_data_out ,   // 图像数据
// 新增行场同步输出
    output  wire            out_frame_vsync ,   // 输出场同步信号
    output  wire            out_frame_hsync     // 输出行同步信号
);

//********************************************************************//
//****************** Parameter and Internal Signal *******************//
//********************************************************************//
parameter   PIC_WAIT    = 4'd10;  // 图像稳定前等待帧图像个数

// 同步信号寄存器
reg         ov5640_href_dly1;     // 行同步信号打拍1
reg         ov5640_href_dly2;     // 行同步信号打拍2
reg         ov5640_vsync_dly1;    // 场同步信号打拍1
reg         ov5640_vsync_dly2;    // 场同步信号打拍2

// 其他原有信号保持不变
wire            pic_flag;
reg     [3:0]   cnt_pic;
reg             pic_valid;
reg     [7:0]   pic_data_reg;
reg     [15:0]  data_out_reg;
reg             data_flag;
reg             data_flag_dly1;

//********************************************************************//
//************************** 新增同步信号处理 **************************//
//********************************************************************//

// 行同步信号同步处理（两级D触发器）
always @(posedge ov5640_pclk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        ov5640_href_dly1 <= 1'b0;
        ov5640_href_dly2 <= 1'b0;
    end
    else begin
        ov5640_href_dly1 <= ov5640_href;
        ov5640_href_dly2 <= ov5640_href_dly1;
    end
end

// 场同步信号同步处理（两级D触发器）
always @(posedge ov5640_pclk or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
        ov5640_vsync_dly1 <= 1'b0;
        ov5640_vsync_dly2 <= 1'b0;
    end
    else begin
        ov5640_vsync_dly1 <= ov5640_vsync;
        ov5640_vsync_dly2 <= ov5640_vsync_dly1;
    end
end

// 输出同步后的行场信号（与数据时序对齐）
assign out_frame_hsync = ov5640_href_dly2;  // 延迟2个时钟周期
assign out_frame_vsync = ov5640_vsync_dly2; // 延迟2个时钟周期


//ov5640_vsync_dly:摄像头输入场同步信号打拍（原逻辑）
reg ov5640_vsync_dly;  // 注意保留原名称避免冲突
always @(posedge ov5640_pclk or negedge sys_rst_n)
    if (!sys_rst_n)
        ov5640_vsync_dly <= 1'b0;
    else
        ov5640_vsync_dly <= ov5640_vsync;

//pic_flag:帧图像标志信号（原逻辑）
assign pic_flag = ((ov5640_vsync_dly == 1'b0) && (ov5640_vsync == 1'b1)) ? 1'b1 : 1'b0;

//cnt_pic:图像帧计数器（原逻辑）
always @(posedge ov5640_pclk or negedge sys_rst_n)
    if (!sys_rst_n)
        cnt_pic <= 4'd0;
    else if (cnt_pic < PIC_WAIT)
        cnt_pic <= cnt_pic + 1'b1;

//pic_valid:真有效标志（原逻辑）
always @(posedge ov5640_pclk or negedge sys_rst_n)
    if (!sys_rst_n)
        pic_valid <= 1'b0;
    else if ((cnt_pic == PIC_WAIT) && (pic_flag == 1'b1))
        pic_valid <= 1'b1;

// 数据拼接逻辑（原逻辑）
always @(posedge ov5640_pclk or negedge sys_rst_n)
    if (!sys_rst_n) begin
        data_out_reg <= 16'd0;
        pic_data_reg <= 8'd0;
        data_flag    <= 1'b0;
    end
    else if (ov5640_href) begin
        data_flag    <= ~data_flag;
        pic_data_reg <= ov5640_data;
        if (data_flag)
            data_out_reg <= {pic_data_reg, ov5640_data};
    end
    else begin
        data_flag    <= 1'b0;
        pic_data_reg <= 8'd0;
    end

// 数据标志打拍（原逻辑）
always @(posedge ov5640_pclk or negedge sys_rst_n)
    if (!sys_rst_n)
        data_flag_dly1 <= 1'b0;
    else
        data_flag_dly1 <= data_flag;

// 最终输出（原逻辑）
assign ov5640_data_out = pic_valid ? data_out_reg : 16'b0;
assign ov5640_wr_en    = pic_valid ? data_flag_dly1 : 1'b0;

endmodule